--!strict
-- HUD : argent, sac, production et cours de la Bourse avec son historique. UI dans StarterGui.HUD (trouvée par les noms).
-- L'argent défile jusqu'à sa nouvelle valeur, et un gain fait s'envoler un « +X » vers le compteur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Format = require(ReplicatedStorage.Shared.Format)
local EtatClient = require(script.Parent.EtatClient)

local joueur = Players.LocalPlayer
local hud = joueur:WaitForChild("PlayerGui"):WaitForChild("HUD")
local cadre = hud:WaitForChild("Cadre")
local argent = cadre:WaitForChild("Argent") :: TextLabel
local sac = cadre:WaitForChild("Sac") :: TextLabel
local production = cadre:WaitForChild("Production") :: TextLabel
local cours = cadre:WaitForChild("Cours") :: TextLabel
local historique = cadre:WaitForChild("Historique") :: TextLabel

local DUREE_DEFILEMENT = 0.6

-- Montant affiché, qui rejoint la vraie valeur en DUREE_DEFILEMENT secondes.
local affiche: number? = nil
local depart, cible, debut = 0, 0, 0

-- « +X » qui part du centre de l'écran et s'envole vers le compteur d'argent.
local function envoler(gain: number)
	local etiquette = Instance.new("TextLabel")
	etiquette.BackgroundTransparency = 1
	etiquette.AnchorPoint = Vector2.new(0.5, 0.5)
	etiquette.Size = UDim2.fromOffset(160, 40)
	etiquette.Position = UDim2.fromScale(0.5, 0.45)
	etiquette.Font = Enum.Font.FredokaOne
	etiquette.TextScaled = true
	etiquette.Text = `+{Format.abreger(gain)}`
	etiquette.TextColor3 = Color3.fromRGB(255, 220, 80)
	etiquette.TextStrokeTransparency = 0
	etiquette.ZIndex = 10
	etiquette.Parent = hud
	local arrivee = argent.AbsolutePosition + argent.AbsoluteSize / 2
	local monte = TweenService:Create(etiquette, TweenInfo.new(0.25, Enum.EasingStyle.Back), {
		Position = UDim2.fromScale(0.5, 0.38),
		Size = UDim2.fromOffset(200, 50),
	})
	monte:Play()
	monte.Completed:Wait()
	local vol = TweenService:Create(etiquette, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Position = UDim2.fromOffset(arrivee.X, arrivee.Y),
		Size = UDim2.fromOffset(80, 20),
		TextTransparency = 0.3,
	})
	vol:Play()
	vol.Completed:Wait()
	etiquette:Destroy()
end

EtatClient.suivre(function(donnees)
	sac.Text = `Sac : {Format.abreger(donnees.sac)}`
	if affiche == nil then
		affiche, cible = donnees.argent, donnees.argent
		argent.Text = Format.abreger(donnees.argent)
		return
	end
	if donnees.argent > cible + 0.5 then
		task.spawn(envoler, donnees.argent - cible)
	end
	depart, cible, debut = affiche :: number, donnees.argent, os.clock()
end)

RunService.RenderStepped:Connect(function()
	if affiche == nil or affiche == cible then
		return
	end
	local t = math.min(1, (os.clock() - debut) / DUREE_DEFILEMENT)
	local lisse = 1 - (1 - t) ^ 3
	affiche = if t >= 1 then cible else depart + (cible - depart) * lisse
	argent.Text = Format.abreger(affiche :: number)
end)

local function majProduction()
	production.Text = `{Format.abreger(joueur:GetAttribute("Production") or 0)}/s`
end
joueur:GetAttributeChangedSignal("Production"):Connect(majProduction)
majProduction()

local function majBourse()
	local valeur = ReplicatedStorage:GetAttribute("CoursBourse")
	cours.Text = if valeur then string.format("Bourse ×%.2f", valeur) else "Bourse"
	local liste = ReplicatedStorage:GetAttribute("HistoriqueBourse")
	-- l'historique commence par le cours actuel, déjà affiché au-dessus
	historique.Text = if typeof(liste) == "string" then string.gsub(liste, "^%S+%s*", "") else ""
end
ReplicatedStorage:GetAttributeChangedSignal("HistoriqueBourse"):Connect(majBourse)
majBourse()
