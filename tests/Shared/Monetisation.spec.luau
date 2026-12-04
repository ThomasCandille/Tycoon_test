--!strict
-- Achats Robux (lot 10) : contenu des produits, reçus attribués une seule fois, GamePass et boosts Robux.
local Loader = require("../lib/Loader")
local egal = require("../lib/egal")

local Bonus = Loader.load("Bonus")
local MonetisationConfig = Loader.load("MonetisationConfig")
local Profil = Loader.load("Profil")

local P = MonetisationConfig.Produits
local T = 1_000_000

-- Teste a ≈ b (calculs en virgule flottante).
local function proche(a: number, b: number)
	assert(math.abs(a - b) < 1e-9, `obtenu {a}, attendu {b}`)
end

return {
	["un reçu n'est attribué qu'une fois"] = function()
		local donnees = Profil.nouveau()
		egal(Profil.attribuerRecu(donnees, "A1", P.Inventaire50, T), true)
		egal(Profil.attribuerRecu(donnees, "A1", P.Inventaire50, T), false)
		egal(Profil.tailleInventaire(donnees), 150)
	end,

	["seuls les derniers reçus sont gardés"] = function()
		local donnees = Profil.nouveau()
		for i = 1, MonetisationConfig.RecusGardes + 5 do
			Profil.attribuerRecu(donnees, tostring(i), P.ObjetNature, T)
		end
		egal(#donnees.recus, MonetisationConfig.RecusGardes)
		egal(donnees.recus[1], "6")
		egal(donnees.objetsAlteration.Nature, MonetisationConfig.RecusGardes + 5)
	end,

	["places Robux : la bonne tranche de prix, jusqu'à 20"] = function()
		local donnees = Profil.nouveau()
		donnees.places = 10
		egal(Profil.produitDisponible(donnees, P.Place11a12), true)
		egal(Profil.produitDisponible(donnees, P.Place13a15), false)
		Profil.donnerProduit(donnees, P.Place11a12, T)
		Profil.donnerProduit(donnees, P.Place11a12, T)
		egal(donnees.places, 12)
		egal(Profil.produitDisponible(donnees, P.Place11a12), false)
		egal(Profil.produitDisponible(donnees, P.Place13a15), true)
		donnees.places = 20
		Profil.donnerProduit(donnees, P.Place19a20, T)
		egal(donnees.places, 20)
		egal(Profil.prixPlace(donnees), nil) -- plus de place en pièces après la 10e
	end,

	["décoration Robux : une seule par niveau, hors hausse de prix, bonus propre"] = function()
		local donnees = Profil.nouveau()
		Profil.donnerProduit(donnees, P.Deco15, T)
		egal(Profil.produitDisponible(donnees, P.Deco15), false)
		egal(Profil.produitDisponible(donnees, P.Deco5), true)
		egal(Profil.prixDecoration(donnees, "Algue"), 30_000)
		egal(Profil.prixDecoration(donnees, "RobuxChateau"), nil)
		local id = next(donnees.decorations) :: string
		Profil.placerDecoration(donnees, id)
		proche(Bonus.permanent(donnees), 1.15)
	end,

	["boosts Robux : ×2 et ×3 s'additionnent, racheter prolonge"] = function()
		local donnees = Profil.nouveau()
		Profil.donnerProduit(donnees, P.BoostX2, T)
		egal(Bonus.boostRobux(donnees, T + 10), 2)
		Profil.donnerProduit(donnees, P.BoostX3, T)
		egal(Bonus.boostRobux(donnees, T + 10), 4)
		Profil.donnerProduit(donnees, P.BoostX2, T + 60)
		egal(donnees.boostRobuxFin.x2, T + 3600)
		egal(Bonus.boostRobux(donnees, T + 2000), 2)
		egal(Bonus.boostRobux(donnees, T + 3600), 1)
	end,

	["GamePass ×2 : multiplie la production, boosts compris"] = function()
		local donnees = Profil.nouveau()
		donnees.gamepass.Production2 = true
		Profil.donnerProduit(donnees, P.BoostX2, T)
		donnees.boostFin = T + 600
		egal(Bonus.total(donnees, T + 1), 2 * 2 * 2)
	end,

	["Gold et Cosmic ne sont pas vendus en Robux"] = function()
		for _, produit in MonetisationConfig.Produits do
			assert(produit.alteration ~= "Gold" and produit.alteration ~= "Cosmic", produit.nom)
		end
	end,
}
