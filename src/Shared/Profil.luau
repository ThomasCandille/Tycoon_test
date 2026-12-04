--!strict
-- Données sauvegardées d'un joueur et opérations pures dessus (testables hors Studio).
local AlterationsConfig = require(script.Parent.AlterationsConfig)
local AnimauxConfig = require(script.Parent.AnimauxConfig)
local AquariumConfig = require(script.Parent.AquariumConfig)
local BoostsConfig = require(script.Parent.BoostsConfig)
local Bonus = require(script.Parent.Bonus)
local DecorationsConfig = require(script.Parent.DecorationsConfig)
local Economie = require(script.Parent.Economie)
local EvenementsConfig = require(script.Parent.EvenementsConfig)
local InvocationConfig = require(script.Parent.InvocationConfig)
local MonetisationConfig = require(script.Parent.MonetisationConfig)
local Tirage = require(script.Parent.Tirage)
local TutorielConfig = require(script.Parent.TutorielConfig)

local Profil = {}

Profil.VERSION = 2

export type AnimalPossede = {
	espece: string,
	alteration: string?,
	niveau: number,
	place: number?, -- numéro de place dans l'aquarium ; nil s'il est dans l'inventaire
}

export type DecorationPossedee = {
	type: string, -- id dans DecorationsConfig
	case: number?, -- case de la grille ; nil si elle est dans l'inventaire de décorations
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
	derniereProduction: number, -- heure UTC (secondes) du dernier versement de production ; 0 = jamais
	boostFin: number, -- heure UTC de fin du boost de la boutique acheté ; 0 = jamais acheté
	boostOffertFin: number, -- heure UTC de fin d'un boost offert (récompense) ; ne déclenche pas de recharge
	decorations: { [string]: DecorationPossedee },
	prochainIdDecoration: number,
	chargesEtoiles: number, -- étoiles filantes ramassées : chacune améliore la chance de Cosmic d'une invocation
	objetsAlteration: { [string]: number }, -- objets d'altération gagnés, par id d'altération
	animauxEnAttente: { { espece: string, alteration: string? } }, -- gagnés avec l'inventaire plein
	quotidienIndex: number, -- nombre de récompenses quotidiennes déjà réclamées
	quotidienJour: number, -- jour UTC (n° depuis 1970) de la dernière réclamation ; 0 = jamais
	tempsJeuJour: number, -- jour UTC du compteur de temps de jeu
	tempsJeuSecondes: number, -- temps de jeu cumulé ce jour-là
	tempsJeuReclames: { [string]: boolean }, -- paliers réclamés ce jour-là (clé : minutes en texte)
	tutoriel: number, -- étape en cours du tutoriel (TutorielConfig) ; au-delà de la dernière = terminé
	gamepass: { [string]: boolean }, -- GamePass possédés (clés de MonetisationConfig.GamePass), vérifiés à chaque connexion
	boostRobuxFin: { [string]: number }, -- fin (UTC) de chaque boost Robux (clés de BoostsConfig.Robux)
	inventaireBonus: number, -- places d'inventaire achetées en Robux
	recus: { string }, -- derniers reçus Robux attribués (PurchaseId), du plus ancien au plus récent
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
		derniereProduction = 0,
		boostFin = 0,
		boostOffertFin = 0,
		decorations = {},
		prochainIdDecoration = 1,
		chargesEtoiles = 0,
		objetsAlteration = {},
		animauxEnAttente = {},
		quotidienIndex = 0,
		quotidienJour = 0,
		tempsJeuJour = 0,
		tempsJeuSecondes = 0,
		tempsJeuReclames = {},
		tutoriel = 1,
		gamepass = {},
		boostRobuxFin = {},
		inventaireBonus = 0,
		recus = {},
	}
end

-- Met à jour des données sauvegardées par une version précédente (après Reconcile, qui ajoute les champs manquants).
function Profil.migrer(donnees: Donnees)
	if donnees.version < 2 then
		-- v2 : tutoriel. Les joueurs déjà là le passent.
		donnees.tutoriel = #TutorielConfig + 1
	end
	donnees.version = Profil.VERSION
end

-- Termine l'étape en cours du tutoriel si `action` est celle qu'elle attend ; renvoie true si le tutoriel avance.
function Profil.avancerTutoriel(donnees: Donnees, action: string): boolean
	local etape = TutorielConfig[donnees.tutoriel]
	if etape == nil or etape.action ~= action then
		return false
	end
	donnees.tutoriel += 1
	return true
end

-- Ajoute un animal niveau 1 à l'inventaire et renvoie son id.
function Profil.ajouterAnimal(donnees: Donnees, espece: string, alteration: string?): string
	local id = tostring(donnees.prochainId)
	donnees.prochainId += 1
	donnees.animaux[id] = { espece = espece, alteration = alteration, niveau = 1 }
	return id
end

-- Nombre d'animaux possédés (inventaire et aquarium).
function Profil.nombreAnimaux(donnees: Donnees): number
	local n = 0
	for _ in donnees.animaux do
		n += 1
	end
	return n
end

-- Invocation sur la plateforme du joueur : la toute première est gratuite (cadeau de bienvenue), les suivantes
-- débitent le prix. Renvoie (id, résultat) ou (nil, raison) avec raison = "argent" ou "inventaire".
function Profil.invoquer(donnees: Donnees, rng: Random): (string?, Tirage.Resultat | string)
	local cadeau = Profil.offrirCadeau(donnees, rng)
	if cadeau then
		Profil.avancerTutoriel(donnees, "cadeau")
		return cadeau, { espece = donnees.animaux[cadeau].espece }
	end
	local prix = InvocationConfig.Plateformes[donnees.plateforme].prixTirage
	if donnees.argent < prix then
		return nil, "argent"
	end
	if Profil.nombreAnimaux(donnees) >= Profil.tailleInventaire(donnees) then
		return nil, "inventaire"
	end
	donnees.argent -= prix
	local chanceCosmic = nil
	if donnees.chargesEtoiles > 0 then
		donnees.chargesEtoiles -= 1
		chanceCosmic = EvenementsConfig.Etoiles.chanceCosmic
	end
	local resultat = Tirage.invocation(donnees.plateforme, rng, chanceCosmic)
	Profil.avancerTutoriel(donnees, "invoquer")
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
			Profil.avancerTutoriel(donnees, "placer")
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

-- Verse dans le collecteur la production depuis le dernier versement, avec tous les bonus (en jeu).
-- `maintenant` : heure UTC en secondes. Renvoie la quantité versée.
function Profil.produire(donnees: Donnees, maintenant: number): number
	local ecoule = if donnees.derniereProduction > 0 then math.max(0, maintenant - donnees.derniereProduction) else 0
	donnees.derniereProduction = maintenant
	local gain = Profil.productionTotale(donnees) * Bonus.total(donnees, maintenant) * ecoule
	donnees.collecteur += gain
	return gain
end

-- Gains hors ligne à la connexion : production de l'absence, plafonnée à `plafond` secondes, avec les seuls bonus
-- permanents (un boost temporaire ne compte pas). Renvoie (quantité versée, secondes prises en compte).
function Profil.gainsHorsLigne(donnees: Donnees, maintenant: number, plafond: number): (number, number)
	local ecoule = if donnees.derniereProduction > 0
		then math.clamp(maintenant - donnees.derniereProduction, 0, plafond)
		else 0
	donnees.derniereProduction = maintenant
	local gain = Profil.productionTotale(donnees) * Bonus.permanent(donnees) * ecoule
	donnees.collecteur += gain
	return gain, ecoule
end

-- Poisson du banc attrapé : verse quelques secondes de production (décorations comprises, sans boosts) dans le
-- collecteur ; renvoie le gain.
function Profil.attraperPoisson(donnees: Donnees): number
	local gain = Profil.productionTotale(donnees) * Bonus.permanent(donnees) * EvenementsConfig.Banc.secondesProduction
	donnees.collecteur += gain
	return gain
end

-- Étoile filante ramassée : +1 charge, dans la limite du maximum ; renvoie false si le maximum est déjà atteint.
function Profil.ramasserEtoile(donnees: Donnees): boolean
	if donnees.chargesEtoiles >= EvenementsConfig.Etoiles.chargesMax then
		return false
	end
	donnees.chargesEtoiles += 1
	return true
end

-- Vide le collecteur dans le sac ; renvoie la quantité collectée.
function Profil.collecter(donnees: Donnees): number
	local quantite = donnees.collecteur
	donnees.sac += quantite
	donnees.collecteur = 0
	if quantite > 0 then
		Profil.avancerTutoriel(donnees, "collecter")
	end
	return quantite
end

-- Vend tout le sac au cours `cours` de la Bourse ; renvoie les pièces gagnées.
function Profil.vendre(donnees: Donnees, cours: number): number
	local gain = Economie.vente(donnees.sac, cours)
	donnees.argent += gain
	donnees.sac = 0
	if gain > 0 then
		Profil.avancerTutoriel(donnees, "vendre")
	end
	return gain
end

-- Débite `prix` s'il y a assez d'argent ; renvoie false sinon (ou si le prix n'existe pas).
local function payer(donnees: Donnees, prix: number?): boolean
	if prix == nil or donnees.argent < prix then
		return false
	end
	donnees.argent -= prix
	return true
end

-- Prix de la plateforme suivante, ou nil au niveau maximum.
function Profil.prixPlateforme(donnees: Donnees): number?
	local suivante = InvocationConfig.Plateformes[donnees.plateforme + 1]
	return suivante and suivante.prixAtteindre
end

-- Prix de la place suivante (monnaie du jeu), ou nil au maximum.
function Profil.prixPlace(donnees: Donnees): number?
	return AquariumConfig.PrixPlaces[donnees.places + 1]
end

-- Prix du niveau suivant de l'animal `id`, ou nil (niveau maximum ou animal inconnu).
function Profil.prixNiveau(donnees: Donnees, id: string): number?
	local animal = donnees.animaux[id]
	return animal and Economie.prixNiveau(animal.espece, animal.niveau)
end

-- Achète la plateforme d'invocation suivante ; renvoie true si l'achat a eu lieu.
function Profil.acheterPlateforme(donnees: Donnees): boolean
	if not payer(donnees, Profil.prixPlateforme(donnees)) then
		return false
	end
	donnees.plateforme += 1
	return true
end

-- Achète la place suivante de l'aquarium ; renvoie true si l'achat a eu lieu.
function Profil.acheterPlace(donnees: Donnees): boolean
	if not payer(donnees, Profil.prixPlace(donnees)) then
		return false
	end
	donnees.places += 1
	Profil.avancerTutoriel(donnees, "place")
	return true
end

-- Monte l'animal `id` d'un niveau ; renvoie true si l'achat a eu lieu.
function Profil.monterNiveau(donnees: Donnees, id: string): boolean
	if not payer(donnees, Profil.prixNiveau(donnees, id)) then
		return false
	end
	donnees.animaux[id].niveau += 1
	return true
end

-- Revend l'animal `id` (même s'il est placé) ; renvoie le prix touché, ou nil si l'animal n'existe pas.
function Profil.revendre(donnees: Donnees, id: string): number?
	local animal = donnees.animaux[id]
	if animal == nil then
		return nil
	end
	local prix = Economie.prixRevente(animal.espece, animal.alteration)
	donnees.animaux[id] = nil
	donnees.argent += prix
	return prix
end

-- Production de base que l'aquarium peut atteindre : les meilleurs animaux possédés, autant que de places
-- (sans bonus). Sert au prix du boost : retirer ses animaux avant d'acheter ne le rend pas moins cher.
function Profil.productionPotentielle(donnees: Donnees): number
	local productions = {}
	for _, animal in donnees.animaux do
		table.insert(productions, Economie.production(animal.espece, animal.niveau, animal.alteration))
	end
	table.sort(productions, function(a, b)
		return a > b
	end)
	local total = 0
	for i = 1, math.min(donnees.places, #productions) do
		total += productions[i]
	end
	return total
end

-- Prix du boost de la boutique : quelques minutes de production de base actuelle (décorations comprises, sans boosts).
function Profil.prixBoost(donnees: Donnees): number
	local minutes = BoostsConfig.Boutique.prixMinutesProduction
	return math.floor(Profil.productionPotentielle(donnees) * Bonus.permanent(donnees) * minutes * 60)
end

-- État du boost à `maintenant` : "actif", "recharge" ou "disponible", avec l'heure de fin de l'état en cours.
function Profil.etatBoost(donnees: Donnees, maintenant: number): (string, number)
	local finRecharge = donnees.boostFin + BoostsConfig.Boutique.recharge
	local finActif = math.max(donnees.boostFin, donnees.boostOffertFin)
	if maintenant < finActif then
		return "actif", finActif
	elseif donnees.boostFin > 0 and maintenant < finRecharge then
		return "recharge", finRecharge
	end
	return "disponible", maintenant
end

-- Achète le boost de la boutique s'il est disponible et payable ; renvoie true si l'achat a eu lieu.
function Profil.acheterBoost(donnees: Donnees, maintenant: number): boolean
	if Profil.etatBoost(donnees, maintenant) ~= "disponible" or not payer(donnees, Profil.prixBoost(donnees)) then
		return false
	end
	donnees.boostFin = maintenant + BoostsConfig.Boutique.duree
	return true
end

-- Prix de l'altération `alteration` en boutique pour l'animal `id`, ou nil si impossible
-- (animal inconnu, altération pas vendue en boutique, ou animal déjà porteur de cette altération).
function Profil.prixAlteration(donnees: Donnees, id: string, alteration: string): number?
	local animal = donnees.animaux[id]
	local config = AlterationsConfig.ParId[alteration]
	if animal == nil or config == nil or config.rentabilite == nil or animal.alteration == alteration then
		return nil
	end
	local base = AnimauxConfig.ProductionBase[AnimauxConfig.ParId[animal.espece].rarete]
	return math.floor(base * (config.multiplicateur - 1) * config.rentabilite)
end

-- Achète et applique l'altération `alteration` sur l'animal `id` (remplace l'ancienne) ; renvoie true si appliquée.
function Profil.appliquerAlteration(donnees: Donnees, id: string, alteration: string): boolean
	if not payer(donnees, Profil.prixAlteration(donnees, id, alteration)) then
		return false
	end
	donnees.animaux[id].alteration = alteration
	return true
end

-- Applique gratuitement un objet d'altération gagné (n'importe quelle rareté) sur l'animal `id` ; renvoie true si
-- appliqué (refusé sans objet, pour un animal inconnu ou qui porte déjà cette altération).
function Profil.utiliserObjetAlteration(donnees: Donnees, id: string, alteration: string): boolean
	local animal = donnees.animaux[id]
	local nombre = donnees.objetsAlteration[alteration] or 0
	if animal == nil or nombre <= 0 or animal.alteration == alteration then
		return false
	end
	donnees.objetsAlteration[alteration] = if nombre > 1 then nombre - 1 else nil
	animal.alteration = alteration
	return true
end

-- Taille de l'inventaire d'animaux (agrandi par les achats Robux).
function Profil.tailleInventaire(donnees: Donnees): number
	return AquariumConfig.TailleInventaire + donnees.inventaireBonus
end

-- Le produit Robux peut-il être proposé au joueur maintenant ? (place suivante du bon palier de prix, décoration Robux
-- pas encore possédée.)
function Profil.produitDisponible(donnees: Donnees, produit: MonetisationConfig.Produit): boolean
	if produit.type == "place" then
		return table.find(produit.places :: { number }, donnees.places + 1) ~= nil
	elseif produit.type == "decoration" then
		for _, decoration in donnees.decorations do
			if decoration.type == produit.decoration then
				return false
			end
		end
	end
	return true
end

-- Donne le contenu d'un produit Robux acheté (le paiement est déjà fait : on donne toujours ce qui est possible).
function Profil.donnerProduit(donnees: Donnees, produit: MonetisationConfig.Produit, maintenant: number)
	if produit.type == "place" then
		donnees.places = math.min(donnees.places + 1, MonetisationConfig.PlacesMax)
	elseif produit.type == "inventaire" then
		donnees.inventaireBonus += MonetisationConfig.InventaireParAchat
	elseif produit.type == "boost" then
		local cle = produit.boost :: string
		local depart = math.max(maintenant, donnees.boostRobuxFin[cle] or 0) -- racheter prolonge
		donnees.boostRobuxFin[cle] = depart + BoostsConfig.Robux[cle].duree
	elseif produit.type == "alteration" then
		local alteration = produit.alteration :: string
		donnees.objetsAlteration[alteration] = (donnees.objetsAlteration[alteration] or 0) + 1
	elseif produit.type == "decoration" then
		local id = tostring(donnees.prochainIdDecoration)
		donnees.prochainIdDecoration += 1
		donnees.decorations[id] = { type = produit.decoration :: string }
	else
		warn(`Produit Robux de type inconnu : {produit.type}`)
	end
end

-- Attribue un reçu Robux une seule fois : renvoie false s'il a déjà été attribué. Le reçu est noté dans la même
-- modification des données que le contenu (sauvegardés ensemble).
function Profil.attribuerRecu(
	donnees: Donnees,
	recu: string,
	produit: MonetisationConfig.Produit,
	maintenant: number
): boolean
	if table.find(donnees.recus, recu) then
		return false
	end
	Profil.donnerProduit(donnees, produit, maintenant)
	table.insert(donnees.recus, recu)
	while #donnees.recus > MonetisationConfig.RecusGardes do
		table.remove(donnees.recus, 1)
	end
	return true
end

-- Nombre de cases de la grille des décorations (selon les places de l'aquarium).
function Profil.casesDecorations(donnees: Donnees): number
	return donnees.places * DecorationsConfig.CasesParPlace
end

-- Prix de la décoration `type`, ou nil si elle est inconnue ou pas encore débloquée par la plateforme.
function Profil.prixDecoration(donnees: Donnees, type: string): number?
	local config = DecorationsConfig.ParId[type]
	if config == nil then
		return nil
	end
	if config.palier == nil then
		return nil -- décoration Robux : pas en vente contre des pièces
	end
	local palier = DecorationsConfig.Paliers[config.palier]
	if donnees.plateforme < palier.plateforme then
		return nil
	end
	-- les décorations Robux ne comptent pas dans la hausse de prix
	local possedees = 0
	for _, decoration in donnees.decorations do
		local autre = DecorationsConfig.ParId[decoration.type]
		if autre and autre.palier then
			possedees += 1
		end
	end
	return math.floor(palier.prixBase * (1 + DecorationsConfig.HaussePrix) ^ possedees)
end

-- Achète la décoration `type` (elle va dans l'inventaire de décorations) ; renvoie son id, ou nil si refusé.
function Profil.acheterDecoration(donnees: Donnees, type: string): string?
	if not payer(donnees, Profil.prixDecoration(donnees, type)) then
		return nil
	end
	local id = tostring(donnees.prochainIdDecoration)
	donnees.prochainIdDecoration += 1
	donnees.decorations[id] = { type = type }
	return id
end

-- Pose la décoration `id` sur la première case libre ; renvoie la case, ou nil si impossible.
-- shortcut: première case libre, ajouter le choix de la case quand on habillera l'aménagement
function Profil.placerDecoration(donnees: Donnees, id: string): number?
	local decoration = donnees.decorations[id]
	if decoration == nil or decoration.case ~= nil then
		return nil
	end
	local occupees = {}
	for _, autre in donnees.decorations do
		if autre.case then
			occupees[autre.case] = true
		end
	end
	for case = 1, Profil.casesDecorations(donnees) do
		if not occupees[case] then
			decoration.case = case
			return case
		end
	end
	return nil
end

-- Remet la décoration `id` dans l'inventaire de décorations ; renvoie false si elle n'était pas posée.
function Profil.retirerDecoration(donnees: Donnees, id: string): boolean
	local decoration = donnees.decorations[id]
	if decoration == nil or decoration.case == nil then
		return false
	end
	decoration.case = nil
	return true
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
