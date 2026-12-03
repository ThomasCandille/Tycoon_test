--!strict
local Loader = require("../lib/Loader")
local Rng = require("../lib/Rng")

local AnimauxConfig = Loader.load("AnimauxConfig")
local Tirage = Loader.load("Tirage")

local N = 200_000

return {
	["les bornes du générateur donnent la rareté la plus commune et la plus rare"] = function()
		assert(Tirage.rarete(1, Rng.suite({ 0 })) == "Commun", "borne basse")
		assert(Tirage.rarete(1, Rng.suite({ 0.99999 })) == "Mythique", "borne haute")
	end,

	["la répartition des raretés suit la plateforme 1"] = function()
		local rng = Rng.graine(42)
		local compte = {}
		for _ = 1, N do
			local rarete = Tirage.rarete(1, rng)
			compte[rarete] = (compte[rarete] or 0) + 1
		end
		local attendu = { Commun = 75, Rare = 20, Epique = 4.5 }
		for rarete, pourcent in attendu do
			local mesure = compte[rarete] / N * 100
			assert(math.abs(mesure - pourcent) < 0.5, `{rarete} : {mesure} % au lieu de {pourcent} %`)
		end
	end,

	["un animal tiré appartient à la rareté demandée"] = function()
		local rng = Rng.graine(7)
		for _, rarete in AnimauxConfig.Raretes do
			for _ = 1, 100 do
				assert(AnimauxConfig.ParId[Tirage.animal(rarete, rng)].rarete == rarete, rarete)
			end
		end
	end,

	["environ 4 % des invocations sortent altérées"] = function()
		local rng = Rng.graine(3)
		local alteres = 0
		for _ = 1, N do
			if Tirage.invocation(1, rng).alteration then
				alteres += 1
			end
		end
		local mesure = alteres / N * 100
		assert(math.abs(mesure - 4) < 0.2, `{mesure} %`)
	end,

	["la Bourse reste entre ×0,5 et ×2 avec une moyenne de ×1,10"] = function()
		local rng = Rng.graine(99)
		local somme, auMoins15 = 0, 0
		for _ = 1, N do
			local cours = Tirage.coursBourse(rng)
			assert(cours >= 0.5 and cours <= 2, `cours hors bornes : {cours}`)
			somme += cours
			if cours >= 1.5 then
				auMoins15 += 1
			end
		end
		local moyenne = somme / N
		assert(math.abs(moyenne - 1.10) < 0.01, `moyenne {moyenne}`)
		assert(math.abs(auMoins15 / N - 0.12) < 0.005, `cours ≥ ×1,5 : {auMoins15 / N}`)
	end,
}
