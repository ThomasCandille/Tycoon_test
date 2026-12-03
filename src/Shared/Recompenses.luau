--!strict
-- Récompenses quotidiennes et de temps de jeu, et animaux mis de côté (logique pure, jours en UTC).
local DecorationsConfig = require(script.Parent.DecorationsConfig)
local Profil = require(script.Parent.Profil)
local RecompensesConfig = require(script.Parent.RecompensesConfig)
local AquariumConfig = require(script.Parent.AquariumConfig)
local Bonus = require(script.Parent.Bonus)
local Tirage = require(script.Parent.Tirage)

local Recompenses = {}

-- Ce qui a été donné, pour l'afficher au joueur.
export type Gain = { type: string, valeur: number?, id: string?, misDeCote: boolean? }

-- Numéro du jour UTC de l'heure `maintenant`.
function Recompenses.jour(maintenant: number): number
	return maintenant // RecompensesConfig.SecondesParJour
end

-- Ajoute un animal, ou le met de côté si l'inventaire est plein ; renvoie true s'il a été mis de côté.
local function ajouterOuMettreDeCote(donnees: Profil.Donnees, espece: string, alteration: string?): boolean
	if Profil.nombreAnimaux(donnees) >= AquariumConfig.TailleInventaire then
		table.insert(donnees.animauxEnAttente, { espece = espece, alteration = alteration })
		return true
	end
	Profil.ajouterAnimal(donnees, espece, alteration)
	return false
end

-- Donne la récompense `recompense` au joueur à l'heure `maintenant` ; renvoie ce qui a été donné.
function Recompenses.donner(
	donnees: Profil.Donnees,
	recompense: RecompensesConfig.Recompense,
	maintenant: number,
	rng: Random
): Gain
	local type = recompense.type
	if type == "production" then
		-- minutes de production : meilleurs animaux possédés dans la limite des places, décorations comprises
		local gain = Profil.productionPotentielle(donnees) * Bonus.permanent(donnees) * (recompense.minutes or 0) * 60
		donnees.collecteur += gain
		return { type = type, valeur = gain }
	elseif type == "boost" then
		-- prolonge le boost en cours (acheté ou offert), sans déclencher de recharge
		local depart = math.max(maintenant, donnees.boostFin, donnees.boostOffertFin)
		donnees.boostOffertFin = depart + (recompense.minutes or 0) * 60
		return { type = type, valeur = recompense.minutes }
	elseif type == "animal" or type == "invocation" then
		local espece, alteration
		if type == "animal" then
			espece = Tirage.animal(recompense.rarete :: string, rng)
		else
			local tirage = Tirage.invocation(donnees.plateforme, rng)
			espece, alteration = tirage.espece, tirage.alteration
		end
		return { type = "animal", id = espece, misDeCote = ajouterOuMettreDeCote(donnees, espece, alteration) }
	elseif type == "alteration" then
		local alteration = recompense.alteration :: string
		donnees.objetsAlteration[alteration] = (donnees.objetsAlteration[alteration] or 0) + 1
		return { type = type, id = alteration }
	elseif type == "decoration" then
		-- une décoration au hasard parmi celles du meilleur palier débloqué par la plateforme
		local meilleur = 1
		for numero, palier in DecorationsConfig.Paliers do
			if donnees.plateforme >= palier.plateforme then
				meilleur = math.max(meilleur, numero)
			end
		end
		local candidates = {}
		for _, decoration in DecorationsConfig.Liste do
			if decoration.palier == meilleur then
				table.insert(candidates, decoration.id)
			end
		end
		local choix = candidates[math.floor(rng:NextNumber() * #candidates) + 1]
		local id = tostring(donnees.prochainIdDecoration)
		donnees.prochainIdDecoration += 1
		donnees.decorations[id] = { type = choix }
		return { type = type, id = choix }
	end
	warn(`Récompense inconnue : {type}`)
	return { type = type }
end

-- Récompense quotidienne numéro `numero` (1 = jour 1 du cycle 1), avec son cycle et son jour.
function Recompenses.quotidienne(numero: number): (RecompensesConfig.Recompense, number, number)
	local cycle = (numero - 1) // 7 % #RecompensesConfig.Quotidien + 1
	local jour = (numero - 1) % 7 + 1
	return RecompensesConfig.Quotidien[cycle][jour], cycle, jour
end

-- La récompense quotidienne est-elle réclamable à `maintenant` (une par jour UTC) ?
function Recompenses.quotidienneDisponible(donnees: Profil.Donnees, maintenant: number): boolean
	return Recompenses.jour(maintenant) > donnees.quotidienJour
end

-- Réclame la récompense quotidienne suivante (jamais de retour en arrière, un jour manqué n'est pas perdu).
function Recompenses.reclamerQuotidienne(donnees: Profil.Donnees, maintenant: number, rng: Random): Gain?
	if not Recompenses.quotidienneDisponible(donnees, maintenant) then
		return nil
	end
	donnees.quotidienJour = Recompenses.jour(maintenant)
	donnees.quotidienIndex += 1
	return Recompenses.donner(donnees, (Recompenses.quotidienne(donnees.quotidienIndex)), maintenant, rng)
end

-- Ajoute `secondes` de jeu au compteur du jour UTC ; remet le compteur à zéro au changement de jour.
function Recompenses.compterTempsDeJeu(donnees: Profil.Donnees, maintenant: number, secondes: number)
	local jour = Recompenses.jour(maintenant)
	if donnees.tempsJeuJour ~= jour then
		donnees.tempsJeuJour = jour
		donnees.tempsJeuSecondes = 0
		donnees.tempsJeuReclames = {}
	end
	donnees.tempsJeuSecondes += secondes
end

-- Réclame le palier de temps de jeu de `minutes` s'il est atteint aujourd'hui et pas encore réclamé.
function Recompenses.reclamerTempsDeJeu(
	donnees: Profil.Donnees,
	minutes: number,
	maintenant: number,
	rng: Random
): Gain?
	Recompenses.compterTempsDeJeu(donnees, maintenant, 0) -- remise à zéro éventuelle du jour
	for _, palier in RecompensesConfig.TempsDeJeu do
		local cle = tostring(palier.minutes)
		if palier.minutes == minutes and not donnees.tempsJeuReclames[cle] then
			if donnees.tempsJeuSecondes < minutes * 60 then
				return nil
			end
			donnees.tempsJeuReclames[cle] = true
			return Recompenses.donner(donnees, palier.recompense, maintenant, rng)
		end
	end
	return nil
end

-- Récupère les animaux mis de côté, tant qu'il y a de la place ; renvoie le nombre récupéré.
function Recompenses.reclamerEnAttente(donnees: Profil.Donnees): number
	local recuperes = 0
	while #donnees.animauxEnAttente > 0 and Profil.nombreAnimaux(donnees) < AquariumConfig.TailleInventaire do
		local animal = table.remove(donnees.animauxEnAttente, 1) :: { espece: string, alteration: string? }
		Profil.ajouterAnimal(donnees, animal.espece, animal.alteration)
		recuperes += 1
	end
	return recuperes
end

return Recompenses
