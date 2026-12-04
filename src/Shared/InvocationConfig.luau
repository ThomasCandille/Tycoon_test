--!strict
-- Plateformes d'invocation (GDD, annexe « Équilibrage » > Invocation).
-- probas : chance (en %) de chaque rareté pour un tirage sur cette plateforme.

local InvocationConfig = {}

InvocationConfig.DureeInvocation = 3 -- secondes (animation), soit 20 tirages/min au maximum
InvocationConfig.RareteCadeauBienvenue = "Rare"

export type Plateforme = {
	prixAtteindre: number,
	prixTirage: number,
	probas: { [string]: number },
}

InvocationConfig.Plateformes = {
	{
		prixAtteindre = 0,
		prixTirage = 3_000,
		probas = { Commun = 75, Rare = 20, Epique = 4.5, Legendaire = 0.45, Mythique = 0.05 },
	},
	{
		prixAtteindre = 600_000,
		prixTirage = 30_000,
		probas = { Commun = 62, Rare = 27, Epique = 9, Legendaire = 1.8, Mythique = 0.2 },
	},
	{
		prixAtteindre = 6_000_000,
		prixTirage = 300_000,
		probas = { Commun = 48, Rare = 32, Epique = 15, Legendaire = 4.4, Mythique = 0.6 },
	},
	{
		prixAtteindre = 100_000_000,
		prixTirage = 2_400_000,
		probas = { Commun = 35, Rare = 35, Epique = 21, Legendaire = 7.5, Mythique = 1.5 },
	},
	{
		prixAtteindre = 2_500_000_000,
		prixTirage = 18_000_000,
		probas = { Commun = 25, Rare = 35, Epique = 26, Legendaire = 11, Mythique = 3 },
	},
} :: { Plateforme }

return InvocationConfig
