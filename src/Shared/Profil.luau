--!strict
-- Données sauvegardées d'un joueur et opérations pures dessus (testables hors Studio).
local AquariumConfig = require(script.Parent.AquariumConfig)
local Economie = require(script.Parent.Economie)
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

-- Nombre d'animaux possédés (inventaire et aquarium).
local function nombreAnimaux(donnees: Donnees): number
	local n = 0
	for _ in donnees.animaux do
		n += 1
	end
	return n
end

-- Invocation payante sur la plateforme du joueur : débite le prix et ajoute l'animal tiré.
-- Renvoie (id, résultat) ou (nil, raison) avec raison = "argent" ou "inventaire".
function Profil.invoquer(donnees: Donnees, rng: Random): (string?, Tirage.Resultat | string)
	local prix = InvocationConfig.Plateformes[donnees.plateforme].prixTirage
	if donnees.argent < prix then
		return nil, "argent"
	end
	if nombreAnimaux(donnees) >= AquariumConfig.TailleInventaire then
		return nil, "inventaire"
	end
	donnees.argent -= prix
	local resultat = Tirage.invocation(donnees.plateforme, rng)
	return Profil.ajouterAnimal(donnees, resultat.espece, resultat.alteration), resultat
end

-- Place l'animal `id` sur la première place libre ; renvoie le numéro de place, ou nil si impossible.
function Profil.placer(donnees: Donnees, id: string): number?
	local animal = donnees.animaux[id]
	if animal == nil or animal.place ~= nil then
		return nil
	end
	local occupees = {}
	for _, autre in donnees.animaux do
		if autre.place then
			occupees[autre.place] = true
		end
	end
	for place = 1, donnees.places do
		if not occupees[place] then
			animal.place = place
			return place
		end
	end
	return nil
end

-- Remet l'animal `id` dans l'inventaire ; renvoie false s'il n'était pas placé.
function Profil.retirer(donnees: Donnees, id: string): boolean
	local animal = donnees.animaux[id]
	if animal == nil or animal.place == nil then
		return false
	end
	animal.place = nil
	return true
end

-- Production totale (ressources/s) des animaux placés dans l'aquarium.
function Profil.productionTotale(donnees: Donnees): number
	local total = 0
	for _, animal in donnees.animaux do
		if animal.place then
			total += Economie.production(animal.espece, animal.niveau, animal.alteration)
		end
	end
	return total
end

-- Vide le collecteur dans le sac ; renvoie la quantité collectée.
function Profil.collecter(donnees: Donnees): number
	local quantite = donnees.collecteur
	donnees.sac += quantite
	donnees.collecteur = 0
	return quantite
end

-- Vend tout le sac au cours `cours` de la Bourse ; renvoie les pièces gagnées.
function Profil.vendre(donnees: Donnees, cours: number): number
	local gain = Economie.vente(donnees.sac, cours)
	donnees.argent += gain
	donnees.sac = 0
	return gain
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
