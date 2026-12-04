--!strict
-- Objets d'altération de la boutique (lot 9) : prix validés le 03/12/2026, Nature / Bronze / Silver seulement.
local Loader = require("../lib/Loader")
local egal = require("../lib/egal")

local Economie = Loader.load("Economie")
local Profil = Loader.load("Profil")

return {
	["prix = base de la rareté × (multiplicateur − 1) × rentabilité"] = function()
		local donnees = Profil.nouveau()
		local commun = Profil.ajouterAnimal(donnees, "Commun5") -- la rareté compte, pas l'animal
		local rare = Profil.ajouterAnimal(donnees, "Rare1")
		local mythique = Profil.ajouterAnimal(donnees, "Mythique1")
		egal(Profil.prixAlteration(donnees, commun, "Nature"), 60_000)
		egal(Profil.prixAlteration(donnees, rare, "Bronze"), 540_000)
		egal(Profil.prixAlteration(donnees, rare, "Silver"), 1_800_000)
		egal(Profil.prixAlteration(donnees, mythique, "Silver"), 48_600_000)
	end,

	["Gold et Cosmic ne sont pas vendus ; ni altération identique ni animal inconnu"] = function()
		local donnees = Profil.nouveau()
		local id = Profil.ajouterAnimal(donnees, "Rare1", "Bronze")
		egal(Profil.prixAlteration(donnees, id, "Gold"), nil)
		egal(Profil.prixAlteration(donnees, id, "Cosmic"), nil)
		egal(Profil.prixAlteration(donnees, id, "Bronze"), nil)
		egal(Profil.prixAlteration(donnees, "inconnu", "Nature"), nil)
		egal(Profil.prixAlteration(donnees, id, "Inconnue"), nil)
	end,

	["appliquer débite le prix et remplace l'altération"] = function()
		local donnees = Profil.nouveau()
		local id = Profil.ajouterAnimal(donnees, "Rare2", "Cosmic")
		donnees.argent = 180_000
		egal(Profil.appliquerAlteration(donnees, id, "Nature"), true)
		egal(donnees.animaux[id].alteration, "Nature")
		egal(donnees.argent, 0)
		egal(Economie.production("Rare2", 1, "Nature"), 900)
		egal(Profil.appliquerAlteration(donnees, id, "Bronze"), false) -- plus d'argent
		egal(donnees.animaux[id].alteration, "Nature")
	end,
}
