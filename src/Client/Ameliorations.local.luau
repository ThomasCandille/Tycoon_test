--!strict
-- Panneau des améliorations : plateforme d'invocation et places de l'aquarium. UI dans StarterGui.Ameliorations.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Format = require(ReplicatedStorage.Shared.Format)
local InvocationConfig = require(ReplicatedStorage.Shared.InvocationConfig)
local Profil = require(ReplicatedStorage.Shared.Profil)
local EtatClient = require(script.Parent.EtatClient)

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local remotePlateforme = remotes:WaitForChild("AcheterPlateforme") :: RemoteEvent
local remotePlace = remotes:WaitForChild("AcheterPlace") :: RemoteEvent

local gui = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Ameliorations")
local panneau = gui:WaitForChild("Panneau") :: Frame
local lignePlateforme = panneau:WaitForChild("Plateforme") :: Frame
local lignePlaces = panneau:WaitForChild("Places") :: Frame
local boutonOuvrir = gui:WaitForChild("BoutonAmeliorations") :: TextButton
local boutonFermer = panneau:WaitForChild("BoutonFermer") :: TextButton
local pastille = boutonOuvrir:WaitForChild("Pastille") :: GuiObject
local boutonPlateforme = lignePlateforme:WaitForChild("Bouton") :: TextButton
local boutonPlace = lignePlaces:WaitForChild("Bouton") :: TextButton

local COULEUR_ACHAT = boutonPlateforme.BackgroundColor3
local COULEUR_INDISPONIBLE = Color3.fromRGB(90, 100, 115) -- pas assez d'argent, ou maximum atteint

boutonOuvrir.Activated:Connect(function()
	panneau.Visible = not panneau.Visible
end)
boutonFermer.Activated:Connect(function()
	panneau.Visible = false
end)
boutonPlateforme.Activated:Connect(function()
	remotePlateforme:FireServer()
end)
boutonPlace.Activated:Connect(function()
	remotePlace:FireServer()
end)

-- Remplit une ligne : texte d'état et bouton (prix, ou « Max »).
local function majLigne(ligne: Frame, texte: string, prix: number?, argent: number)
	local etiquette = ligne:FindFirstChild("Texte") :: TextLabel
	etiquette.Text = texte
	local bouton = ligne:FindFirstChild("Bouton") :: TextButton
	bouton.Text = if prix then Format.abreger(prix) else "Max"
	bouton.BackgroundColor3 = if prix and argent >= prix then COULEUR_ACHAT else COULEUR_INDISPONIBLE
end

EtatClient.suivre(function(donnees)
	local tirage = InvocationConfig.Plateformes[donnees.plateforme].prixTirage
	majLigne(
		lignePlateforme,
		`Plateforme niv {donnees.plateforme}/{#InvocationConfig.Plateformes} · tirage {Format.abreger(tirage)}`,
		Profil.prixPlateforme(donnees),
		donnees.argent
	)
	majLigne(lignePlaces, `Places : {donnees.places}`, Profil.prixPlace(donnees), donnees.argent)
	local prixPlateforme, prixPlace = Profil.prixPlateforme(donnees), Profil.prixPlace(donnees)
	pastille.Visible = (prixPlateforme ~= nil and donnees.argent >= prixPlateforme)
		or (prixPlace ~= nil and donnees.argent >= prixPlace)
end)
