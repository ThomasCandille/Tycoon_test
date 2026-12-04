--!strict
-- Production en jeu et gains hors ligne (lot 6).
local Loader = require("../lib/Loader")
local egal = require("../lib/egal")

local Profil = Loader.load("Profil")

-- Joueur avec un Rare 2 placé (600/s), dernière production à t = 1000.
local function joueur()
	local donnees = Profil.nouveau()
	Profil.placer(donnees, Profil.ajouterAnimal(donnees, "Rare2"))
	donnees.derniereProduction = 1000
	return donnees
end

return {
	["produire verse la production depuis le dernier versement"] = function()
		local donnees = joueur()
		egal(Profil.produire(donnees, 1002), 1200)
		egal(donnees.collecteur, 1200)
		egal(donnees.derniereProduction, 1002)
	end,

	["produire double avec le boost actif, pas après sa fin"] = function()
		local donnees = joueur()
		donnees.boostFin = 1500
		egal(Profil.produire(donnees, 1001), 1200)
		donnees.derniereProduction = 1600
		egal(Profil.produire(donnees, 1601), 600)
	end,

	["un premier versement (jamais produit) ne donne rien"] = function()
		local donnees = Profil.nouveau()
		Profil.placer(donnees, Profil.ajouterAnimal(donnees, "Rare2"))
		egal(Profil.produire(donnees, 5000), 0)
		egal(donnees.derniereProduction, 5000)
	end,

	["hors ligne : production de l'absence, plafonnée à 2 h"] = function()
		local donnees = joueur()
		local gain, ecoule = Profil.gainsHorsLigne(donnees, 1000 + 3600, 7200)
		egal(ecoule, 3600)
		egal(gain, 600 * 3600)
		donnees.derniereProduction = 0 + 1
		gain, ecoule = Profil.gainsHorsLigne(donnees, 1 + 86400, 7200)
		egal(ecoule, 7200)
		egal(gain, 600 * 7200)
	end,

	["hors ligne : le boost ne compte pas, et une horloge qui recule ne retire rien"] = function()
		local donnees = joueur()
		donnees.boostFin = 1e12
		local gain = Profil.gainsHorsLigne(donnees, 1100, 7200)
		egal(gain, 600 * 100)
		local avant = donnees.collecteur
		egal((Profil.gainsHorsLigne(donnees, 900, 7200)), 0)
		egal(donnees.collecteur, avant)
	end,
}
