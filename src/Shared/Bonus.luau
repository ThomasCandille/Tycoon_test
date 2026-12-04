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
	boostRobuxFin: { [string]: number },
	gamepass: { [string]: boolean },
	decorations: { [string]: { type: string, case: number? } },
}

-- Bonus additif des décorations placées sur la grille (0.06 = +6 %) ; celles de l'inventaire ne comptent pas.
function Bonus.decorations(donnees: Donnees): number
	local total = 0
	for _, decoration in donnees.decorations do
		local config = DecorationsConfig.ParId[decoration.type]
		if decoration.case and config then
			total += DecorationsConfig.bonus(config)
		end
	end
	return total
end

-- Multiplicateur permanent : décorations × GamePass ×2.
function Bonus.permanent(donnees: Donnees): number
	local gamepass = if donnees.gamepass.Production2 then BoostsConfig.MultiplicateurGamePass else 1
	return (1 + Bonus.decorations(donnees)) * gamepass
end

-- Multiplicateur des boosts Robux actifs à `maintenant` : même catégorie, donc additifs (×2 et ×3 = ×4).
function Bonus.boostRobux(donnees: Donnees, maintenant: number): number
	local total = 1
	for cle, config in BoostsConfig.Robux do
		if maintenant < (donnees.boostRobuxFin[cle] or 0) then
			total += config.multiplicateur - 1
		end
	end
	return total
end

-- Multiplicateur du boost de la boutique à l'instant `maintenant` (secondes UTC).
function Bonus.boostBoutique(donnees: Donnees, maintenant: number): number
	-- Boost acheté ou offert : même catégorie, donc jamais cumulés.
	local fin = math.max(donnees.boostFin, donnees.boostOffertFin)
	return if maintenant < fin then BoostsConfig.Boutique.multiplicateur else 1
end

-- Multiplicateur total appliqué à la production en jeu.
function Bonus.total(donnees: Donnees, maintenant: number): number
	return Bonus.permanent(donnees) * Bonus.boostBoutique(donnees, maintenant) * Bonus.boostRobux(donnees, maintenant)
end

return Bonus
