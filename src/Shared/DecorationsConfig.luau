--!strict
-- Décorations (GDD, annexe « Équilibrage » > Décorations, Aquarium).
-- Prix d'une décoration = prix de base de son palier × (1 + HaussePrix)^(décorations possédées).
-- Noms provisoires, en attendant les vrais.

local DecorationsConfig = {}

DecorationsConfig.CasesParPlace = 3 -- cases de la grille par place de l'aquarium
DecorationsConfig.HaussePrix = 0.15 -- +15 % de prix par décoration possédée (inventaire compris)

export type Palier = {
	plateforme: number, -- niveau de plateforme qui débloque le palier
	bonus: number, -- bonus de production (0.02 = +2 %), additif entre décorations
	prixBase: number,
}

DecorationsConfig.Paliers = {
	{ plateforme = 1, bonus = 0.02, prixBase = 30_000 },
	{ plateforme = 2, bonus = 0.04, prixBase = 600_000 },
	{ plateforme = 3, bonus = 0.07, prixBase = 4_000_000 },
	{ plateforme = 4, bonus = 0.12, prixBase = 20_000_000 },
	{ plateforme = 5, bonus = 0.20, prixBase = 150_000_000 },
} :: { Palier }

-- palier : décoration achetée en pièces ; bonus : décoration Robux (bonus propre, hors règle de hausse de prix).
export type Decoration = { id: string, nom: string, palier: number?, bonus: number? }

DecorationsConfig.Liste = {
	{ id = "Algue", nom = "Algue", palier = 1 },
	{ id = "Coquillage", nom = "Coquillage", palier = 1 },
	{ id = "Rocher", nom = "Rocher", palier = 1 },
	{ id = "Corail", nom = "Corail", palier = 2 },
	{ id = "Ancre", nom = "Ancre", palier = 2 },
	{ id = "Coffre", nom = "Coffre", palier = 3 },
	{ id = "Amphore", nom = "Amphore", palier = 3 },
	{ id = "Epave", nom = "Épave", palier = 4 },
	{ id = "Colonne", nom = "Colonne", palier = 4 },
	{ id = "Cristal", nom = "Cristal", palier = 5 },
	{ id = "Trident", nom = "Trident", palier = 5 },
	{ id = "RobuxPerle", nom = "Perle géante", bonus = 0.05 },
	{ id = "RobuxFontaine", nom = "Fontaine", bonus = 0.10 },
	{ id = "RobuxChateau", nom = "Château", bonus = 0.15 },
} :: { Decoration }

-- Bonus d'une décoration (celui de son palier, ou le sien pour une décoration Robux).
function DecorationsConfig.bonus(decoration: Decoration): number
	if decoration.bonus then
		return decoration.bonus
	end
	return DecorationsConfig.Paliers[decoration.palier :: number].bonus
end

DecorationsConfig.ParId = {} :: { [string]: Decoration }
for _, decoration in DecorationsConfig.Liste do
	DecorationsConfig.ParId[decoration.id] = decoration
end

return DecorationsConfig
