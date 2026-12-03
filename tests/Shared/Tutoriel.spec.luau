--!strict
-- Tutoriel (lot 13) : cadeau par invocation gratuite, étapes dans l'ordre, migration des anciens profils.
local Loader = require("../lib/Loader")
local Rng = require("../lib/Rng")
local egal = require("../lib/egal")

local AnimauxConfig = Loader.load("AnimauxConfig")
local Profil = Loader.load("Profil")
local TutorielConfig = Loader.load("TutorielConfig")

return {
	["la première invocation est gratuite et donne un Rare"] = function()
		local donnees = Profil.nouveau()
		local id, resultat = Profil.invoquer(donnees, Rng.graine(2))
		assert(id, `refusé : {resultat}`)
		egal(AnimauxConfig.ParId[(resultat :: any).espece].rarete, "Rare")
		egal(donnees.argent, 0)
		egal(donnees.cadeauRecu, true)
		local _, raison = Profil.invoquer(donnees, Rng.graine(2))
		egal(raison, "argent") -- la suivante est payante
	end,

	["le parcours des 3 premières minutes termine le tutoriel"] = function()
		local donnees = Profil.nouveau()
		local rng = Rng.graine(3)
		egal(donnees.tutoriel, 1)
		Profil.collecter(donnees) -- hors ordre : rien
		egal(donnees.tutoriel, 1)
		local id = Profil.invoquer(donnees, rng) :: string
		egal(donnees.tutoriel, 2)
		Profil.placer(donnees, id)
		egal(donnees.tutoriel, 3)
		donnees.collecteur = 20_000
		Profil.collecter(donnees)
		Profil.vendre(donnees, 1)
		egal(donnees.tutoriel, 5)
		Profil.invoquer(donnees, rng)
		egal(donnees.tutoriel, 6)
		Profil.acheterPlace(donnees)
		egal(donnees.tutoriel, #TutorielConfig + 1)
		egal(Profil.avancerTutoriel(donnees, "place"), false)
	end,

	["collecter ou vendre à vide ne fait pas avancer"] = function()
		local donnees = Profil.nouveau()
		donnees.tutoriel = 3
		Profil.collecter(donnees)
		egal(donnees.tutoriel, 3)
		donnees.tutoriel = 4
		Profil.vendre(donnees, 1.5)
		egal(donnees.tutoriel, 4)
	end,

	["un profil de la version 1 passe le tutoriel"] = function()
		local donnees = Profil.nouveau()
		donnees.version = 1
		Profil.migrer(donnees)
		egal(donnees.tutoriel, #TutorielConfig + 1)
		egal(donnees.version, Profil.VERSION)
		local neuf = Profil.nouveau()
		Profil.migrer(neuf)
		egal(neuf.tutoriel, 1)
	end,
}
