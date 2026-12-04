--!strict
-- Achats d'améliorations (plateforme, place, niveau d'un animal, boost de la boutique) et revente d'un animal,
-- demandés par le client.
-- Le serveur vérifie tout (prix, argent, existence de l'animal) via Profil.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Profil = require(ReplicatedStorage.Shared.Profil)
local Aquarium = require(script.Parent.Aquarium)
local Donnees = require(script.Parent.Donnees)
local Invocation = require(script.Parent.Invocation)
local creerRemote = require(script.Parent.Remotes)

local Ameliorations = {}

-- Branche le remote `nom` : applique `action(donnees, id)`, puis `apres(player)` et publie l'état si elle a réussi.
-- `id` n'est accepté que s'il est une chaîne (il est ignoré par les actions qui n'en ont pas besoin).
local function brancher(nom: string, action: (Profil.Donnees, string) -> any, apres: ((Player) -> ())?)
	creerRemote(nom).OnServerEvent:Connect(function(player, id: unknown)
		local donnees = Donnees.de(player)
		if donnees == nil or (id ~= nil and typeof(id) ~= "string") then
			return
		end
		if action(donnees, (id or "") :: string) then
			if apres then
				apres(player)
			end
			Donnees.publier(player)
		end
	end)
end

function Ameliorations.demarrer()
	brancher("AcheterPlateforme", Profil.acheterPlateforme, Invocation.charger)
	brancher("AcheterPlace", Profil.acheterPlace)
	brancher("MonterNiveau", Profil.monterNiveau)
	brancher("Revendre", Profil.revendre, Aquarium.charger)
	brancher("AcheterBoost", function(donnees)
		return Profil.acheterBoost(donnees, workspace:GetServerTimeNow())
	end)
	creerRemote("AppliquerAlteration").OnServerEvent:Connect(function(player, id: unknown, alteration: unknown)
		local donnees = Donnees.de(player)
		if donnees == nil or typeof(id) ~= "string" or typeof(alteration) ~= "string" then
			return
		end
		if Profil.appliquerAlteration(donnees, id, alteration) then
			Aquarium.charger(player)
			Donnees.publier(player)
		end
	end)
end

return Ameliorations
