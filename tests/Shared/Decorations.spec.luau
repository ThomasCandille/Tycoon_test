--!strict
-- Décorations (lot 7) : déblocage, prix croissant, grille, bonus de production.
local Loader = require("../lib/Loader")
local egal = require("../lib/egal")

local Bonus = Loader.load("Bonus")
local Profil = Loader.load("Profil")

-- Teste a ≈ b (calculs en virgule flottante).
local function proche(a: number, b: number)
	assert(math.abs(a - b) < 1e-9, `obtenu {a}, attendu {b}`)
end

return {
	["un palier n'est achetable qu'avec la plateforme qui le débloque"] = function()
		local donnees = Profil.nouveau()
		egal(Profil.prixDecoration(donnees, "Algue"), 30_000)
		egal(Profil.prixDecoration(donnees, "Corail"), nil)
		donnees.plateforme = 2
		egal(Profil.prixDecoration(donnees, "Corail"), 600_000)
		egal(Profil.prixDecoration(donnees, "Inconnue"), nil)
	end,

	["chaque décoration possédée rend la suivante 15 % plus chère, inventaire compris"] = function()
		local donnees = Profil.nouveau()
		donnees.argent = 1e9
		Profil.acheterDecoration(donnees, "Algue")
		egal(Profil.prixDecoration(donnees, "Algue"), 34_500)
		Profil.acheterDecoration(donnees, "Rocher")
		egal(Profil.prixDecoration(donnees, "Algue"), math.floor(30_000 * 1.15 ^ 2))
		egal(donnees.argent, 1e9 - 30_000 - 34_500)
	end,

	["achat refusé sans argent ou palier verrouillé"] = function()
		local donnees = Profil.nouveau()
		donnees.argent = 29_999
		egal(Profil.acheterDecoration(donnees, "Algue"), nil)
		donnees.argent = 1e9
		egal(Profil.acheterDecoration(donnees, "Trident"), nil)
		egal(next(donnees.decorations), nil)
	end,

	["la grille a 3 cases par place ; retirer libère la case"] = function()
		local donnees = Profil.nouveau() -- 2 places : 6 cases
		donnees.argent = 1e12
		local ids = {}
		for i = 1, 7 do
			ids[i] = Profil.acheterDecoration(donnees, "Algue") :: string
		end
		for i = 1, 6 do
			egal(Profil.placerDecoration(donnees, ids[i]), i)
		end
		egal(Profil.placerDecoration(donnees, ids[7]), nil)
		egal(Profil.retirerDecoration(donnees, ids[2]), true)
		egal(Profil.placerDecoration(donnees, ids[7]), 2)
		egal(Profil.retirerDecoration(donnees, ids[2]), false)
	end,

	["seules les décorations posées donnent leur bonus, additionnés"] = function()
		local donnees = Profil.nouveau()
		donnees.argent = 1e12
		donnees.plateforme = 5
		local algue = Profil.acheterDecoration(donnees, "Algue") :: string
		local cristal = Profil.acheterDecoration(donnees, "Cristal") :: string
		Profil.acheterDecoration(donnees, "Trident") -- reste dans l'inventaire
		Profil.placerDecoration(donnees, algue)
		Profil.placerDecoration(donnees, cristal)
		proche(Bonus.permanent(donnees), 1.22)
		Profil.placer(donnees, Profil.ajouterAnimal(donnees, "Rare2"))
		donnees.derniereProduction = 1000
		proche(Profil.produire(donnees, 1010), 600 * 1.22 * 10)
	end,
}
