--!strict
-- Boutique (monnaie du jeu) : boost de production. UI dans StarterGui.Boutique (trouvée par les noms).
-- Le bouton d'ouverture affiche aussi le temps restant du boost ou de sa recharge.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BoostsConfig = require(ReplicatedStorage.Shared.BoostsConfig)
local Format = require(ReplicatedStorage.Shared.Format)
local Profil = require(ReplicatedStorage.Shared.Profil)
local EtatClient = require(script.Parent.EtatClient)

local remoteBoost = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("AcheterBoost") :: RemoteEvent

local gui = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Boutique")
local panneau = gui:WaitForChild("Panneau") :: Frame
local boutonOuvrir = gui:WaitForChild("BoutonBoutique") :: TextButton
local libelle = boutonOuvrir:WaitForChild("Libelle") :: TextLabel
local boutonFermer = panneau:WaitForChild("BoutonFermer") :: TextButton
local ligneBoost = panneau:WaitForChild("Boost") :: Frame
local texteBoost = ligneBoost:WaitForChild("Texte") :: TextLabel
local boutonBoost = ligneBoost:WaitForChild("Bouton") :: TextButton

local COULEUR_ACHAT = boutonBoost.BackgroundColor3
local COULEUR_INDISPONIBLE = Color3.fromRGB(90, 100, 115)
local DESCRIPTION =
	`Production ×{BoostsConfig.Boutique.multiplicateur} pendant {BoostsConfig.Boutique.duree // 60} min`

boutonOuvrir.Activated:Connect(function()
	panneau.Visible = not panneau.Visible
end)
boutonFermer.Activated:Connect(function()
	panneau.Visible = false
end)
boutonBoost.Activated:Connect(function()
	remoteBoost:FireServer()
end)

-- Durée lisible en m:ss.
local function minutesSecondes(secondes: number): string
	local s = math.max(0, math.ceil(secondes))
	return string.format("%d:%02d", s // 60, s % 60)
end

-- Met à jour la ligne du boost et le bouton d'ouverture (appelé chaque seconde et à chaque changement d'état).
local function maj()
	local donnees = EtatClient.donnees
	if donnees == nil then
		return
	end
	local maintenant = workspace:GetServerTimeNow()
	local etat, fin = Profil.etatBoost(donnees, maintenant)
	local prix = Profil.prixBoost(donnees)
	if etat == "actif" then
		texteBoost.Text = `Boost actif : {minutesSecondes(fin - maintenant)}`
		boutonBoost.Text = "Actif"
		libelle.Text = `×{BoostsConfig.Boutique.multiplicateur} {minutesSecondes(fin - maintenant)}`
	elseif etat == "recharge" then
		texteBoost.Text = `Recharge : {minutesSecondes(fin - maintenant)}`
		boutonBoost.Text = Format.abreger(prix)
		libelle.Text = "Boutique"
	else
		texteBoost.Text = DESCRIPTION
		boutonBoost.Text = Format.abreger(prix)
		libelle.Text = "Boutique"
	end
	boutonBoost.BackgroundColor3 = if etat == "disponible" and donnees.argent >= prix
		then COULEUR_ACHAT
		else COULEUR_INDISPONIBLE
end

EtatClient.Change:Connect(maj)
while true do
	maj()
	task.wait(1)
end
