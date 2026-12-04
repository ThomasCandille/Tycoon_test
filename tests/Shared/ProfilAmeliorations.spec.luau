--!strict
-- Améliorations (plateforme, places, niveaux) et revente.
local Loader = require("../lib/Loader")
local egal = require("../lib/egal")

local Profil = Loader.load("Profil")

return {
	["acheter la plateforme 2 coûte 600 000 et s'arrête au niveau 5"] = function()
		local donnees = Profil.nouveau()
		donnees.argent = 599_999
		egal(Profil.acheterPlateforme(donnees), false)
		donnees.argent = 600_000
		egal(Profil.acheterPlateforme(donnees), true)
		egal(donnees.plateforme, 2)
		egal(donnees.argent, 0)
		donnees.plateforme = 5
		donnees.argent = 1e12
		egal(Profil.prixPlateforme(donnees), nil)
		egal(Profil.acheterPlateforme(donnees), false)
		egal(donnees.argent, 1e12)
	end,

	["acheter des places suit la grille du GDD jusqu'à 10"] = function()
		local donnees = Profil.nouveau()
		donnees.argent = 6_000 + 30_000
		egal(Profil.acheterPlace(donnees), true) -- 3e place
		egal(Profil.acheterPlace(donnees), true) -- 4e place
		egal(donnees.places, 4)
		egal(donnees.argent, 0)
		donnees.places = 10
		donnees.argent = 1e12
		egal(Profil.acheterPlace(donnees), false)
		egal(donnees.places, 10)
	end,

	["monter un niveau débite le prix et s'arrête au niveau 50"] = function()
		local donnees = Profil.nouveau()
		local id = Profil.ajouterAnimal(donnees, "Rare1")
		donnees.argent = 12_000
		egal(Profil.monterNiveau(donnees, id), true)
		egal(donnees.animaux[id].niveau, 2)
		egal(donnees.argent, 0)
		egal(Profil.monterNiveau(donnees, id), false) -- plus d'argent
		donnees.animaux[id].niveau = 50
		donnees.argent = 1e15
		egal(Profil.monterNiveau(donnees, id), false)
		egal(Profil.monterNiveau(donnees, "inconnu"), false)
	end,

	["revendre retire l'animal et paie 3 s de production de base, niveaux exclus"] = function()
		local donnees = Profil.nouveau()
		local id = Profil.ajouterAnimal(donnees, "Commun1", "Gold")
		donnees.animaux[id].niveau = 30
		Profil.placer(donnees, id)
		egal(Profil.revendre(donnees, id), 2220)
		egal(donnees.animaux[id], nil)
		egal(donnees.argent, 2220)
		egal(Profil.productionTotale(donnees), 0)
		egal(Profil.revendre(donnees, id), nil)
	end,
}
