--!strict
-- Invocation sur la plateforme de sa parcelle (prompt « Invoquer »), avec un délai de 3 s entre deux tirages.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Format = require(ReplicatedStorage.Shared.Format)
local InvocationConfig = require(ReplicatedStorage.Shared.InvocationConfig)
local Profil = require(ReplicatedStorage.Shared.Profil)
local Donnees = require(script.Parent.Donnees)
local Parcelles = require(script.Parent.Parcelles)
local Prompts = require(script.Parent.Prompts)
local creerRemote = require(script.Parent.Remotes)

local Invocation = {}

local rng = Random.new()
local prochainTirage: { [Player]: number } = {}
local remoteResultat = creerRemote("ResultatInvocation")

-- Invoque pour le propriétaire de la parcelle ; envoie le résultat ou la raison du refus au client.
local function invoquer(player: Player)
	local donnees = Donnees.de(player)
	if donnees == nil or os.clock() < (prochainTirage[player] or 0) then
		return -- profil absent ou invocation précédente encore en cours
	end
	local id, resultat = Profil.invoquer(donnees, rng)
	if id == nil then
		remoteResultat:FireClient(player, { erreur = resultat })
		return
	end
	prochainTirage[player] = os.clock() + InvocationConfig.DureeInvocation
	Invocation.charger(player) -- prix affiché (après le cadeau gratuit)
	Donnees.publier(player)
	remoteResultat:FireClient(player, resultat)
end

-- Affiche le prix du tirage sur la plateforme du joueur (« Gratuit » pour le cadeau de bienvenue).
function Invocation.charger(player: Player)
	local parcelle = Parcelles.de(player)
	local donnees = Donnees.de(player)
	local prompt = parcelle and Prompts.de(parcelle, "PlateformeInvocation", "Invoquer")
	if prompt and donnees then
		prompt.ObjectText = if donnees.cadeauRecu
			then Format.abreger(InvocationConfig.Plateformes[donnees.plateforme].prixTirage)
			else "Gratuit"
	end
end

function Invocation.demarrer()
	Prompts.brancher("PlateformeInvocation", "Invoquer", invoquer)
	Players.PlayerRemoving:Connect(function(player)
		prochainTirage[player] = nil
	end)
end

return Invocation
