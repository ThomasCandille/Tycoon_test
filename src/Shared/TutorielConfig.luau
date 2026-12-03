--!strict
-- Étapes du tutoriel (GDD > Les 3 premières minutes). Chaque étape attend une action du joueur, faite côté serveur.
-- cible : partie de la parcelle à mettre en évidence (« partie »), ou bouton d'UI (« gui » + « element »).

export type Etape = {
	action: string, -- action qui termine l'étape (voir Profil : cadeau, placer, collecter, vendre, invoquer, place)
	texte: string,
	cible: { partie: string?, gui: string?, element: string? },
}

return {
	{
		action = "cadeau",
		texte = "Bienvenue ! Invoque ton cadeau sur la plateforme violette.",
		cible = { partie = "PlateformeInvocation" },
	},
	{
		action = "placer",
		texte = "Ouvre « Animaux » et place ton nouvel animal dans l'aquarium.",
		cible = { gui = "Inventaire", element = "BoutonInventaire" },
	},
	{
		action = "collecter",
		texte = "Ton animal produit ! Vide le collecteur vert.",
		cible = { partie = "Collecteur" },
	},
	{
		action = "vendre",
		texte = "Vends au comptoir. Le prix suit la Bourse : vends quand le cours est haut !",
		cible = { partie = "PointDeVente" },
	},
	{
		action = "invoquer",
		texte = "Invoque un nouvel animal avec tes pièces.",
		cible = { partie = "PlateformeInvocation" },
	},
	{
		action = "place",
		texte = "Ouvre « Améliorer » et achète une 3e place dans l'aquarium.",
		cible = { gui = "Ameliorations", element = "BoutonAmeliorations" },
	},
} :: { Etape }
