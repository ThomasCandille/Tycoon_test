--!strict
-- Invocation, placement et production (logique pure du profil).
local Loader = require("../lib/Loader")
local Rng = require("../lib/Rng")
local egal = require("../lib/egal")

local Profil = Loader.load("Profil")

return {
	["invoquer débite le prix de la plateforme et ajoute l'animal"] = function()
		local donnees = Profil.nouveau()
		donnees.cadeauRecu = true
		donnees.argent = 5000
		local id, resultat = Profil.invoquer(donnees, Rng.graine(5))
		assert(id, `refusé : {resultat}`)
		egal(donnees.argent, 2000)
		egal(donnees.animaux[id].espece, (resultat :: any).espece)
	end,

	["invoquer sans assez d'argent est refusé sans rien débiter"] = function()
		local donnees = Profil.nouveau()
		donnees.cadeauRecu = true
		donnees.argent = 2999
		local id, raison = Profil.invoquer(donnees, Rng.graine(5))
		egal(id, nil)
		egal(raison, "argent")
		egal(donnees.argent, 2999)
	end,

	["invoquer avec l'inventaire plein est refusé"] = function()
		local donnees = Profil.nouveau()
		donnees.cadeauRecu = true
		donnees.argent = 1e9
		for _ = 1, 100 do
			Profil.ajouterAnimal(donnees, "Commun1")
		end
		local id, raison = Profil.invoquer(donnees, Rng.graine(5))
		egal(id, nil)
		egal(raison, "inventaire")
		egal(donnees.argent, 1e9)
	end,

	["placer prend la première place libre, dans la limite des places"] = function()
		local donnees = Profil.nouveau() -- 2 places
		local a = Profil.ajouterAnimal(donnees, "Commun1")
		local b = Profil.ajouterAnimal(donnees, "Commun2")
		local c = Profil.ajouterAnimal(donnees, "Commun3")
		egal(Profil.placer(donnees, a), 1)
		egal(Profil.placer(donnees, a), nil) -- déjà placé
		egal(Profil.placer(donnees, b), 2)
		egal(Profil.placer(donnees, c), nil) -- aquarium plein
		egal(Profil.retirer(donnees, a), true)
		egal(Profil.placer(donnees, c), 1)
		egal(Profil.placer(donnees, "inconnu"), nil)
		egal(Profil.retirer(donnees, a), false)
	end,

	["seuls les animaux placés produisent, niveaux et altérations compris"] = function()
		local donnees = Profil.nouveau()
		local a = Profil.ajouterAnimal(donnees, "Rare2") -- 600/s
		local b = Profil.ajouterAnimal(donnees, "Commun1", "Bronze") -- 185 × 2
		Profil.ajouterAnimal(donnees, "Mythique1") -- dans l'inventaire : ne produit pas
		Profil.placer(donnees, a)
		Profil.placer(donnees, b)
		egal(Profil.productionTotale(donnees), 970)
	end,
}
