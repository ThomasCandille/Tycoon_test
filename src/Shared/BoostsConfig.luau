--!strict
-- Boosts et gains hors ligne (GDD, annexe « Équilibrage » > Boosts, Sauvegarde et gains hors ligne).

return {
	Boutique = {
		multiplicateur = 2,
		duree = 10 * 60, -- secondes
		recharge = 20 * 60, -- secondes d'attente après la fin, avant de pouvoir en racheter un
		prixMinutesProduction = 4, -- prix = 4 min de production de base actuelle (décorations comprises, sans boosts)
	},
	-- Boosts achetés en Robux (catégorie « boost Robux » : ×2 et ×3 s'additionnent entre eux) ; racheter prolonge.
	Robux = {
		x2 = { multiplicateur = 2, duree = 30 * 60 },
		x3 = { multiplicateur = 3, duree = 30 * 60 },
	},
	PlafondHorsLigne = 2 * 3600, -- secondes d'absence prises en compte
	PlafondHorsLigneGamePass = 8 * 3600, -- avec le GamePass « Gains hors ligne 8 h »
	MultiplicateurGamePass = 2, -- GamePass « Production ×2 »
}
