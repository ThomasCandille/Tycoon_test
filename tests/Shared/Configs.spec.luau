--!strict
-- Cohérence des configs avec les règles du GDD.
local Loader = require("../lib/Loader")

local AnimauxConfig = Loader.load("AnimauxConfig")
local AlterationsConfig = Loader.load("AlterationsConfig")
local BourseConfig = Loader.load("BourseConfig")
local Economie = Loader.load("Economie")
local InvocationConfig = Loader.load("InvocationConfig")

local function proche(a: number, b: number, tolerance: number): boolean
	return math.abs(a - b) <= tolerance
end

return {
	["les probabilités de chaque plateforme font 100 %"] = function()
		for niveau, plateforme in InvocationConfig.Plateformes do
			local total = 0
			for _, rarete in AnimauxConfig.Raretes do
				total += plateforme.probas[rarete]
			end
			assert(proche(total, 100, 1e-9), `plateforme {niveau} : {total} %`)
		end
	end,

	["les poids des altérations et de la Bourse font 100 %"] = function()
		local total = 0
		for _, alteration in AlterationsConfig.Liste do
			total += alteration.poids
		end
		assert(total == 100, `altérations : {total} %`)
		total = 0
		for _, tranche in BourseConfig.Tranches do
			total += tranche.poids
		end
		assert(total == 100, `Bourse : {total} %`)
	end,

	["dans une rareté : poids à 100 %, moyenne = base, le plus rare produit le plus"] = function()
		for _, rarete in AnimauxConfig.Raretes do
			local poids, moyenne = 0, 0
			local precedent = nil
			for _, animal in AnimauxConfig.Liste do
				if animal.rarete == rarete then
					poids += animal.poids
					moyenne += animal.poids * animal.production / 100
					if precedent then
						assert(animal.poids < precedent.poids, `{animal.id} doit être plus rare que {precedent.id}`)
						assert(animal.production > precedent.production, `{animal.id} doit produire plus`)
					end
					precedent = animal
				end
			end
			assert(poids == 100, `{rarete} : poids {poids} %`)
			assert(proche(moyenne, AnimauxConfig.ProductionBase[rarete], 1e-9), `{rarete} : moyenne {moyenne}`)
		end
	end,

	["la revente moyenne d'un tirage reste sous le prix d'une invocation"] = function()
		-- Espérance exacte : somme sur raretés × animaux × (sans altération | chaque altération).
		for niveau, plateforme in InvocationConfig.Plateformes do
			local esperance = 0
			for _, animal in AnimauxConfig.Liste do
				local pAnimal = plateforme.probas[animal.rarete] / 100 * animal.poids / 100
				local reventeMoyenne = (1 - AlterationsConfig.TauxInvocation) * Economie.prixRevente(animal.id)
				for _, alteration in AlterationsConfig.Liste do
					reventeMoyenne += AlterationsConfig.TauxInvocation * alteration.poids / 100 * Economie.prixRevente(
						animal.id,
						alteration.id
					)
				end
				esperance += pAnimal * reventeMoyenne
			end
			assert(
				esperance < plateforme.prixTirage,
				`plateforme {niveau} : revente {esperance} ≥ {plateforme.prixTirage}`
			)
		end
	end,
}
