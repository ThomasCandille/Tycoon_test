--!strict
-- Tutoriel : consigne de l'étape en cours (StarterGui.Tutoriel.Consigne) et mise en évidence de sa cible : une partie
-- de sa parcelle (contour + flèche au-dessus) ou un bouton d'UI (contour coloré). L'avancement est décidé par le serveur.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TutorielConfig = require(ReplicatedStorage.Shared.TutorielConfig)
local EtatClient = require(script.Parent.EtatClient)

local joueur = Players.LocalPlayer
local playerGui = joueur:WaitForChild("PlayerGui")
local gui = playerGui:WaitForChild("Tutoriel")
local consigne = gui:WaitForChild("Consigne") :: TextLabel
consigne.Visible = false

local COULEUR = Color3.fromRGB(255, 220, 60)

-- Objets créés pour mettre en évidence la cible actuelle (détruits à chaque changement).
local marqueurs: { Instance } = {}
local etapeAffichee = -1

local function effacer()
	for _, marqueur in marqueurs do
		marqueur:Destroy()
	end
	table.clear(marqueurs)
end

-- Partie `nom` de la parcelle du joueur (nil tant qu'elle n'est pas chargée).
local function partieDeMaParcelle(nom: string): BasePart?
	for _, parcelle in CollectionService:GetTagged("Parcelle") do
		if parcelle:GetAttribute("Proprietaire") == joueur.UserId then
			local partie = parcelle:FindFirstChild(nom)
			return if partie and partie:IsA("BasePart") then partie else nil
		end
	end
	return nil
end

-- Met en évidence la cible de l'étape.
local function marquer(cible: { partie: string?, gui: string?, element: string? })
	if cible.partie then
		local partie = partieDeMaParcelle(cible.partie)
		if partie == nil then
			return false
		end
		local contour = Instance.new("Highlight")
		contour.FillTransparency = 0.7
		contour.FillColor = COULEUR
		contour.OutlineColor = COULEUR
		contour.Adornee = partie
		contour.Parent = partie
		local fleche = Instance.new("BillboardGui")
		fleche.Size = UDim2.fromOffset(60, 60)
		fleche.StudsOffset = Vector3.new(0, partie.Size.Y / 2 + 4, 0)
		fleche.AlwaysOnTop = true
		fleche.Adornee = partie
		local texte = Instance.new("TextLabel")
		texte.Size = UDim2.fromScale(1, 1)
		texte.BackgroundTransparency = 1
		texte.Text = "▼"
		texte.TextScaled = true
		texte.TextColor3 = COULEUR
		texte.TextStrokeTransparency = 0
		texte.Parent = fleche
		fleche.Parent = partie
		table.insert(marqueurs, contour)
		table.insert(marqueurs, fleche)
	elseif cible.gui and cible.element then
		local ecran = playerGui:FindFirstChild(cible.gui)
		local element = ecran and ecran:FindFirstChild(cible.element, true)
		if not (element and element:IsA("GuiObject")) then
			warn(`Tutoriel : élément d'UI {cible.gui}.{cible.element} introuvable`)
			return true
		end
		local trait = Instance.new("UIStroke")
		trait.Color = COULEUR
		trait.Thickness = 4
		trait.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		trait.Parent = element
		table.insert(marqueurs, trait)
	end
	return true
end

-- Affiche l'étape `numero` (ou rien si le tutoriel est terminé).
local function afficher(numero: number)
	local etape = TutorielConfig[numero]
	if numero == etapeAffichee and #marqueurs > 0 then
		return
	end
	effacer()
	if etape == nil then
		if etapeAffichee > 0 and etapeAffichee <= #TutorielConfig then
			consigne.Text = "Bravo, tu connais l'essentiel ! Améliore ton aquarium à ton rythme."
			consigne.Visible = true
			task.delay(5, function()
				consigne.Visible = false
			end)
		else
			consigne.Visible = false
		end
		etapeAffichee = numero
		return
	end
	consigne.Text = `{numero}/{#TutorielConfig} · {etape.texte}`
	consigne.Visible = true
	if marquer(etape.cible) then
		etapeAffichee = numero
	end
end

EtatClient.suivre(function(donnees)
	afficher(donnees.tutoriel)
end)

-- Avec le streaming, la parcelle peut arriver après l'état : on réessaie tant que la cible manque.
while true do
	task.wait(1)
	local donnees = EtatClient.donnees
	if donnees and donnees.tutoriel <= #TutorielConfig and #marqueurs == 0 then
		afficher(donnees.tutoriel)
	end
end
