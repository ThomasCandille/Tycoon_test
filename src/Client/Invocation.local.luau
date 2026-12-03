--!strict
-- Affiche le résultat d'une invocation après le suspense (3 s), ou la raison d'un refus.
-- UI dans StarterGui.Invocation (trouvée par les noms).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AnimauxConfig = require(ReplicatedStorage.Shared.AnimauxConfig)
local InvocationConfig = require(ReplicatedStorage.Shared.InvocationConfig)

local gui = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Invocation")
local cadre = gui:WaitForChild("Resultat") :: Frame
local texte = cadre:WaitForChild("Texte") :: TextLabel
cadre.Visible = false

local RAISONS = {
	argent = "Pas assez d'argent",
	inventaire = "Inventaire plein",
}

local affichage = 0 -- numéro de l'affichage en cours, pour qu'un ancien ne cache pas le suivant

-- Montre `message` pendant `duree` secondes.
local function montrer(message: string, duree: number)
	affichage += 1
	local numero = affichage
	texte.Text = message
	cadre.Visible = true
	task.delay(duree, function()
		if affichage == numero then
			cadre.Visible = false
		end
	end)
end
local remoteResultat = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ResultatInvocation") :: RemoteEvent
remoteResultat.OnClientEvent:Connect(function(resultat)
	if resultat.erreur then
		montrer(RAISONS[resultat.erreur] or "Invocation impossible", 2)
		return
	end
	montrer("Invocation…", InvocationConfig.DureeInvocation)
	task.wait(InvocationConfig.DureeInvocation)
	local config = AnimauxConfig.ParId[resultat.espece]
	local alteration = if resultat.alteration then ` · {resultat.alteration} !` else ""
	montrer(`{config.nom} ({config.rarete}){alteration}`, 3)
end)
