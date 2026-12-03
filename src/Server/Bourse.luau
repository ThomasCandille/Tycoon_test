--!strict
-- Bourse aux poissons : un cours commun au serveur, tiré toutes les 20 s.
-- Répliqué par les attributs de ReplicatedStorage : « CoursBourse » (nombre) et « HistoriqueBourse »
-- (derniers cours séparés par des espaces, le plus récent en premier).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BourseConfig = require(ReplicatedStorage.Shared.BourseConfig)
local Tirage = require(ReplicatedStorage.Shared.Tirage)

local Bourse = {}

local rng = Random.new()
local cours = 1
local historique: { string } = {}

-- Cours actuel (multiplicateur du prix de vente).
function Bourse.cours(): number
	return cours
end

-- Tire un nouveau cours et le publie.
local function nouveauCours()
	cours = Tirage.coursBourse(rng)
	table.insert(historique, 1, string.format("%.2f", cours))
	historique[BourseConfig.TailleHistorique + 1] = nil
	ReplicatedStorage:SetAttribute("CoursBourse", cours)
	ReplicatedStorage:SetAttribute("HistoriqueBourse", table.concat(historique, " "))
end

-- Lance la boucle de la Bourse.
function Bourse.demarrer()
	nouveauCours()
	task.spawn(function()
		while true do
			task.wait(BourseConfig.Intervalle)
			nouveauCours()
		end
	end)
end

return Bourse
