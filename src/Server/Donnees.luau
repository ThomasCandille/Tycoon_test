--!strict
-- Sessions de sauvegarde des joueurs (ProfileStore) et envoi de leur état au client.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BoostsConfig = require(ReplicatedStorage.Shared.BoostsConfig)
local Profil = require(ReplicatedStorage.Shared.Profil)
local ProfileStore = require(script.Parent.ProfileStore)
local creerRemote = require(script.Parent.Remotes)

-- Studio écrit dans un store à part, pour ne jamais toucher aux sauvegardes des vrais joueurs.
local NOM_STORE = if RunService:IsStudio() then "Joueurs_Studio" else "Joueurs"

local store = ProfileStore.New(NOM_STORE, Profil.nouveau())
local profils: { [Player]: any } = {}

local remoteEtat = creerRemote("Etat")
local remoteNotification = creerRemote("Notification")

local Donnees = {}

-- Données du joueur, ou nil si son profil n'est pas (ou plus) chargé.
function Donnees.de(player: Player): Profil.Donnees?
	local profil = profils[player]
	return if profil then profil.Data else nil
end

-- Session ProfileStore du joueur (pour les reçus Robux, qui doivent attendre la sauvegarde), ou nil.
function Donnees.profil(player: Player): any
	return profils[player]
end

-- Appelé au chargement, avant les gains hors ligne (ex. vérifier les GamePass, qui changent le plafond).
Donnees.avantGains = nil :: ((Player, Profil.Donnees) -> ())?

-- Envoie l'état complet du joueur à son client, après chaque changement.
-- shortcut: état complet à chaque envoi, passer à des envois partiels si le réseau devient un problème
function Donnees.publier(player: Player)
	local donnees = Donnees.de(player)
	if donnees then
		remoteEtat:FireClient(player, donnees)
	end
end

-- Envoie une notification au client du joueur (affichée dans le bandeau de messages).
function Donnees.notifier(player: Player, notification: { [string]: any })
	remoteNotification:FireClient(player, notification)
end

-- Démarre la session de sauvegarde du joueur, verse ses gains hors ligne, applique le cadeau de bienvenue,
-- prévient les autres systèmes (`auChargement`) puis publie son état.
local function charger(player: Player, auChargement: (Player) -> ())
	local profil = store:StartSessionAsync(`player_{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if profil == nil then
		player:Kick("Impossible de charger ta sauvegarde. Reconnecte-toi dans un instant.")
		return
	end
	if player.Parent ~= Players then
		profil:EndSession()
		return
	end

	profil:AddUserId(player.UserId)
	profil:Reconcile()
	Profil.migrer(profil.Data)
	if Donnees.avantGains then
		Donnees.avantGains(player, profil.Data)
	end
	-- Avant que la boucle de production voie ce profil : sinon elle verserait toute l'absence, sans plafond.
	local plafond = if profil.Data.gamepass.HorsLigne8h
		then BoostsConfig.PlafondHorsLigneGamePass
		else BoostsConfig.PlafondHorsLigne
	local gain, secondes = Profil.gainsHorsLigne(profil.Data, workspace:GetServerTimeNow(), plafond)
	profil.OnSessionEnd:Connect(function()
		profils[player] = nil
		player:Kick("Ta sauvegarde est ouverte sur un autre serveur. Reconnecte-toi.")
	end)
	profils[player] = profil

	auChargement(player)
	Donnees.publier(player)
	if gain > 0 then
		remoteNotification:FireClient(player, { type = "horsLigne", gain = gain, secondes = secondes })
	end
end

-- Branche le chargement et la fermeture des sessions sur l'arrivée et le départ des joueurs.
-- `auChargement(player)` est appelé une fois le profil du joueur prêt.
function Donnees.demarrer(auChargement: (Player) -> ())
	Players.PlayerAdded:Connect(function(player)
		charger(player, auChargement)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(charger, player, auChargement)
	end
	Players.PlayerRemoving:Connect(function(player)
		local profil = profils[player]
		if profil then
			profil:EndSession()
		end
	end)
end

return Donnees
