--!strict
-- Multiplicateurs de production du joueur. Liste fermée de catégories (GDD) : niveau et altération (par animal,
-- dans Economie), décorations, boost boutique, boost Robux, GamePass ×2. Les bonus d'une même catégorie
-- s'additionnent, les catégories se multiplient entre elles.
local BoostsConfig = require(script.Parent.BoostsConfig)

local Bonus = {}

-- Donnees du profil (type minimal, pour éviter un require circulaire avec Profil).
type Donnees = { boostFin: number }

-- Multiplicateur permanent : décorations × GamePass ×2.
-- shortcut: vaut 1 tant que les décorations (lot 7) et le GamePass (lot 10) n'existent pas
function Bonus.permanent(_donnees: Donnees): number
	return 1
end

-- Multiplicateur du boost de la boutique à l'instant `maintenant` (secondes UTC).
function Bonus.boostBoutique(donnees: Donnees, maintenant: number): number
	return if maintenant < donnees.boostFin then BoostsConfig.Boutique.multiplicateur else 1
end

-- Multiplicateur total appliqué à la production en jeu.
function Bonus.total(donnees: Donnees, maintenant: number): number
	return Bonus.permanent(donnees) * Bonus.boostBoutique(donnees, maintenant)
end

return Bonus
