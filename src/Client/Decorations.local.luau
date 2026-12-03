--!strict
-- Panneau des décorations : celles possédées (Poser / Retirer), puis le catalogue à acheter, palier par palier.
-- UI dans StarterGui.Decorations (trouvée par les noms).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bonus = require(ReplicatedStorage.Shared.Bonus)
local DecorationsConfig = require(ReplicatedStorage.Shared.DecorationsConfig)
local Format = require(ReplicatedStorage.Shared.Format)
local Profil = require(ReplicatedStorage.Shared.Profil)
local EtatClient = require(script.Parent.EtatClient)

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local remoteAcheter = remotes:WaitForChild("AcheterDecoration") :: RemoteEvent
local remotePlacer = remotes:WaitForChild("PlacerDecoration") :: RemoteEvent
local remoteRetirer = remotes:WaitForChild("RetirerDecoration") :: RemoteEvent

local gui = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Decorations")
local panneau = gui:WaitForChild("Panneau") :: Frame
local boutonOuvrir = gui:WaitForChild("BoutonDecorations") :: TextButton
local boutonFermer = panneau:WaitForChild("BoutonFermer") :: TextButton
local pastille = boutonOuvrir:WaitForChild("Pastille") :: GuiObject
local resume = panneau:WaitForChild("Resume") :: TextLabel
local liste = panneau:WaitForChild("Liste") :: ScrollingFrame
local modeleLigne = liste:WaitForChild("ModeleLigne") :: Frame
modeleLigne.Visible = false

local COULEUR_BOUTON = (modeleLigne:WaitForChild("Bouton") :: TextButton).BackgroundColor3
local COULEUR_INDISPONIBLE = Color3.fromRGB(90, 100, 115)

boutonOuvrir.Activated:Connect(function()
	panneau.Visible = not panneau.Visible
end)
boutonFermer.Activated:Connect(function()
	panneau.Visible = false
end)

-- Bonus d'une décoration, en texte (« +2 % »).
local function texteBonus(config: DecorationsConfig.Decoration): string
	return `+{math.round(DecorationsConfig.bonus(config) * 100)} %`
end

-- Ajoute une ligne à la liste ; `action` nil = bouton grisé et inactif.
local function ligne(ordre: number, nom: string, info: string, texteBouton: string, action: (() -> ())?)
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
	bouton.BackgroundColor3 = if action then COULEUR_BOUTON else COULEUR_INDISPONIBLE
	if action then
		bouton.Activated:Connect(action)
	end
	nouvelle.Parent = liste
end

EtatClient.suivre(function(donnees)
	for _, enfant in liste:GetChildren() do
		if enfant:IsA("Frame") and enfant ~= modeleLigne then
			enfant:Destroy()
		end
	end

	local posees = 0
	local ids = {}
	for id, decoration in donnees.decorations do
		table.insert(ids, id)
		if decoration.case then
			posees += 1
		end
	end
	local cases = Profil.casesDecorations(donnees)
	resume.Text = `Cases : {posees}/{cases} · Bonus +{math.round(Bonus.decorations(donnees) * 100)} %`

	-- Décorations possédées : posées d'abord, puis par palier décroissant.
	table.sort(ids, function(a, b)
		local da, db = donnees.decorations[a], donnees.decorations[b]
		if (da.case ~= nil) ~= (db.case ~= nil) then
			return da.case ~= nil
		end
		-- les décorations Robux (sans palier) en premier
		return (DecorationsConfig.ParId[da.type].palier or 99) > (DecorationsConfig.ParId[db.type].palier or 99)
	end)
	local ordre = 0
	for _, id in ids do
		local decoration = donnees.decorations[id]
		local config = DecorationsConfig.ParId[decoration.type]
		ordre += 1
		if decoration.case then
			ligne(ordre, config.nom, `{texteBonus(config)} · posée`, "Retirer", function()
				remoteRetirer:FireServer(id)
			end)
		else
			ligne(
				ordre,
				config.nom,
				`{texteBonus(config)} · inventaire`,
				"Poser",
				if posees < cases
					then function()
						remotePlacer:FireServer(id)
					end
					else nil
			)
		end
	end

	local achatPossible = false
	-- Catalogue.
	for _, config in DecorationsConfig.Liste do
		if config.palier == nil then
			continue -- décoration Robux : vendue dans la Boutique
		end
		ordre += 1
		local prix = Profil.prixDecoration(donnees, config.id)
		local palier = DecorationsConfig.Paliers[config.palier :: number]
		if prix == nil then
			ligne(ordre, config.nom, `{texteBonus(config)} · plateforme {palier.plateforme}`, "Verrouillé")
		else
			achatPossible = achatPossible or donnees.argent >= prix
			ligne(
				ordre,
				config.nom,
				`{texteBonus(config)} · à acheter`,
				Format.abreger(prix),
				if donnees.argent >= prix
					then function()
						remoteAcheter:FireServer(config.id)
					end
					else nil
			)
		end
	end
	pastille.Visible = achatPossible
end)
