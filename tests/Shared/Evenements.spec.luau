--!strict
-- Événements (lot 11) : calendrier, positions, gains du banc et charges d'étoile.
local Loader = require("../lib/Loader")
local Rng = require("../lib/Rng")
local egal = require("../lib/egal")

local AlterationsConfig = Loader.load("AlterationsConfig")
local AnimauxConfig = Loader.load("AnimauxConfig")
local Economie = Loader.load("Economie")
local Evenements = Loader.load("Evenements")
local InvocationConfig = Loader.load("InvocationConfig")
local Profil = Loader.load("Profil")
local Tirage = Loader.load("Tirage")

return {
	["calendrier : 90 s d'événement toutes les 10 min, préavis 30 s, banc et étoiles alternent"] = function()
		local e = Evenements.etat(6000) -- début du cycle 10 (pair)
		egal(e.phase, "actif")
		egal(e.type, "Banc")
		egal(e.fin, 6090)
		egal(Evenements.etat(6089).phase, "actif")
		egal(Evenements.etat(6090).phase, "aucun")
		e = Evenements.etat(6570)
		egal(e.phase, "preavis")
		egal(e.type, "Etoiles")
		egal(e.debut, 6600)
		egal(Evenements.etat(6569).phase, "aucun")
		egal(Evenements.etat(6600).type, "Etoiles")
	end,

	["positions : poissons sur leur cercle, étoiles dans la zone"] = function()
		for i = 1, 16 do
			local x, _, z = Evenements.positionPoisson(i, 6030, 6000)
			assert(math.abs(math.sqrt(x * x + z * z) - 18) < 1e-6, "poisson hors du cercle")
		end
		for i = 1, 10 do
			local x, _, z = Evenements.positionEtoile(i, 6600)
			assert(math.sqrt(x * x + z * z) <= 20, "étoile hors de la zone")
		end
	end,

	["un poisson rapporte 15 s de production, décorations comprises"] = function()
		local donnees = Profil.nouveau()
		Profil.placer(donnees, Profil.ajouterAnimal(donnees, "Rare2"))
		donnees.boostFin = 1e12 -- le boost ne compte pas
		egal(Profil.attraperPoisson(donnees), 9000)
		egal(donnees.collecteur, 9000)
	end,

	["charges d'étoile : maximum 20, une consommée par invocation"] = function()
		local donnees = Profil.nouveau()
		for _ = 1, 20 do
			egal(Profil.ramasserEtoile(donnees), true)
		end
		egal(Profil.ramasserEtoile(donnees), false)
		donnees.argent = 3000
		donnees.cadeauRecu = true
		Profil.invoquer(donnees, Rng.graine(1))
		egal(donnees.chargesEtoiles, 19)
	end,

	["avec une charge, environ 1 % de Cosmic"] = function()
		local rng = Rng.graine(11)
		local cosmic, n = 0, 200_000
		for _ = 1, n do
			if Tirage.invocation(1, rng, 0.01).alteration == "Cosmic" then
				cosmic += 1
			end
		end
		local mesure = cosmic / n
		assert(math.abs(mesure - 0.0108) < 0.001, `Cosmic : {mesure}`)
	end,

	["la revente moyenne reste sous le prix, même avec une charge à chaque tirage"] = function()
		for niveau, plateforme in InvocationConfig.Plateformes do
			local esperance = 0
			for _, animal in AnimauxConfig.Liste do
				local p = plateforme.probas[animal.rarete] / 100 * animal.poids / 100
				-- pire cas : 1 % de Cosmic en plus des altérations normales
				local revente = Economie.prixRevente(animal.id) + 0.01 * Economie.prixRevente(animal.id, "Cosmic")
				for _, alteration in AlterationsConfig.Liste do
					revente += AlterationsConfig.TauxInvocation * alteration.poids / 100 * Economie.prixRevente(
						animal.id,
						alteration.id
					)
				end
				esperance += p * revente
			end
			assert(esperance < plateforme.prixTirage, `plateforme {niveau} : {esperance}`)
		end
	end,
}
