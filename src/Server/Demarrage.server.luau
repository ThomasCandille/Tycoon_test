--!strict
-- Point d'entrée du serveur : démarre les systèmes et enchaîne l'arrivée et le départ des joueurs.
local Players = game:GetService("Players")

local Aquarium = require(script.Parent.Aquarium)
local Donnees = require(script.Parent.Donnees)
local Invocation = require(script.Parent.Invocation)
local Parcelles = require(script.Parent.Parcelles)

Aquarium.demarrer()
Invocation.demarrer()

Players.PlayerRemoving:Connect(function(player)
	Aquarium.vider(player)
	Parcelles.liberer(player)
end)

Donnees.demarrer(function(player)
	Parcelles.attribuer(player)
	Aquarium.charger(player)
	Invocation.charger(player)
end)
