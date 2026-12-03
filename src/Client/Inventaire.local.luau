--!strict
-- Panneau d'inventaire : liste des animaux (Placer / Retirer) et, pour l'animal sélectionné, monter de niveau,
-- revendre ou acheter une altération (panneau « Alterations », un bouton par altération vendue, nommé par son id).
-- UI dans StarterGui.Inventaire (trouvée par les noms).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AlterationsConfig = require(ReplicatedStorage.Shared.AlterationsConfig)
local AnimauxConfig = require(ReplicatedStorage.Shared.AnimauxConfig)
local Economie = require(ReplicatedStorage.Shared.Economie)
local Format = require(ReplicatedStorage.Shared.Format)
local Profil = require(ReplicatedStorage.Shared.Profil)
local EtatClient = require(script.Parent.EtatClient)

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local remotePlacer = remotes:WaitForChild("Placer") :: RemoteEvent
local remoteRetirer = remotes:WaitForChild("Retirer") :: RemoteEvent
local remoteNiveau = remotes:WaitForChild("MonterNiveau") :: RemoteEvent
local remoteRevendre = remotes:WaitForChild("Revendre") :: RemoteEvent
local remoteAlteration = remotes:WaitForChild("AppliquerAlteration") :: RemoteEvent

local gui = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Inventaire")
local panneau = gui:WaitForChild("Panneau") :: Frame
local liste = panneau:WaitForChild("Liste") :: ScrollingFrame
local modeleLigne = liste:WaitForChild("ModeleLigne") :: Frame
local textePlaces = panneau:WaitForChild("Places") :: TextLabel
local boutonInventaire = gui:WaitForChild("BoutonInventaire") :: TextButton
local boutonFermer = panneau:WaitForChild("BoutonFermer") :: TextButton
local actions = panneau:WaitForChild("Actions") :: Frame
local detail = actions:WaitForChild("Detail") :: TextLabel
local boutonNiveau = actions:WaitForChild("BoutonNiveau") :: TextButton
local boutonVendre = actions:WaitForChild("BoutonVendre") :: TextButton
local boutonAlterer = actions:WaitForChild("BoutonAlterer") :: TextButton
local cadreAlterations = panneau:WaitForChild("Alterations") :: Frame
modeleLigne.Visible = false
actions.Visible = false
cadreAlterations.Visible = false

local COULEUR_LIGNE = modeleLigne.BackgroundColor3
local COULEUR_SELECTION = Color3.fromRGB(60, 95, 140)
local COULEUR_VENDRE = boutonVendre.BackgroundColor3
local COULEUR_CONFIRMER = Color3.fromRGB(200, 70, 70)
local COULEUR_NIVEAU = boutonNiveau.BackgroundColor3
local COULEUR_INDISPONIBLE = Color3.fromRGB(90, 100, 115) -- pas assez d'argent, ou niveau maximum

local selection: string? = nil
local confirmationVente = false -- la revente demande un 2e appui (elle est définitive)
local confirmationAlteration: string? = nil -- remplacer une altération demande un 2e appui

-- Boutons des altérations vendues en boutique (trouvés par leur nom = id de l'altération).
local boutonsAlteration: { [string]: TextButton } = {}
for _, config in AlterationsConfig.Liste do
	if config.rentabilite then
		local bouton = cadreAlterations:FindFirstChild(config.id)
		if bouton and bouton:IsA("TextButton") then
			boutonsAlteration[config.id] = bouton
		else
			warn(`Inventaire.Panneau.Alterations : pas de bouton « {config.id} »`)
		end
	end
end

boutonInventaire.Activated:Connect(function()
	panneau.Visible = not panneau.Visible
end)
boutonFermer.Activated:Connect(function()
	panneau.Visible = false
end)

-- Nom affiché d'un animal : nom, altération, niveau.
local function nomAnimal(animal: Profil.AnimalPossede): string
	local alteration = if animal.alteration then ` · {animal.alteration}` else ""
	return `{AnimauxConfig.ParId[animal.espece].nom}{alteration} · niv {animal.niveau}`
end

-- Met à jour la barre d'actions de l'animal sélectionné (cachée si rien n'est sélectionné).
local function majActions(donnees: Profil.Donnees)
	local animal = if selection then donnees.animaux[selection] else nil
	if selection == nil or animal == nil then
		selection = nil
		actions.Visible = false
		cadreAlterations.Visible = false
		return
	end
	actions.Visible = true
	for alteration, bouton in boutonsAlteration do
		local config = AlterationsConfig.ParId[alteration]
		local prixAlteration = Profil.prixAlteration(donnees, selection, alteration)
		if animal.alteration == alteration then
			bouton.Text = `{alteration} ×{config.multiplicateur} · actuelle`
		elseif confirmationAlteration == alteration then
			bouton.Text = `Remplacer {animal.alteration} ?`
		else
			bouton.Text = `{alteration} ×{config.multiplicateur} · {Format.abreger(prixAlteration or 0)}`
		end
		bouton.BackgroundColor3 = if confirmationAlteration == alteration
			then COULEUR_CONFIRMER
			elseif prixAlteration and donnees.argent >= prixAlteration then COULEUR_NIVEAU
			else COULEUR_INDISPONIBLE
	end
	detail.Text = nomAnimal(animal)
	local prix = Profil.prixNiveau(donnees, selection)
	boutonNiveau.Text = if prix then `Niveau + · {Format.abreger(prix)}` else "Niveau max"
	boutonNiveau.BackgroundColor3 = if prix and donnees.argent >= prix then COULEUR_NIVEAU else COULEUR_INDISPONIBLE
	boutonVendre.Text = if confirmationVente
		then "Confirmer ?"
		else `Vendre · {Format.abreger(Economie.prixRevente(animal.espece, animal.alteration))}`
	boutonVendre.BackgroundColor3 = if confirmationVente then COULEUR_CONFIRMER else COULEUR_VENDRE
end

-- Reconstruit la liste : animaux placés d'abord, puis par production décroissante.
local function majListe(donnees: Profil.Donnees)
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
		local ligne = modeleLigne:Clone()
		ligne.Name = id
		ligne.LayoutOrder = ordre
		ligne.Visible = true
		ligne.BackgroundColor3 = if id == selection then COULEUR_SELECTION else COULEUR_LIGNE
		local nom = ligne:FindFirstChild("Nom") :: TextLabel
		local texteProduction = ligne:FindFirstChild("Production") :: TextLabel
		local bouton = ligne:FindFirstChild("Bouton") :: TextButton
		local zoneSelection = ligne:FindFirstChild("Selection") :: TextButton
		nom.Text = nomAnimal(animal)
		texteProduction.Text = `{Format.abreger(production(id))}/s`
		bouton.Text = if animal.place then "Retirer" else "Placer"
		bouton.Activated:Connect(function()
			if animal.place then
				remoteRetirer:FireServer(id)
			else
				remotePlacer:FireServer(id)
			end
		end)
		zoneSelection.Activated:Connect(function()
			selection = if selection == id then nil else id
			confirmationVente = false
			confirmationAlteration = nil
			majListe(donnees)
		end)
		ligne.Parent = liste
	end
	majActions(donnees)
end

boutonNiveau.Activated:Connect(function()
	if selection then
		remoteNiveau:FireServer(selection)
	end
end)

boutonVendre.Activated:Connect(function()
	local donnees = EtatClient.donnees
	if selection == nil or donnees == nil then
		return
	end
	if not confirmationVente then
		confirmationVente = true
		majActions(donnees)
		task.delay(3, function()
			local actuelles = EtatClient.donnees
			if confirmationVente and actuelles then
				confirmationVente = false
				majActions(actuelles)
			end
		end)
		return
	end
	confirmationVente = false
	remoteRevendre:FireServer(selection)
end)

boutonAlterer.Activated:Connect(function()
	cadreAlterations.Visible = not cadreAlterations.Visible
end)

for alteration, bouton in boutonsAlteration do
	bouton.Activated:Connect(function()
		local donnees = EtatClient.donnees
		local animal = if selection and donnees then donnees.animaux[selection] else nil
		if
			animal == nil
			or donnees == nil
			or Profil.prixAlteration(donnees, selection :: string, alteration) == nil
		then
			return
		end
		-- Remplacer une altération existante demande un 2e appui (GDD).
		if animal.alteration and confirmationAlteration ~= alteration then
			confirmationAlteration = alteration
			majActions(donnees)
			task.delay(3, function()
				local actuelles = EtatClient.donnees
				if confirmationAlteration == alteration and actuelles then
					confirmationAlteration = nil
					majActions(actuelles)
				end
			end)
			return
		end
		confirmationAlteration = nil
		remoteAlteration:FireServer(selection, alteration)
	end)
end

EtatClient.suivre(majListe)
