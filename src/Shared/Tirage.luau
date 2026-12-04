--!strict
-- Tirages aléatoires du jeu : invocation (rareté → animal → altération) et cours de la Bourse.
-- Le générateur est injecté (un Random en jeu, un générateur fixe dans les tests).
local AlterationsConfig = require(script.Parent.AlterationsConfig)
local AnimauxConfig = require(script.Parent.AnimauxConfig)
local BourseConfig = require(script.Parent.BourseConfig)
local InvocationConfig = require(script.Parent.InvocationConfig)

local Tirage = {}

export type Resultat = { espece: string, alteration: string? }

-- Choisit un élément de `liste` selon `poidsDe(element)` ; l'ordre de la liste fixe le résultat pour un tirage donné.
local function choisirPondere<T>(liste: { T }, poidsDe: (T) -> number, rng: Random): T
	local total = 0
	for _, element in liste do
		total += poidsDe(element)
	end
	local seuil = rng:NextNumber() * total
	for _, element in liste do
		seuil -= poidsDe(element)
		if seuil < 0 then
			return element
		end
	end
	return liste[#liste] -- arrondi flottant : seuil exactement égal au total
end

-- Tire une rareté avec la table de probabilités de la plateforme `niveauPlateforme`.
function Tirage.rarete(niveauPlateforme: number, rng: Random): string
	local probas = InvocationConfig.Plateformes[niveauPlateforme].probas
	return choisirPondere(AnimauxConfig.Raretes, function(rarete)
		return probas[rarete]
	end, rng)
end

-- Tire un animal (id) parmi ceux de la rareté `rarete`, selon leurs poids.
function Tirage.animal(rarete: string, rng: Random): string
	local candidats = {}
	for _, animal in AnimauxConfig.Liste do
		if animal.rarete == rarete then
			table.insert(candidats, animal)
		end
	end
	return choisirPondere(candidats, function(animal)
		return animal.poids
	end, rng).id
end

-- Tire l'altération éventuelle d'un animal invoqué (nil le plus souvent).
-- `chanceCosmic` : chance supplémentaire de sortir Cosmic (charge d'étoile filante), tirée en premier.
function Tirage.alteration(rng: Random, chanceCosmic: number?): string?
	if chanceCosmic and rng:NextNumber() < chanceCosmic then
		return "Cosmic"
	end
	if rng:NextNumber() >= AlterationsConfig.TauxInvocation then
		return nil
	end
	return choisirPondere(AlterationsConfig.Liste, function(alteration)
		return alteration.poids
	end, rng).id
end

-- Une invocation complète sur la plateforme `niveauPlateforme` (`chanceCosmic` : voir Tirage.alteration).
function Tirage.invocation(niveauPlateforme: number, rng: Random, chanceCosmic: number?): Resultat
	local rarete = Tirage.rarete(niveauPlateforme, rng)
	return { espece = Tirage.animal(rarete, rng), alteration = Tirage.alteration(rng, chanceCosmic) }
end

-- Tire un nouveau cours de la Bourse : une tranche selon son poids, puis une valeur uniforme dedans.
function Tirage.coursBourse(rng: Random): number
	local tranche = choisirPondere(BourseConfig.Tranches, function(t)
		return t.poids
	end, rng)
	return tranche.min + rng:NextNumber() * (tranche.max - tranche.min)
end

return Tirage
