--!strict
-- Comportements communs de l'UI :
-- - un seul panneau (« Panneau » d'un ScreenGui de la liste) ouvert à la fois ;
-- - ouverture des panneaux en « pop » ;
-- - boutons qui s'enfoncent à l'appui et grossissent au survol.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local PANNEAUX = { "Inventaire", "Ameliorations", "Boutique", "Decorations", "Recompenses" }

local OUVERTURE = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local APPUI = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- UIScale de l'objet (créé au besoin).
local function echelle(objet: GuiObject): UIScale
	local existante = objet:FindFirstChildOfClass("UIScale")
	if existante then
		return existante
	end
	local nouvelle = Instance.new("UIScale")
	nouvelle.Parent = objet
	return nouvelle
end

-- Panneaux exclusifs.
local panneaux: { GuiObject } = {}
for _, nom in PANNEAUX do
	task.spawn(function()
		local ecran = playerGui:WaitForChild(nom, 30)
		local panneau = ecran and ecran:WaitForChild("Panneau", 10)
		if not (panneau and panneau:IsA("GuiObject")) then
			warn(`Interface : pas de panneau {nom}.Panneau`)
			return
		end
		table.insert(panneaux, panneau)
		local taille = echelle(panneau)
		panneau:GetPropertyChangedSignal("Visible"):Connect(function()
			if not panneau.Visible then
				return
			end
			for _, autre in panneaux do
				if autre ~= panneau then
					autre.Visible = false
				end
			end
			taille.Scale = 0.85
			TweenService:Create(taille, OUVERTURE, { Scale = 1 }):Play()
		end)
	end)
end

-- Retour visuel des boutons.
local animes: { [GuiButton]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function animerBouton(bouton: GuiButton)
	if animes[bouton] then
		return
	end
	animes[bouton] = true
	local taille = echelle(bouton)
	local function vers(valeur: number)
		TweenService:Create(taille, APPUI, { Scale = valeur }):Play()
	end
	bouton.MouseEnter:Connect(function()
		vers(1.05)
	end)
	bouton.MouseLeave:Connect(function()
		vers(1)
	end)
	bouton.MouseButton1Down:Connect(function()
		vers(0.92)
	end)
	bouton.MouseButton1Up:Connect(function()
		vers(1)
	end)
end

for _, objet in playerGui:GetDescendants() do
	if objet:IsA("GuiButton") then
		animerBouton(objet)
	end
end
playerGui.DescendantAdded:Connect(function(objet)
	if objet:IsA("GuiButton") then
		animerBouton(objet)
	end
end)
