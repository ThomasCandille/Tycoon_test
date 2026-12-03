--!strict
-- Raretés et animaux (GDD, annexe « Équilibrage » > Animaux).
-- Dans une rareté : poids de tirage (en %) et production. L'animal le plus rare produit un peu plus,
-- et la moyenne pondérée reste égale à la production de base de la rareté.
-- Noms provisoires, en attendant les vrais animaux.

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
	{ id = "Commun1", nom = "Commun 1", rarete = "Commun", poids = 30, production = 185 },
	{ id = "Commun2", nom = "Commun 2", rarete = "Commun", poids = 25, production = 195 },
	{ id = "Commun3", nom = "Commun 3", rarete = "Commun", poids = 20, production = 205 },
	{ id = "Commun4", nom = "Commun 4", rarete = "Commun", poids = 15, production = 215 },
	{ id = "Commun5", nom = "Commun 5", rarete = "Commun", poids = 10, production = 225 },
	{ id = "Rare1", nom = "Rare 1", rarete = "Rare", poids = 35, production = 540 },
	{ id = "Rare2", nom = "Rare 2", rarete = "Rare", poids = 30, production = 600 },
	{ id = "Rare3", nom = "Rare 3", rarete = "Rare", poids = 20, production = 645 },
	{ id = "Rare4", nom = "Rare 4", rarete = "Rare", poids = 15, production = 680 },
	{ id = "Epique1", nom = "Épique 1", rarete = "Epique", poids = 45, production = 1650 },
	{ id = "Epique2", nom = "Épique 2", rarete = "Epique", poids = 35, production = 1850 },
	{ id = "Epique3", nom = "Épique 3", rarete = "Epique", poids = 20, production = 2050 },
	{ id = "Legendaire1", nom = "Légendaire 1", rarete = "Legendaire", poids = 60, production = 5000 },
	{ id = "Legendaire2", nom = "Légendaire 2", rarete = "Legendaire", poids = 40, production = 6000 },
	{ id = "Mythique1", nom = "Mythique 1", rarete = "Mythique", poids = 100, production = 16200 },
} :: { Animal }

-- Accès direct par id.
AnimauxConfig.ParId = {} :: { [string]: Animal }
for _, animal in AnimauxConfig.Liste do
	AnimauxConfig.ParId[animal.id] = animal
end

return AnimauxConfig
