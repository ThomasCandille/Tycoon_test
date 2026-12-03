--!strict
-- Récompenses : compteur de temps de jeu (chaque seconde, jour UTC du serveur), réclamations demandées par le client
-- et vérifiées ici, animaux mis de côté, objets d'altération gagnés.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Profil = require(ReplicatedStorage.Shared.Profil)
local Recompenses = require(ReplicatedStorage.Shared.Recompenses)
local Aquarium = require(script.Parent.Aquarium)
local Donnees = require(script.Parent.Donnees)
local creerRemote = require(script.Parent.Remotes)

local ServeurRecompenses = {}

local rng = Random.new()

-- Publie l'état et prévient le client de ce qu'il a reçu.
local function annoncer(player: Player, gain: Recompenses.Gain?)
	if gain then
		Donnees.publier(player)
		Donnees.notifier(player, { type = "recompense", gain = gain })
	end
end

function ServeurRecompenses.demarrer()
	creerRemote("ReclamerQuotidienne").OnServerEvent:Connect(function(player)
		local donnees = Donnees.de(player)
		if donnees then
			annoncer(player, Recompenses.reclamerQuotidienne(donnees, workspace:GetServerTimeNow(), rng))
		end
	end)
	creerRemote("ReclamerTempsDeJeu").OnServerEvent:Connect(function(player, minutes: unknown)
		local donnees = Donnees.de(player)
		if donnees and typeof(minutes) == "number" then
			annoncer(player, Recompenses.reclamerTempsDeJeu(donnees, minutes, workspace:GetServerTimeNow(), rng))
		end
	end)
	creerRemote("ReclamerEnAttente").OnServerEvent:Connect(function(player)
		local donnees = Donnees.de(player)
		if donnees and Recompenses.reclamerEnAttente(donnees) > 0 then
			Donnees.publier(player)
		end
	end)
	creerRemote("UtiliserObjetAlteration").OnServerEvent:Connect(function(player, id: unknown, alteration: unknown)
		local donnees = Donnees.de(player)
		if donnees == nil or typeof(id) ~= "string" or typeof(alteration) ~= "string" then
			return
		end
		if Profil.utiliserObjetAlteration(donnees, id, alteration) then
			Aquarium.charger(player)
			Donnees.publier(player)
		end
	end)

	-- Compteur de temps de jeu, répliqué par l'attribut « TempsDeJeu » (secondes jouées aujourd'hui, UTC).
	task.spawn(function()
		while true do
			task.wait(1)
			local maintenant = workspace:GetServerTimeNow()
			for _, player in Players:GetPlayers() do
				local donnees = Donnees.de(player)
				if donnees then
					local jourAvant = donnees.tempsJeuJour
					Recompenses.compterTempsDeJeu(donnees, maintenant, 1)
					player:SetAttribute("TempsDeJeu", donnees.tempsJeuSecondes)
					if donnees.tempsJeuJour ~= jourAvant then
						Donnees.publier(player) -- nouveau jour : paliers réclamés remis à zéro
					end
				end
			end
		end
	end)
end

return ServeurRecompenses
