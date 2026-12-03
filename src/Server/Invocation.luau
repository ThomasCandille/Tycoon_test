--!strict
-- Invocation sur la plateforme de sa parcelle (ProximityPrompt), avec un délai de 3 s entre deux tirages.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Format = require(ReplicatedStorage.Shared.Format)
local InvocationConfig = require(ReplicatedStorage.Shared.InvocationConfig)
local Profil = require(ReplicatedStorage.Shared.Profil)
local Donnees = require(script.Parent.Donnees)
local Parcelles = require(script.Parent.Parcelles)
local creerRemote = require(script.Parent.Remotes)

local Invocation = {}

local rng = Random.new()
local prochainTirage: { [Player]: number } = {}
local remoteResultat = creerRemote("ResultatInvocation")

-- Invoque pour `player` s'il est le propriétaire de `parcelle` ; envoie le résultat ou la raison du refus au client.
local function invoquer(player: Player, parcelle: Model)
	local donnees = Donnees.de(player)
	if donnees == nil or Parcelles.de(player) ~= parcelle then
		return
	end
	if os.clock() < (prochainTirage[player] or 0) then
		return -- invocation précédente encore en cours
	end
	local id, resultat = Profil.invoquer(donnees, rng)
	if id == nil then
		remoteResultat:FireClient(player, { erreur = resultat })
		return
	end
	prochainTirage[player] = os.clock() + InvocationConfig.DureeInvocation
	Donnees.publier(player)
	remoteResultat:FireClient(player, resultat)
end

-- Prompt « Invoquer » de la plateforme d'une parcelle (créé s'il n'existe pas encore).
local function promptDe(parcelle: Model): ProximityPrompt?
	local plateforme = parcelle:FindFirstChild("PlateformeInvocation")
	if not (plateforme and plateforme:IsA("BasePart")) then
		warn(`Parcelle {parcelle.Name} : pas de partie « PlateformeInvocation »`)
		return nil
	end
	local prompt = plateforme:FindFirstChild("Invoquer")
	if prompt and prompt:IsA("ProximityPrompt") then
		return prompt
	end
	local nouveau = Instance.new("ProximityPrompt")
	nouveau.Name = "Invoquer"
	nouveau.ActionText = "Invoquer"
	nouveau.HoldDuration = 0
	nouveau.RequiresLineOfSight = false
	nouveau.Parent = plateforme
	return nouveau
end

-- Affiche le prix du tirage sur la plateforme du joueur.
function Invocation.charger(player: Player)
	local parcelle = Parcelles.de(player)
	local donnees = Donnees.de(player)
	local prompt = parcelle and promptDe(parcelle)
	if prompt and donnees then
		prompt.ObjectText = Format.abreger(InvocationConfig.Plateformes[donnees.plateforme].prixTirage)
	end
end

-- Branche le prompt de chaque parcelle.
function Invocation.demarrer()
	for _, parcelle in CollectionService:GetTagged("Parcelle") do
		if parcelle:IsA("Model") then
			local prompt = promptDe(parcelle)
			if prompt then
				prompt.Triggered:Connect(function(player)
					invoquer(player, parcelle)
				end)
			end
		end
	end
	Players.PlayerRemoving:Connect(function(player)
		prochainTirage[player] = nil
	end)
end

return Invocation
