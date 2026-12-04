--!strict
-- Raretés et animaux (GDD, annexe « Équilibrage » > Animaux).
-- Dans une rareté : poids de tirage (en %) et production. L'animal le plus rare produit un peu plus,
-- et la moyenne pondérée reste égale à la production de base de la rareté.
-- Noms validés le 03/12/2026 (les ids restent ceux des sauvegardes).

local AnimauxConfig = {}

-- Ordre des raretés, de la plus commune à la plus rare.
AnimauxConfig.Raretes = { "Commun", "Rare", "Epique", "Legendaire", "Mythique" }

-- Production de base par rareté (ressources/s).
AnimauxConfig.ProductionBase = {
	Commun = 200,
	Rare = 600,
	Epique = 1800,
	Legendaire = 5400,
	Mythique = 16200,
}

export type Animal = {
	id: string,
	nom: string,
	rarete: string,
	poids: number, -- chance (en %) d'être tiré parmi les animaux de sa rareté
	production: number, -- ressources/s au niveau 1, sans altération
}

AnimauxConfig.Liste = {
	{ id = "Commun1", nom = "Crevette", rarete = "Commun", poids = 30, production = 185 },
	{ id = "Commun2", nom = "Sardine", rarete = "Commun", poids = 25, production = 195 },
	{ id = "Commun3", nom = "Crabe", rarete = "Commun", poids = 20, production = 205 },
	{ id = "Commun4", nom = "Poisson-clown", rarete = "Commun", poids = 15, production = 215 },
	{ id = "Commun5", nom = "Méduse", rarete = "Commun", poids = 10, production = 225 },
	{ id = "Rare1", nom = "Hippocampe", rarete = "Rare", poids = 35, production = 540 },
	{ id = "Rare2", nom = "Tortue", rarete = "Rare", poids = 30, production = 600 },
	{ id = "Rare3", nom = "Poulpe", rarete = "Rare", poids = 20, production = 645 },
	{ id = "Rare4", nom = "Poisson-globe", rarete = "Rare", poids = 15, production = 680 },
	{ id = "Epique1", nom = "Raie manta", rarete = "Epique", poids = 45, production = 1650 },
	{ id = "Epique2", nom = "Dauphin", rarete = "Epique", poids = 35, production = 1850 },
	{ id = "Epique3", nom = "Espadon", rarete = "Epique", poids = 20, production = 2050 },
	{ id = "Legendaire1", nom = "Requin", rarete = "Legendaire", poids = 60, production = 5000 },
	{ id = "Legendaire2", nom = "Orque", rarete = "Legendaire", poids = 40, production = 6000 },
	{ id = "Mythique1", nom = "Kraken", rarete = "Mythique", poids = 100, production = 16200 },
} :: { Animal }

-- Accès direct par id.
AnimauxConfig.ParId = {} :: { [string]: Animal }
for _, animal in AnimauxConfig.Liste do
	AnimauxConfig.ParId[animal.id] = animal
end

return AnimauxConfig
