--!strict
-- Calendrier et positions des événements, déterminés par l'heure du serveur seulement : le serveur et les clients
-- calculent les mêmes positions sans rien échanger. Positions relatives au centre du dessus de la plateforme.
local EvenementsConfig = require(script.Parent.EvenementsConfig)

local Evenements = {}

export type Etat = {
	type: string, -- "Banc" ou "Etoiles"
	phase: string, -- "actif", "preavis" (annonce avant le début) ou "aucun"
	debut: number, -- heure UTC (s) du début de cet événement
	fin: number,
}

-- Type de l'événement du cycle numéro `cycle`.
local function typeDuCycle(cycle: number): string
	return EvenementsConfig.Ordre[cycle % #EvenementsConfig.Ordre + 1]
end

-- État des événements à l'heure `t` (secondes UTC, horloge du serveur).
function Evenements.etat(t: number): Etat
	local cycle = t // EvenementsConfig.Cycle
	local debut = cycle * EvenementsConfig.Cycle
	if t - debut < EvenementsConfig.Duree then
		return { type = typeDuCycle(cycle), phase = "actif", debut = debut, fin = debut + EvenementsConfig.Duree }
	end
	local suivant = debut + EvenementsConfig.Cycle
	return {
		type = typeDuCycle(cycle + 1),
		phase = if suivant - t <= EvenementsConfig.Preavis then "preavis" else "aucun",
		debut = suivant,
		fin = suivant + EvenementsConfig.Duree,
	}
end

-- Position (x, y, z) du poisson `i` du banc à l'heure `t` : il tourne autour du centre en ondulant.
function Evenements.positionPoisson(i: number, t: number, debut: number): (number, number, number)
	local config = EvenementsConfig.Banc
	local angle = (i - 1) / config.nombre * 2 * math.pi + config.vitesse * (t - debut)
	local y = config.hauteur + math.sin(angle * 3) * 0.8
	return math.cos(angle) * config.rayon, y, math.sin(angle) * config.rayon
end

-- Position (x, y, z) de l'étoile `i` de l'événement commencé à `debut` (spirale de tournesol, tournée à chaque
-- événement pour changer de place).
function Evenements.positionEtoile(i: number, debut: number): (number, number, number)
	local config = EvenementsConfig.Etoiles
	local angle = i * 2.39996 + debut / EvenementsConfig.Cycle
	local rayon = config.rayon * math.sqrt((i - 0.5) / config.nombre)
	return math.cos(angle) * rayon, config.hauteur, math.sin(angle) * rayon
end

return Evenements
