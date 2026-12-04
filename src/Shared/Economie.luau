--!strict
-- Calculs d'économie : production d'un animal, prix des niveaux, revente, vente de ressource.
local AlterationsConfig = require(script.Parent.AlterationsConfig)
local AnimauxConfig = require(script.Parent.AnimauxConfig)
local EconomieConfig = require(script.Parent.EconomieConfig)
local NiveauxConfig = require(script.Parent.NiveauxConfig)

local Economie = {}

-- Multiplicateur d'une altération (1 sans altération ; warn si l'id est inconnu).
local function multiplicateurAlteration(alteration: string?): number
	if alteration == nil then
		return 1
	end
	local config = AlterationsConfig.ParId[alteration]
	if config == nil then
		warn(`Altération inconnue : {alteration}`)
		return 1
	end
	return config.multiplicateur
end

-- Production (ressources/s) d'un animal `espece` au niveau `niveau`, avec son altération éventuelle.
function Economie.production(espece: string, niveau: number, alteration: string?): number
	local base = AnimauxConfig.ParId[espece].production
	return base * NiveauxConfig.MultiplicateurParNiveau ^ (niveau - 1) * multiplicateurAlteration(alteration)
end

-- Prix pour passer un animal `espece` du niveau `niveau` au suivant ; nil au niveau maximum.
-- Le prix suit la production de base de la rareté (GDD : « proportionnel à la rareté »), pas celle de l'animal.
function Economie.prixNiveau(espece: string, niveau: number): number?
	if niveau >= NiveauxConfig.NiveauMax then
		return nil
	end
	local base = AnimauxConfig.ProductionBase[AnimauxConfig.ParId[espece].rarete]
	return math.floor(NiveauxConfig.PrixFacteur * base * NiveauxConfig.PrixCroissance ^ (niveau - 1))
end

-- Prix de revente d'un animal : quelques secondes de sa production de base, altération comprise, niveaux exclus.
function Economie.prixRevente(espece: string, alteration: string?): number
	return math.floor(EconomieConfig.SecondesRevente * Economie.production(espece, 1, alteration))
end

-- Pièces gagnées en vendant `ressource` au cours `cours`.
function Economie.vente(ressource: number, cours: number): number
	return math.floor(ressource * EconomieConfig.PrixRessource * cours)
end

return Economie
