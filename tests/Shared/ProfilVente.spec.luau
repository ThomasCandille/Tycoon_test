--!strict
-- Collecte et vente en deux étapes : collecteur → sac → pièces au cours de la Bourse.
local Loader = require("../lib/Loader")
local egal = require("../lib/egal")

local Profil = Loader.load("Profil")

return {
	["collecter vide le collecteur dans le sac"] = function()
		local donnees = Profil.nouveau()
		donnees.collecteur = 1200.5
		donnees.sac = 100
		egal(Profil.collecter(donnees), 1200.5)
		egal(donnees.collecteur, 0)
		egal(donnees.sac, 1300.5)
	end,

	["vendre convertit tout le sac au cours, arrondi à la pièce inférieure"] = function()
		local donnees = Profil.nouveau()
		donnees.sac = 1000.9
		donnees.argent = 50
		egal(Profil.vendre(donnees, 1.5), 1501)
		egal(donnees.argent, 1551)
		egal(donnees.sac, 0)
	end,

	["vendre un sac vide ne rapporte rien"] = function()
		local donnees = Profil.nouveau()
		egal(Profil.vendre(donnees, 2), 0)
		egal(donnees.argent, 0)
	end,
}
