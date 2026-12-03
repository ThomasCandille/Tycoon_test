--!strict
-- Panneau d'inventaire : liste des animaux, avec Placer / Retirer. UI dans StarterGui.Inventaire (trouvée par les noms).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AlterationsConfig = require(ReplicatedStorage.Shared.AlterationsConfig)
local AnimauxConfig = require(ReplicatedStorage.Shared.AnimauxConfig)
local Economie = require(ReplicatedStorage.Shared.Economie)
local Format = require(ReplicatedStorage.Shared.Format)
local EtatClient = require(script.Parent.EtatClient)

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local remotePlacer = remotes:WaitForChild("Placer") :: RemoteEvent
local remoteRetirer = remotes:WaitForChild("Retirer") :: RemoteEvent

local gui = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Inventaire")
local panneau = gui:WaitForChild("Panneau") :: Frame
local liste = panneau:WaitForChild("Liste") :: ScrollingFrame
local modeleLigne = liste:WaitForChild("ModeleLigne") :: Frame
local textePlaces = panneau:WaitForChild("Places") :: TextLabel
local boutonInventaire = gui:WaitForChild("BoutonInventaire") :: TextButton
local boutonFermer = panneau:WaitForChild("BoutonFermer") :: TextButton
modeleLigne.Visible = false

boutonInventaire.Activated:Connect(function()
	panneau.Visible = not panneau.Visible
end)
boutonFermer.Activated:Connect(function()
	panneau.Visible = false
end)

-- Reconstruit la liste : animaux placés d'abord, puis par production décroissante.
EtatClient.suivre(function(donnees)
	for _, ligne in liste:GetChildren() do
		if ligne:IsA("Frame") and ligne ~= modeleLigne then
			ligne:Destroy()
		end
	end

	local ids = {}
	local places = 0
	for id, animal in donnees.animaux do
		table.insert(ids, id)
		if animal.place then
			places += 1
		end
	end
	local function production(id: string): number
		local a = donnees.animaux[id]
		return Economie.production(a.espece, a.niveau, a.alteration)
	end
	table.sort(ids, function(a, b)
		local pa, pb = donnees.animaux[a].place ~= nil, donnees.animaux[b].place ~= nil
		if pa ~= pb then
			return pa
		end
		return production(a) > production(b)
	end)
	textePlaces.Text = `Aquarium : {places}/{donnees.places} places · {#ids} animaux`

	for ordre, id in ids do
		local animal = donnees.animaux[id]
		local config = AnimauxConfig.ParId[animal.espece]
		local ligne = modeleLigne:Clone()
		ligne.Name = id
		ligne.LayoutOrder = ordre
		ligne.Visible = true
		local alteration = if animal.alteration and AlterationsConfig.ParId[animal.alteration]
			then ` · {animal.alteration}`
			else ""
		local nom = ligne:FindFirstChild("Nom") :: TextLabel
		local texteProduction = ligne:FindFirstChild("Production") :: TextLabel
		nom.Text = `{config.nom}{alteration} · niv {animal.niveau}`
		texteProduction.Text = `{Format.abreger(production(id))}/s`
		local bouton = ligne:FindFirstChild("Bouton") :: TextButton
		bouton.Text = if animal.place then "Retirer" else "Placer"
		bouton.Activated:Connect(function()
			if animal.place then
				remoteRetirer:FireServer(id)
			else
				remotePlacer:FireServer(id)
			end
		end)
		ligne.Parent = liste
	end
end)
