--!strict
-- GamePass et produits Robux (GDD > Monétisation ; prix validés le 03/12/2026).
-- id = identifiant Roblox (0 tant que l'objet n'est pas créé sur Roblox : il n'est alors pas proposé).
-- Gold et Cosmic ne sont pas vendus en Robux (décision du 03/12/2026) ; une décoration Robux de chaque niveau par joueur.

export type GamePass = { id: number, prix: number, nom: string }
export type Produit = {
	id: number,
	prix: number,
	nom: string,
	type: string, -- place, inventaire, boost, alteration, decoration
	places: { number }?, -- place : numéros de place (11 à 20) vendus à ce prix
	alteration: string?,
	decoration: string?, -- id dans DecorationsConfig
	boost: string?, -- clé dans BoostsConfig.Robux
}

local MonetisationConfig = {}

MonetisationConfig.GamePass = {
	Production2 = { id = 0, prix = 399, nom = "Production ×2" },
	VenteDistance = { id = 0, prix = 249, nom = "Collecte et vente à distance" },
	HorsLigne8h = { id = 0, prix = 199, nom = "Gains hors ligne 8 h" },
} :: { [string]: GamePass }

MonetisationConfig.Produits = {
	Place11a12 = { id = 0, prix = 49, nom = "+1 place", type = "place", places = { 11, 12 } },
	Place13a15 = { id = 0, prix = 99, nom = "+1 place", type = "place", places = { 13, 14, 15 } },
	Place16a18 = { id = 0, prix = 149, nom = "+1 place", type = "place", places = { 16, 17, 18 } },
	Place19a20 = { id = 0, prix = 199, nom = "+1 place", type = "place", places = { 19, 20 } },
	Inventaire50 = { id = 0, prix = 49, nom = "Inventaire +50", type = "inventaire" },
	BoostX2 = { id = 0, prix = 29, nom = "Boost ×2 (30 min)", type = "boost", boost = "x2" },
	BoostX3 = { id = 0, prix = 59, nom = "Boost ×3 (30 min)", type = "boost", boost = "x3" },
	ObjetNature = { id = 0, prix = 19, nom = "Objet Nature", type = "alteration", alteration = "Nature" },
	ObjetBronze = { id = 0, prix = 39, nom = "Objet Bronze", type = "alteration", alteration = "Bronze" },
	ObjetSilver = { id = 0, prix = 79, nom = "Objet Silver", type = "alteration", alteration = "Silver" },
	Deco5 = { id = 0, prix = 99, nom = "Décoration +5 %", type = "decoration", decoration = "RobuxPerle" },
	Deco10 = { id = 0, prix = 199, nom = "Décoration +10 %", type = "decoration", decoration = "RobuxFontaine" },
	Deco15 = { id = 0, prix = 349, nom = "Décoration +15 %", type = "decoration", decoration = "RobuxChateau" },
} :: { [string]: Produit }

MonetisationConfig.PlacesMax = 20 -- avec les places Robux
MonetisationConfig.InventaireParAchat = 50
MonetisationConfig.RecusGardes = 200 -- derniers reçus mémorisés (anti double attribution)

return MonetisationConfig
