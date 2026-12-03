--!strict
-- Rayon Robux de la Boutique (StarterGui.Boutique.Panneau.Robux, une ligne par GamePass ou produit) et tuile
-- « Vendre » à distance (StarterGui.HUD.BoutonVendreDistance, visible avec le GamePass). Le client ne fait que
-- demander : le serveur vérifie, ouvre la fenêtre d'achat et accorde après confirmation de Roblox.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MonetisationConfig = require(ReplicatedStorage.Shared.MonetisationConfig)
local Profil = require(ReplicatedStorage.Shared.Profil)
local EtatClient = require(script.Parent.EtatClient)

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local remoteAcheter = remotes:WaitForChild("AcheterRobux") :: RemoteEvent
local remoteVendre = remotes:WaitForChild("VendreDistance") :: RemoteEvent

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local liste = playerGui:WaitForChild("Boutique"):WaitForChild("Panneau"):WaitForChild("Robux") :: ScrollingFrame
local modeleLigne = liste:WaitForChild("ModeleLigne") :: Frame
local boutonVendre = playerGui:WaitForChild("HUD"):WaitForChild("BoutonVendreDistance") :: GuiButton
modeleLigne.Visible = false
boutonVendre.Visible = false

local COULEUR_ROBUX = (modeleLigne:WaitForChild("Bouton") :: TextButton).BackgroundColor3
local COULEUR_INDISPONIBLE = Color3.fromRGB(90, 100, 115)

-- Ordre d'affichage.
local GAMEPASS = { "Production2", "VenteDistance", "HorsLigne8h" }
local PRODUITS = {
	"BoostX2",
	"BoostX3",
	"Place11a12",
	"Place13a15",
	"Place16a18",
	"Place19a20",
	"Inventaire50",
	"ObjetNature",
	"ObjetBronze",
	"ObjetSilver",
	"Deco5",
	"Deco10",
	"Deco15",
}
local DESCRIPTIONS = {
	Production2 = "Toute ta production ×2, pour toujours",
	VenteDistance = "Bouton pour collecter et vendre de partout",
	HorsLigne8h = "Gains hors ligne jusqu'à 8 h au lieu de 2 h",
	BoostX2 = "Production ×2 pendant 30 min",
	BoostX3 = "Production ×3 pendant 30 min",
	Inventaire50 = "+50 places d'inventaire",
	ObjetNature = "Altération Nature ×1,5 à appliquer",
	ObjetBronze = "Altération Bronze ×2 à appliquer",
	ObjetSilver = "Altération Silver ×3 à appliquer",
	Deco5 = "Décoration +5 % (une seule)",
	Deco10 = "Décoration +10 % (une seule)",
	Deco15 = "Décoration +15 % (une seule)",
}

-- Ajoute une ligne ; `cle` nil = bouton grisé.
local function ligne(ordre: number, nom: string, info: string, texteBouton: string, cle: string?)
	local nouvelle = modeleLigne:Clone()
	nouvelle.Name = `Ligne{ordre}`
	nouvelle.LayoutOrder = ordre
	nouvelle.Visible = true
	local etiquetteNom = nouvelle:FindFirstChild("Nom") :: TextLabel
	local etiquetteInfo = nouvelle:FindFirstChild("Info") :: TextLabel
	local bouton = nouvelle:FindFirstChild("Bouton") :: TextButton
	etiquetteNom.Text = nom
	etiquetteInfo.Text = info
	bouton.Text = texteBouton
	bouton.BackgroundColor3 = if cle then COULEUR_ROBUX else COULEUR_INDISPONIBLE
	if cle then
		bouton.Activated:Connect(function()
			remoteAcheter:FireServer(cle)
		end)
	end
	nouvelle.Parent = liste
end

EtatClient.suivre(function(donnees)
	for _, enfant in liste:GetChildren() do
		if enfant:IsA("Frame") and enfant ~= modeleLigne then
			enfant:Destroy()
		end
	end
	local ordre = 0
	for _, cle in GAMEPASS do
		local pass = MonetisationConfig.GamePass[cle]
		ordre += 1
		if donnees.gamepass[cle] then
			ligne(ordre, pass.nom, DESCRIPTIONS[cle], "✓ Possédé")
		elseif pass.id == 0 then
			ligne(ordre, pass.nom, DESCRIPTIONS[cle], "Bientôt")
		else
			ligne(ordre, pass.nom, DESCRIPTIONS[cle], `R$ {pass.prix}`, cle)
		end
	end
	for _, cle in PRODUITS do
		local produit = MonetisationConfig.Produits[cle]
		local disponible = Profil.produitDisponible(donnees, produit)
		-- une seule tranche de places est montrée : celle de la prochaine place
		if produit.type ~= "place" or disponible then
			ordre += 1
			local info = if produit.type == "place"
				then `Place n°{donnees.places + 1} de l'aquarium`
				else DESCRIPTIONS[cle]
			if not disponible then
				ligne(ordre, produit.nom, info, "✓ Possédée")
			elseif produit.id == 0 then
				ligne(ordre, produit.nom, info, "Bientôt")
			else
				ligne(ordre, produit.nom, info, `R$ {produit.prix}`, cle)
			end
		end
	end
	boutonVendre.Visible = donnees.gamepass.VenteDistance == true
end)

boutonVendre.Activated:Connect(function()
	remoteVendre:FireServer()
end)
