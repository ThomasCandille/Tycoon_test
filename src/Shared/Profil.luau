--!strict
-- Données sauvegardées d'un joueur et opérations pures dessus (testables hors Studio).
local AquariumConfig = require(script.Parent.AquariumConfig)
local InvocationConfig = require(script.Parent.InvocationConfig)
local Tirage = require(script.Parent.Tirage)

local Profil = {}

Profil.VERSION = 1

export type AnimalPossede = {
	espece: string,
	alteration: string?,
	niveau: number,
	place: number?, -- numéro de place dans l'aquarium ; nil s'il est dans l'inventaire
}

export type Donnees = {
	version: number,
	argent: number,
	collecteur: number, -- ressource produite, pas encore collectée
	sac: number, -- ressource collectée, à vendre au point de vente
	plateforme: number, -- niveau de la plateforme d'invocation
	places: number, -- nombre de places débloquées dans l'aquarium
	animaux: { [string]: AnimalPossede }, -- clés texte : ProfileStore refuse les tableaux à trous
	prochainId: number,
	cadeauRecu: boolean,
}

-- Données d'un nouveau joueur (aussi le gabarit de ProfileStore pour compléter les champs manquants).
function Profil.nouveau(): Donnees
	return {
		version = Profil.VERSION,
		argent = 0,
		collecteur = 0,
		sac = 0,
		plateforme = 1,
		places = AquariumConfig.PlacesDepart,
		animaux = {},
		prochainId = 1,
		cadeauRecu = false,
	}
end

-- Ajoute un animal niveau 1 à l'inventaire et renvoie son id.
function Profil.ajouterAnimal(donnees: Donnees, espece: string, alteration: string?): string
	local id = tostring(donnees.prochainId)
	donnees.prochainId += 1
	donnees.animaux[id] = { espece = espece, alteration = alteration, niveau = 1 }
	return id
end

-- Donne le cadeau de bienvenue (un animal de la rareté prévue) une seule fois ; renvoie son id, ou nil s'il est déjà reçu.
function Profil.offrirCadeau(donnees: Donnees, rng: Random): string?
	if donnees.cadeauRecu then
		return nil
	end
	donnees.cadeauRecu = true
	return Profil.ajouterAnimal(donnees, Tirage.animal(InvocationConfig.RareteCadeauBienvenue, rng))
end

return Profil
