--!strict
-- Multiplicateurs de production du joueur. Liste fermée de catégories (GDD) : niveau et altération (par animal,
-- dans Economie), décorations, boost boutique, boost Robux, GamePass ×2. Les bonus d'une même catégorie
-- s'additionnent, les catégories se multiplient entre elles.
local BoostsConfig = require(script.Parent.BoostsConfig)
local DecorationsConfig = require(script.Parent.DecorationsConfig)

local Bonus = {}

-- Donnees du profil (type minimal, pour éviter un require circulaire avec Profil).
type Donnees = {
	boostFin: number,
	boostOffertFin: number,
	decorations: { [string]: { type: string, case: number? } },
}

-- Bonus additif des décorations placées sur la grille (0.06 = +6 %) ; celles de l'inventaire ne comptent pas.
function Bonus.decorations(donnees: Donnees): number
	local total = 0
	for _, decoration in donnees.decorations do
		local config = DecorationsConfig.ParId[decoration.type]
		if decoration.case and config then
			total += DecorationsConfig.Paliers[config.palier].bonus
		end
	end
	return total
end

-- Multiplicateur permanent : décorations × GamePass ×2.
-- shortcut: sans le GamePass ×2 tant que la monétisation (lot 10) n'existe pas
function Bonus.permanent(donnees: Donnees): number
	return 1 + Bonus.decorations(donnees)
end

-- Multiplicateur du boost de la boutique à l'instant `maintenant` (secondes UTC).
function Bonus.boostBoutique(donnees: Donnees, maintenant: number): number
	-- Boost acheté ou offert : même catégorie, donc jamais cumulés.
	local fin = math.max(donnees.boostFin, donnees.boostOffertFin)
	return if maintenant < fin then BoostsConfig.Boutique.multiplicateur else 1
end

-- Multiplicateur total appliqué à la production en jeu.
function Bonus.total(donnees: Donnees, maintenant: number): number
	return Bonus.permanent(donnees) * Bonus.boostBoutique(donnees, maintenant)
end

return Bonus
