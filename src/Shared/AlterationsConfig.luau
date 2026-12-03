--!strict
-- Altérations (GDD, annexe « Équilibrage » > Altérations).

local AlterationsConfig = {}

AlterationsConfig.TauxInvocation = 0.04 -- part des animaux invoqués qui sortent altérés

export type Alteration = {
	id: string,
	multiplicateur: number,
	poids: number, -- part (en %) parmi les animaux altérés à l'invocation
}

AlterationsConfig.Liste = {
	{ id = "Nature", multiplicateur = 1.5, poids = 50 },
	{ id = "Bronze", multiplicateur = 2, poids = 25 },
	{ id = "Silver", multiplicateur = 3, poids = 15 },
	{ id = "Gold", multiplicateur = 4, poids = 8 },
	{ id = "Cosmic", multiplicateur = 5, poids = 2 },
} :: { Alteration }

AlterationsConfig.ParId = {} :: { [string]: Alteration }
for _, alteration in AlterationsConfig.Liste do
	AlterationsConfig.ParId[alteration.id] = alteration
end

return AlterationsConfig
