--!strict
-- Récompenses quotidiennes et de temps de jeu (GDD > Récompenses ; valeurs validées le 03/12/2026).
-- Une récompense : production (minutes de production du joueur), boost (minutes de boost ×2 offert), animal (tiré
-- dans une rareté), invocation (tirage gratuit sur la plateforme du joueur), alteration (objet), decoration (du
-- meilleur palier débloqué).

export type Recompense = {
	type: string,
	minutes: number?,
	rarete: string?,
	alteration: string?,
}

local RecompensesConfig = {}

RecompensesConfig.SecondesParJour = 86_400 -- jours calculés en UTC

-- Paliers de temps de jeu (minutes cumulées dans la journée UTC).
RecompensesConfig.TempsDeJeu = {
	{ minutes = 3, recompense = { type = "production", minutes = 1 } },
	{ minutes = 5, recompense = { type = "production", minutes = 2 } },
	{ minutes = 10, recompense = { type = "boost", minutes = 5 } },
	{ minutes = 15, recompense = { type = "invocation" } },
	{ minutes = 20, recompense = { type = "production", minutes = 3 } },
	{ minutes = 30, recompense = { type = "production", minutes = 5 } },
} :: { { minutes: number, recompense: Recompense } }

-- Cycle quotidien de 7 jours, dans lequel seuls les jours 2 et 5 changent d'un cycle à l'autre.
local function cycle(rareteJour2: string, alterationJour5: string): { Recompense }
	return {
		{ type = "production", minutes = 5 },
		{ type = "animal", rarete = rareteJour2 },
		{ type = "production", minutes = 10 },
		{ type = "boost", minutes = 10 },
		{ type = "alteration", alteration = alterationJour5 },
		{ type = "production", minutes = 15 },
		{ type = "decoration" },
	}
end

-- Cycles quotidiens, joués dans l'ordre puis en boucle (on pourra en ajouter).
RecompensesConfig.Quotidien = {
	cycle("Rare", "Nature"),
	cycle("Epique", "Bronze"),
	cycle("Rare", "Silver"),
	cycle("Legendaire", "Gold"),
}

return RecompensesConfig
