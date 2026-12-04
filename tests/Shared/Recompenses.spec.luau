--!strict
-- Récompenses (lot 12) : calendrier quotidien, temps de jeu, contenu des récompenses.
local Loader = require("../lib/Loader")
local Rng = require("../lib/Rng")
local egal = require("../lib/egal")

local AnimauxConfig = Loader.load("AnimauxConfig")
local Bonus = Loader.load("Bonus")
local DecorationsConfig = Loader.load("DecorationsConfig")
local Profil = Loader.load("Profil")
local Recompenses = Loader.load("Recompenses")

local JOUR = 86_400
local T = 20_000 * JOUR -- un jour UTC quelconque, à minuit

-- Joueur avec un Rare 2 placé (600/s), 2 places.
local function joueur()
	local donnees = Profil.nouveau()
	Profil.placer(donnees, Profil.ajouterAnimal(donnees, "Rare2"))
	return donnees
end

return {
	["calendrier : jour 2 Rare / Épique / Rare / Légendaire, jour 5 Nature → Gold, puis en boucle"] = function()
		egal(Recompenses.quotidienne(2).rarete, "Rare")
		egal(Recompenses.quotidienne(9).rarete, "Epique")
		egal(Recompenses.quotidienne(23).rarete, "Legendaire")
		egal(Recompenses.quotidienne(26).alteration, "Gold")
		egal(Recompenses.quotidienne(29).type, "production") -- jour 1 du cycle 1 à nouveau
		local _, cycle, jour = Recompenses.quotidienne(30)
		egal(cycle, 1)
		egal(jour, 2)
	end,

	["une réclamation par jour UTC ; un jour manqué n'est pas perdu"] = function()
		local donnees = joueur()
		local rng = Rng.graine(1)
		assert(Recompenses.reclamerQuotidienne(donnees, T + 100, rng), "jour 1 refusé")
		egal(Recompenses.reclamerQuotidienne(donnees, T + JOUR - 1, rng), nil)
		-- revient 3 jours plus tard : reçoit le jour 2, pas le jour 4
		local gain = Recompenses.reclamerQuotidienne(donnees, T + 3 * JOUR, rng)
		egal((gain :: any).type, "animal")
		egal(donnees.quotidienIndex, 2)
	end,

	["minutes de production : meilleurs animaux dans la limite des places, décorations comprises"] = function()
		local donnees = joueur()
		Profil.retirer(donnees, "1") -- retirer ses animaux ne change rien
		donnees.argent = 1e9
		Profil.placerDecoration(donnees, Profil.acheterDecoration(donnees, "Algue") :: string)
		donnees.argent = 0
		local gain = Recompenses.donner(donnees, { type = "production", minutes = 5 }, T, Rng.graine(1))
		egal(gain.valeur, 600 * 1.02 * 300)
	end,

	["boost offert : prolonge le boost en cours, sans recharge"] = function()
		local donnees = joueur()
		donnees.boostFin = T + 100 -- boost acheté encore actif 100 s
		Recompenses.donner(donnees, { type = "boost", minutes = 10 }, T, Rng.graine(1))
		egal(donnees.boostOffertFin, T + 100 + 600)
		egal(Bonus.boostBoutique(donnees, T + 650), 2)
		egal(Profil.etatBoost(donnees, T + 650), "actif")
		-- après la fin : recharge comptée depuis la fin du boost ACHETÉ, pas de l'offert
		egal(Profil.etatBoost(donnees, T + 100 + 1200), "disponible")
	end,

	["un animal gagné avec l'inventaire plein est mis de côté, puis récupérable"] = function()
		local donnees = joueur()
		for _ = 1, 99 do
			Profil.ajouterAnimal(donnees, "Commun1")
		end
		local gain = Recompenses.donner(donnees, { type = "animal", rarete = "Epique" }, T, Rng.graine(1))
		egal(gain.misDeCote, true)
		egal(AnimauxConfig.ParId[donnees.animauxEnAttente[1].espece].rarete, "Epique")
		egal(Recompenses.reclamerEnAttente(donnees), 0)
		Profil.revendre(donnees, "2")
		egal(Recompenses.reclamerEnAttente(donnees), 1)
		egal(#donnees.animauxEnAttente, 0)
	end,

	["objet d'altération gagné : gratuit, sur n'importe quelle rareté"] = function()
		local donnees = joueur()
		local mythique = Profil.ajouterAnimal(donnees, "Mythique1")
		Recompenses.donner(donnees, { type = "alteration", alteration = "Gold" }, T, Rng.graine(1))
		egal(Profil.utiliserObjetAlteration(donnees, mythique, "Gold"), true)
		egal(donnees.animaux[mythique].alteration, "Gold")
		egal(donnees.objetsAlteration.Gold, nil)
		egal(donnees.argent, 0)
		egal(Profil.utiliserObjetAlteration(donnees, mythique, "Gold"), false)
	end,

	["décoration offerte : meilleur palier débloqué, compte dans la hausse de prix"] = function()
		local donnees = joueur()
		donnees.plateforme = 3
		local gain = Recompenses.donner(donnees, { type = "decoration" }, T, Rng.graine(4))
		egal(DecorationsConfig.ParId[gain.id :: string].palier, 3)
		egal(Profil.prixDecoration(donnees, "Algue"), 34_500)
	end,

	["temps de jeu : paliers atteints seulement, une fois par jour, remis à zéro le lendemain"] = function()
		local donnees = joueur()
		local rng = Rng.graine(1)
		Recompenses.compterTempsDeJeu(donnees, T + 10, 299)
		egal(Recompenses.reclamerTempsDeJeu(donnees, 5, T + 10, rng), nil)
		assert(Recompenses.reclamerTempsDeJeu(donnees, 3, T + 10, rng), "palier 3 refusé")
		egal(Recompenses.reclamerTempsDeJeu(donnees, 3, T + 10, rng), nil)
		Recompenses.compterTempsDeJeu(donnees, T + 11, 1)
		assert(Recompenses.reclamerTempsDeJeu(donnees, 5, T + 11, rng), "palier 5 refusé")
		egal(Recompenses.reclamerTempsDeJeu(donnees, 7, T + 11, rng), nil) -- palier inexistant
		Recompenses.compterTempsDeJeu(donnees, T + JOUR, 1)
		egal(donnees.tempsJeuSecondes, 1)
		egal(Recompenses.reclamerTempsDeJeu(donnees, 3, T + JOUR, rng), nil)
	end,
}
