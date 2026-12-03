--!strict
-- Sessions de sauvegarde des joueurs (ProfileStore) et envoi de leur état au client.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Profil = require(ReplicatedStorage.Shared.Profil)
local ProfileStore = require(script.Parent.ProfileStore)

-- Studio écrit dans un store à part, pour ne jamais toucher aux sauvegardes des vrais joueurs.
local NOM_STORE = if RunService:IsStudio() then "Joueurs_Studio" else "Joueurs"

local store = ProfileStore.New(NOM_STORE, Profil.nouveau())
local profils: { [Player]: any } = {}
local rng = Random.new()

local remoteEtat = Instance.new("RemoteEvent")
remoteEtat.Name = "Etat"
local dossierRemotes = Instance.new("Folder")
dossierRemotes.Name = "Remotes"
remoteEtat.Parent = dossierRemotes
dossierRemotes.Parent = ReplicatedStorage

local Donnees = {}

-- Données du joueur, ou nil si son profil n'est pas (ou plus) chargé.
function Donnees.de(player: Player): Profil.Donnees?
	local profil = profils[player]
	return if profil then profil.Data else nil
end

-- Envoie l'état complet du joueur à son client, après chaque changement.
-- shortcut: état complet à chaque envoi, passer à des envois partiels si le réseau devient un problème
function Donnees.publier(player: Player)
	local donnees = Donnees.de(player)
	if donnees then
		remoteEtat:FireClient(player, donnees)
	end
end

-- Démarre la session de sauvegarde du joueur, applique le cadeau de bienvenue et publie son état.
local function charger(player: Player)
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
	profil.OnSessionEnd:Connect(function()
		profils[player] = nil
		player:Kick("Ta sauvegarde est ouverte sur un autre serveur. Reconnecte-toi.")
	end)
	profils[player] = profil

	Profil.offrirCadeau(profil.Data, rng)
	Donnees.publier(player)
end

-- Branche le chargement et la fermeture des sessions sur l'arrivée et le départ des joueurs.
function Donnees.demarrer()
	Players.PlayerAdded:Connect(charger)
	for _, player in Players:GetPlayers() do
		task.spawn(charger, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		local profil = profils[player]
		if profil then
			profil:EndSession()
		end
	end)
end

return Donnees
