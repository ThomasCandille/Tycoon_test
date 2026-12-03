--!strict
-- Affichages des parcelles côté client :
-- - les prompts ne s'affichent que sur sa propre parcelle ;
-- - le montant du collecteur (BillboardGui « Affichage » du Collecteur) sur sa parcelle ;
-- - le panneau de la Bourse du point de vente, qui s'illumine (avec son) à partir de ×1,5.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BourseConfig = require(ReplicatedStorage.Shared.BourseConfig)
local Format = require(ReplicatedStorage.Shared.Format)

local joueur = Players.LocalPlayer
local COULEUR_PIC = Color3.fromRGB(255, 200, 40)

local function estAMoi(parcelle: Instance): boolean
	return parcelle:GetAttribute("Proprietaire") == joueur.UserId
end

local function maParcelle(): Instance?
	for _, parcelle in CollectionService:GetTagged("Parcelle") do
		if estAMoi(parcelle) then
			return parcelle
		end
	end
	return nil
end

-- Active les prompts et l'affichage du collecteur sur sa parcelle seulement.
local function majParcelle(parcelle: Instance)
	local aMoi = estAMoi(parcelle)
	for _, objet in parcelle:GetDescendants() do
		if objet:IsA("ProximityPrompt") then
			objet.Enabled = aMoi
		end
	end
	local affichage = parcelle:FindFirstChild("Collecteur") and parcelle.Collecteur:FindFirstChild("Affichage")
	if affichage and affichage:IsA("BillboardGui") then
		affichage.Enabled = aMoi
	end
end

local majBourse: () -> ()

-- Suit une parcelle. Avec le streaming, ses parties arrivent plus tard : on rafraîchit à chaque ajout.
local function suivreParcelle(parcelle: Instance)
	local enAttente = false
	local function rafraichir()
		if enAttente then
			return
		end
		enAttente = true
		task.defer(function()
			enAttente = false
			majParcelle(parcelle)
			majBourse()
		end)
	end
	rafraichir()
	parcelle:GetAttributeChangedSignal("Proprietaire"):Connect(rafraichir)
	parcelle.DescendantAdded:Connect(rafraichir)
end

-- Montant du collecteur de sa parcelle.
local function majCollecteur()
	local parcelle = maParcelle()
	local collecteur = parcelle and parcelle:FindFirstChild("Collecteur")
	local affichage = collecteur and collecteur:FindFirstChild("Affichage")
	local montant = affichage and affichage:FindFirstChild("Montant")
	if montant and montant:IsA("TextLabel") then
		montant.Text = Format.abreger(joueur:GetAttribute("Collecteur") or 0)
	end
end
joueur:GetAttributeChangedSignal("Collecteur"):Connect(majCollecteur)

-- Panneaux de la Bourse de toutes les parcelles ; le son ne joue que sur la sienne, au passage du seuil.
local couleursNormales: { [BasePart]: Color3 } = {}
local etaitEnPic = false
function majBourse()
	local cours = ReplicatedStorage:GetAttribute("CoursBourse")
	if typeof(cours) ~= "number" then
		return
	end
	local enPic = cours >= BourseConfig.SeuilPanneau
	for _, parcelle in CollectionService:GetTagged("Parcelle") do
		local point = parcelle:FindFirstChild("PointDeVente")
		local panneau = point and point:FindFirstChild("PanneauBourse")
		if panneau and panneau:IsA("BasePart") then
			couleursNormales[panneau] = couleursNormales[panneau] or panneau.Color
			panneau.Color = if enPic then COULEUR_PIC else couleursNormales[panneau]
			local texte = panneau:FindFirstChild("Ecran") and panneau.Ecran:FindFirstChild("Cours")
			if texte and texte:IsA("TextLabel") then
				texte.Text = string.format("×%.2f", cours)
			end
			local son = panneau:FindFirstChild("SonPic")
			if enPic and not etaitEnPic and estAMoi(parcelle) and son and son:IsA("Sound") and son.SoundId ~= "" then
				son:Play()
			end
		end
	end
	etaitEnPic = enPic
end
ReplicatedStorage:GetAttributeChangedSignal("CoursBourse"):Connect(majBourse)

for _, parcelle in CollectionService:GetTagged("Parcelle") do
	suivreParcelle(parcelle)
end
CollectionService:GetInstanceAddedSignal("Parcelle"):Connect(suivreParcelle)
