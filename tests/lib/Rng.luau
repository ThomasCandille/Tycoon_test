--!strict
-- Générateurs pour les tests (Lune n'a pas le Random de Roblox). Ils imitent Random:NextNumber().

local Rng = {}

-- Générateur pseudo-aléatoire reproductible (Park-Miller), à partir de `graine`.
function Rng.graine(graine: number): any
	local etat = graine
	return {
		NextNumber = function(_self): number
			etat = (16807 * etat) % 2147483647
			return etat / 2147483647
		end,
	}
end

-- Générateur qui renvoie les `valeurs` dans l'ordre, puis recommence.
function Rng.suite(valeurs: { number }): any
	local i = 0
	return {
		NextNumber = function(_self): number
			i = i % #valeurs + 1
			return valeurs[i]
		end,
	}
end

return Rng
