--!strict
-- Bandeau de messages (UI dans StarterGui.Invocation, trouvée par les noms) :
-- résultat d'une invocation après le suspense (3 s) ou raison d'un refus, et notifications du serveur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AnimauxConfig = require(ReplicatedStorage.Shared.AnimauxConfig)
local Format = require(ReplicatedStorage.Shared.Format)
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

local remotes = ReplicatedStorage:WaitForChild("Remotes")

local remoteResultat = remotes:WaitForChild("ResultatInvocation") :: RemoteEvent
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

-- Texte d'une récompense reçue (voir Shared/Recompenses, type Gain).
local function texteGain(gain): string
	if gain.type == "production" then
		return `+{Format.abreger(gain.valeur)} au collecteur`
	elseif gain.type == "boost" then
		return `boost ×2 pendant {gain.valeur} min`
	elseif gain.type == "animal" then
		local config = AnimauxConfig.ParId[gain.id]
		local suite = if gain.misDeCote then " (mis de côté : inventaire plein)" else ""
		return `{config.nom} ({config.rarete}){suite}`
	elseif gain.type == "alteration" then
		return `objet d'altération {gain.id}`
	elseif gain.type == "decoration" then
		return `décoration {gain.id}`
	end
	return "?"
end

-- Notifications du serveur (ex. gains hors ligne à la connexion).
local remoteNotification = remotes:WaitForChild("Notification") :: RemoteEvent
remoteNotification.OnClientEvent:Connect(function(notification)
	if notification.type == "recompense" then
		montrer(`Récompense : {texteGain(notification.gain)}`, 3)
	elseif notification.type == "poisson" then
		montrer(`Poisson attrapé : +{Format.abreger(notification.gain)} au collecteur`, 1.5)
	elseif notification.type == "horsLigne" then
		local minutes = math.floor(notification.secondes / 60)
		local duree = if minutes >= 60
			then `{minutes // 60} h {minutes % 60} min`
			elseif minutes >= 1 then `{minutes} min`
			else "moins d'une minute"
		montrer(`Pendant ton absence ({duree}) : +{Format.abreger(notification.gain)} au collecteur`, 6)
	end
end)
