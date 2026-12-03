--!strict
-- Valeurs de référence : tableau « Exemple : animal Rare » de l'annexe du GDD.
local Loader = require("../lib/Loader")
local egal = require("../lib/egal")

local Economie = Loader.load("Economie")

return {
	["production : niveaux ×1,10 et altération"] = function()
		egal(Economie.production("Rare2", 1), 600)
		egal(math.floor(Economie.production("Rare2", 10)), 1414) -- GDD : ≈ 1 400 /s
		egal(math.floor(Economie.production("Rare2", 30)), 9517) -- GDD : ≈ 9 500 /s
		egal(Economie.production("Rare2", 1, "Cosmic"), 3000)
	end,

	["prix des niveaux d'un animal Rare"] = function()
		egal(Economie.prixNiveau("Rare1", 1), 12_000)
		egal(Economie.prixNiveau("Rare1", 10), 127_253) -- GDD : 127 000
		egal(Economie.prixNiveau("Rare4", 20), 1_754_304) -- GDD : 1,7 M ; même rareté, même prix
		egal(Economie.prixNiveau("Rare1", 50), nil)
	end,

	["revente : 3 s de production de base, altération comprise"] = function()
		egal(Economie.prixRevente("Commun1"), 555)
		egal(Economie.prixRevente("Commun1", "Gold"), 2220)
	end,

	["vente de ressource au cours de la Bourse"] = function()
		egal(Economie.vente(1000, 1.5), 1500)
		egal(Economie.vente(1000, 0.5), 500)
	end,
}
