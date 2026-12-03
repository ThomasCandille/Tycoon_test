--!strict
local Loader = require("../lib/Loader")
local Rng = require("../lib/Rng")
local egal = require("../lib/egal")

local AnimauxConfig = Loader.load("AnimauxConfig")
local Profil = Loader.load("Profil")

return {
	["un nouveau joueur démarre à 0 pièce, plateforme 1, 2 places, sans animal"] = function()
		local donnees = Profil.nouveau()
		egal(donnees.argent, 0)
		egal(donnees.plateforme, 1)
		egal(donnees.places, 2)
		egal(next(donnees.animaux), nil)
		egal(donnees.cadeauRecu, false)
	end,

	["deux nouveaux profils ne partagent pas leurs tables"] = function()
		local a, b = Profil.nouveau(), Profil.nouveau()
		Profil.ajouterAnimal(a, "Commun1")
		egal(next(b.animaux), nil)
	end,

	["le cadeau de bienvenue donne un Rare niveau 1, une seule fois"] = function()
		local donnees = Profil.nouveau()
		local id = Profil.offrirCadeau(donnees, Rng.graine(1))
		assert(id, "pas de cadeau")
		local animal = donnees.animaux[id]
		egal(AnimauxConfig.ParId[animal.espece].rarete, "Rare")
		egal(animal.niveau, 1)
		egal(animal.alteration, nil)
		egal(Profil.offrirCadeau(donnees, Rng.graine(1)), nil)
	end,

	["les ids d'animaux sont uniques et ne sont jamais réutilisés"] = function()
		local donnees = Profil.nouveau()
		local a = Profil.ajouterAnimal(donnees, "Commun1")
		donnees.animaux[a] = nil
		local b = Profil.ajouterAnimal(donnees, "Commun2")
		assert(a ~= b, "id réutilisé")
	end,
}
