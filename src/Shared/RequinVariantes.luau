--!strict
-- Variantes de requin + application des « sélecteurs » (attributs du modèle).
--
-- Sélecteurs (attributs sur le Model tagué "Requin") :
--   Apparence  (string) : nom de variante -> texture de palette
--   Flottement (bool)   : ajoute le tag "CrevetteIdle" (flottement haut/bas, script client)
--   Amplitude / Periode (number) : réglages du flottement, lus par CrevetteIdle
-- Noms valides : voir RequinVariantes.Noms
--
-- Même principe que CrevetteVariantes : un seul mesh, une palette PNG 16x1 par variante
-- (mêmes UV -> une nouvelle couleur = juste une nouvelle image).
-- Utilisé par Server/Requins.server.luau (en jeu) et peut être appelé en édition.

local CollectionService = game:GetService("CollectionService")

local RequinVariantes = {}

export type Variante = {
	Palette: string,
}

RequinVariantes.Noms = { "Normale" }

RequinVariantes.Liste = {
	-- texture embarquée dans le GLB importé (asset modèle 133285901080373)
	Normale = { Palette = "rbxassetid://133471879846588" },
} :: { [string]: Variante }

-- Valeurs par défaut des sélecteurs
RequinVariantes.Defauts = {
	Apparence = "Normale",
	Flottement = true,
	Amplitude = 0.6,
	Periode = 2.4,
} :: { [string]: any }

local TAG_FLOTTEMENT = "CrevetteIdle"

local function lire(modele: Model, nom: string): any
	local v = modele:GetAttribute(nom)
	if v == nil then
		return RequinVariantes.Defauts[nom]
	end
	return v
end

-- Applique les sélecteurs du modèle : texture et tag de flottement.
function RequinVariantes.appliquer(modele: Model)
	local racine = modele.PrimaryPart
	if not racine or not racine:IsA("MeshPart") then
		warn(`[Requin] {modele:GetFullName()} : PrimaryPart MeshPart manquant`)
		return
	end

	-- initialise les attributs absents pour qu'ils apparaissent dans les Propriétés
	for nom, defaut in RequinVariantes.Defauts do
		if modele:GetAttribute(nom) == nil then
			modele:SetAttribute(nom, defaut)
		end
	end

	local apparence: string = lire(modele, "Apparence")
	local v = RequinVariantes.Liste[apparence]
	if not v then
		warn(`[Requin] {modele:GetFullName()} : Apparence = "{apparence}" inconnue. Valeurs : {table.concat(RequinVariantes.Noms, ", ")}`)
		v = RequinVariantes.Liste.Normale
	end
	racine.TextureID = v.Palette

	local flotte = lire(modele, "Flottement") == true
	if flotte and not CollectionService:HasTag(modele, TAG_FLOTTEMENT) then
		CollectionService:AddTag(modele, TAG_FLOTTEMENT)
	elseif not flotte and CollectionService:HasTag(modele, TAG_FLOTTEMENT) then
		CollectionService:RemoveTag(modele, TAG_FLOTTEMENT)
	end
end

return RequinVariantes
