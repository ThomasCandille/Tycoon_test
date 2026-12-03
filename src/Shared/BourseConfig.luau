--!strict
-- Bourse aux poissons (GDD, annexe « Équilibrage » > Bourse aux poissons).
-- Chaque cours est tiré indépendamment : une tranche selon son poids (en %), puis une valeur uniforme dedans.

return {
	Intervalle = 20, -- secondes entre deux cours
	Tranches = {
		{ min = 0.5, max = 0.8, poids = 15 },
		{ min = 0.8, max = 1.0, poids = 25 },
		{ min = 1.0, max = 1.2, poids = 30 },
		{ min = 1.2, max = 1.5, poids = 18 },
		{ min = 1.5, max = 1.8, poids = 8 },
		{ min = 1.8, max = 2.0, poids = 4 },
	},
	SeuilPanneau = 1.5, -- le panneau du point de vente s'illumine
	SeuilAnnonce = 1.8, -- annonce à tout le serveur
	TailleHistorique = 10, -- derniers cours affichés (affichage seulement)
}
