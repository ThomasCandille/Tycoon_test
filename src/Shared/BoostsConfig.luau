--!strict
-- Boosts et gains hors ligne (GDD, annexe « Équilibrage » > Boosts, Sauvegarde et gains hors ligne).

return {
	Boutique = {
		multiplicateur = 2,
		duree = 10 * 60, -- secondes
		recharge = 20 * 60, -- secondes d'attente après la fin, avant de pouvoir en racheter un
		prixMinutesProduction = 4, -- prix = 4 min de production de base actuelle (décorations comprises, sans boosts)
	},
	PlafondHorsLigne = 2 * 3600, -- secondes d'absence prises en compte (8 h avec le GamePass, lot monétisation)
}
