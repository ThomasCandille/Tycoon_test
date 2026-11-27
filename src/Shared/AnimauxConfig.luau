--!strict
-- Description des types d'animaux configurables : tag, module de variantes et attributs éditables.
--
-- Lu par :
--   - Server/Animaux.server.luau : applique les attributs en jeu (pour chaque tag listé ici)
--   - le plugin Studio « Animaux » (plugins/AnimauxEditeur.lua) : listes déroulantes + aperçu en Édition
--
-- Ajouter un animal :
--   1. créer un module de variantes dans Shared (avec .Noms, .Defauts et .appliquer(modele)),
--      sur le modèle de RequinVariantes ;
--   2. ajouter une entrée dans AnimauxConfig.Types ci-dessous.
-- Ajouter une variante (nouvelle palette) : il suffit de l'ajouter au module de variantes,
-- elle apparaît automatiquement dans les listes du plugin.
--
-- Requires relatifs (script.Parent) : le plugin charge une copie fraîche du dossier Shared.

local CrevetteVariantes = require(script.Parent.CrevetteVariantes)
local RequinVariantes = require(script.Parent.RequinVariantes)

export type Champ = {
	Nom: string, -- nom de l'attribut
	Type: "choix" | "bool" | "nombre",
	Choix: { string }?, -- valeurs possibles (Type = "choix")
	Min: number?, -- bornes (Type = "nombre")
	Max: number?,
	Defaut: any?, -- valeur si l'attribut est absent et pas dans Defauts du module
	Aide: string?, -- infobulle dans le plugin
}

export type TypeAnimal = {
	Nom: string, -- nom affiché (bouton « Transformer en … »)
	Tag: string, -- tag CollectionService qui identifie ce type
	Defauts: { [string]: any }, -- valeurs par défaut (module de variantes)
	appliquer: (Model) -> (), -- applique les attributs (texture, effets…)
	Champs: { Champ },
}

local AnimauxConfig = {}

-- concatène des valeurs spéciales (« Auto », « Aucun ») devant la liste des variantes
local function avec(speciales: { string }, noms: { string }): { string }
	local t = table.clone(speciales)
	for _, n in noms do
		table.insert(t, n)
	end
	return t
end

AnimauxConfig.Types = {
	{
		Nom = "Crevette",
		Tag = "Crevette",
		Defauts = CrevetteVariantes.Defauts,
		appliquer = CrevetteVariantes.appliquer,
		Champs = {
			{ Nom = "Apparence", Type = "choix", Choix = CrevetteVariantes.Noms, Aide = "Palette de couleurs" },
			{ Nom = "Effets", Type = "choix", Choix = avec({ "Auto" }, CrevetteVariantes.Noms), Aide = "Particules et lueur (Auto = comme l'apparence)" },
			{ Nom = "Son", Type = "choix", Choix = avec({ "Auto", "Aucun" }, CrevetteVariantes.Noms), Aide = "Son de scintillement" },
			{ Nom = "Volume", Type = "nombre", Min = 0, Max = 1 },
			{ Nom = "EtincellesActives", Type = "bool" },
			{ Nom = "EclatActif", Type = "bool" },
			{ Nom = "LueurActive", Type = "bool" },
			{ Nom = "AmbianceActive", Type = "bool" },
			{ Nom = "Flottement", Type = "bool" },
			{ Nom = "Amplitude", Type = "nombre", Min = 0, Max = 5, Defaut = 0.5, Aide = "Hauteur du flottement (studs)" },
			{ Nom = "Periode", Type = "nombre", Min = 0.2, Max = 10, Defaut = 1.4, Aide = "Durée d'un aller-retour (s)" },
		},
	},
	{
		Nom = "Requin",
		Tag = "Requin",
		Defauts = RequinVariantes.Defauts,
		appliquer = RequinVariantes.appliquer,
		Champs = {
			{ Nom = "Apparence", Type = "choix", Choix = RequinVariantes.Noms, Aide = "Palette de couleurs" },
			{ Nom = "Flottement", Type = "bool" },
			{ Nom = "Amplitude", Type = "nombre", Min = 0, Max = 5, Aide = "Hauteur du flottement (studs)" },
			{ Nom = "Periode", Type = "nombre", Min = 0.2, Max = 10, Aide = "Durée d'un aller-retour (s)" },
		},
	},
} :: { TypeAnimal }

-- Valeur par défaut d'un champ pour un type donné
function AnimauxConfig.defaut(t: TypeAnimal, champ: Champ): any
	local v = t.Defauts[champ.Nom]
	if v == nil then
		v = champ.Defaut
	end
	return v
end

-- Type d'animal d'un modèle (d'après ses tags), ou nil
function AnimauxConfig.typeDe(instance: Instance): TypeAnimal?
	for _, t in AnimauxConfig.Types do
		if instance:HasTag(t.Tag) then
			return t
		end
	end
	return nil
end

return AnimauxConfig
