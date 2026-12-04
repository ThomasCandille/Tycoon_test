--!strict
-- Étapes du tutoriel (GDD > Les 3 premières minutes). Chaque étape attend une action du joueur, faite côté serveur.
-- Consignes très courtes : ce sont les flèches qui guident.
-- cible : partie de sa parcelle (« partie »), ou bouton d'UI (« gui » + « element ») ; « interieur » : une fois le
-- panneau ouvert, chemin de l'élément à montrer dedans (« Liste » : le premier bouton de la liste portant « texte »).
-- prix : « invocation » ou « place » ; s'il manque des pièces, le tutoriel guide d'abord vers la vente.

export type Etape = {
	action: string, -- action qui termine l'étape (voir Profil : cadeau, placer, collecter, vendre, invoquer, place)
	texte: string,
	cible: {
		partie: string?,
		gui: string?,
		element: string?,
		interieur: { chemin: { string }, texte: string? }?,
	},
	prix: string?,
}

return {
	{ action = "cadeau", texte = "🎁 Invoque ton cadeau !", cible = { partie = "PlateformeInvocation" } },
	{
		action = "placer",
		texte = "🐟 Place ton animal",
		cible = {
			gui = "Inventaire",
			element = "BoutonInventaire",
			interieur = { chemin = { "Panneau", "Liste" }, texte = "Placer" },
		},
	},
	{ action = "collecter", texte = "📦 Vide le collecteur", cible = { partie = "Collecteur" } },
	{ action = "vendre", texte = "💰 Vends au comptoir", cible = { partie = "PointDeVente" } },
	{
		action = "invoquer",
		texte = "✨ Invoque un animal",
		cible = { partie = "PlateformeInvocation" },
		prix = "invocation",
	},
	{
		action = "place",
		texte = "⬆️ Achète une place",
		cible = {
			gui = "Ameliorations",
			element = "BoutonAmeliorations",
			interieur = { chemin = { "Panneau", "Places", "Bouton" } },
		},
		prix = "place",
	},
} :: { Etape }
