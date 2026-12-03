--!strict
-- Événements du serveur sur la plateforme centrale (GDD > Événements ; valeurs validées le 03/12/2026).

return {
	Cycle = 10 * 60, -- secondes entre deux débuts d'événement
	Duree = 90, -- secondes
	Preavis = 30, -- annonce avant le début
	Ordre = { "Banc", "Etoiles" }, -- les événements alternent dans cet ordre
	DistancePrise = 8, -- studs entre le joueur et l'objet pour l'attraper
	ToleranceServeur = 4, -- studs en plus côté serveur (latence)

	Banc = {
		nombre = 16, -- poissons par passage, attrapables une fois par joueur
		secondesProduction = 15, -- gain par poisson : secondes de production (décorations comprises, sans boosts)
		rayon = 18, -- studs autour du centre de la plateforme
		hauteur = 3, -- studs au-dessus de la plateforme
		vitesse = 0.25, -- rad/s
	},

	Etoiles = {
		nombre = 10, -- étoiles par événement, ramassables une fois par joueur
		chanceCosmic = 0.01, -- chance de Cosmic d'une invocation qui consomme une charge
		chargesMax = 20,
		rayon = 20, -- zone où tombent les étoiles
		hauteur = 2,
	},
}
