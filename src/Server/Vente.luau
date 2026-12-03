--!strict
-- Collecte (prompt « Collecter » du collecteur) et vente au cours de la Bourse (prompt « Vendre » du point de vente).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Profil = require(ReplicatedStorage.Shared.Profil)
local Bourse = require(script.Parent.Bourse)
local Donnees = require(script.Parent.Donnees)
local Prompts = require(script.Parent.Prompts)

local Vente = {}

function Vente.demarrer()
	Prompts.brancher("Collecteur", "Collecter", function(player)
		local donnees = Donnees.de(player)
		if donnees and Profil.collecter(donnees) > 0 then
			player:SetAttribute("Collecteur", 0)
			Donnees.publier(player)
		end
	end)
	Prompts.brancher("PointDeVente", "Vendre", function(player)
		local donnees = Donnees.de(player)
		if donnees and Profil.vendre(donnees, Bourse.cours()) > 0 then
			Donnees.publier(player)
		end
	end)
end

return Vente
