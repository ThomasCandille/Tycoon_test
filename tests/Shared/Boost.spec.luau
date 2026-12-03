--!strict
-- Boost de la boutique : ×2 pendant 10 min, 20 min de recharge, prix = 4 min de production de base (lot 8).
local Loader = require("../lib/Loader")
local egal = require("../lib/egal")

local Profil = Loader.load("Profil")

-- Joueur avec 2 places : un Rare 2 placé (600/s) et un Commun 1 (185/s) dans l'inventaire.
local function joueur()
	local donnees = Profil.nouveau()
	Profil.placer(donnees, Profil.ajouterAnimal(donnees, "Rare2"))
	Profil.ajouterAnimal(donnees, "Commun1")
	return donnees
end

return {
	["le prix vaut 4 min de la production atteignable, même animaux retirés"] = function()
		local donnees = joueur()
		egal(Profil.prixBoost(donnees), (600 + 185) * 240)
		for id in donnees.animaux do
			Profil.retirer(donnees, id)
		end
		egal(Profil.prixBoost(donnees), (600 + 185) * 240)
	end,

	["seuls les meilleurs animaux, dans la limite des places, comptent"] = function()
		local donnees = joueur()
		Profil.ajouterAnimal(donnees, "Commun2") -- 3e animal, 2 places seulement
		egal(Profil.productionPotentielle(donnees), 600 + 195)
	end,

	["acheter : actif 10 min, puis 20 min de recharge, puis de nouveau disponible"] = function()
		local donnees = joueur()
		local prix = Profil.prixBoost(donnees)
		donnees.argent = prix * 2
		egal(Profil.etatBoost(donnees, 0), "disponible")
		egal(Profil.acheterBoost(donnees, 1000), true)
		egal(donnees.argent, prix)
		egal(Profil.etatBoost(donnees, 1000 + 599), "actif")
		egal(Profil.acheterBoost(donnees, 1000 + 599), false)
		egal(Profil.etatBoost(donnees, 1000 + 600), "recharge")
		egal(Profil.acheterBoost(donnees, 1000 + 1799), false)
		egal(donnees.argent, prix)
		egal(Profil.etatBoost(donnees, 1000 + 1800), "disponible")
		egal(Profil.acheterBoost(donnees, 1000 + 1800), true)
	end,

	["pas assez d'argent : refusé, rien ne change"] = function()
		local donnees = joueur()
		donnees.argent = Profil.prixBoost(donnees) - 1
		egal(Profil.acheterBoost(donnees, 1000), false)
		egal(donnees.boostFin, 0)
	end,
}
