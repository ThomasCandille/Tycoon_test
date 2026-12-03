--!strict
-- Altérations (GDD, annexe « Équilibrage » > Altérations).
-- Objet d'altération en boutique (validé le 03/12/2026) : prix = production de base de la rareté de l'animal
-- × (multiplicateur − 1) × rentabilite (secondes pour qu'un animal niveau 1 rembourse l'objet).

local AlterationsConfig = {}

AlterationsConfig.TauxInvocation = 0.04 -- part des animaux invoqués qui sortent altérés

export type Alteration = {
	id: string,
	multiplicateur: number,
	poids: number, -- part (en %) parmi les animaux altérés à l'invocation
	rentabilite: number?, -- secondes ; nil = pas vendue en boutique (seulement gacha, événements, récompenses)
}

AlterationsConfig.Liste = {
	{ id = "Nature", multiplicateur = 1.5, poids = 50, rentabilite = 10 * 60 },
	{ id = "Bronze", multiplicateur = 2, poids = 25, rentabilite = 15 * 60 },
	{ id = "Silver", multiplicateur = 3, poids = 15, rentabilite = 25 * 60 },
	{ id = "Gold", multiplicateur = 4, poids = 8 },
	{ id = "Cosmic", multiplicateur = 5, poids = 2 },
} :: { Alteration }

AlterationsConfig.ParId = {} :: { [string]: Alteration }
for _, alteration in AlterationsConfig.Liste do
	AlterationsConfig.ParId[alteration.id] = alteration
end

return AlterationsConfig
