--!strict
-- Panneau des récompenses : quotidienne, paliers de temps de jeu, animaux mis de côté. UI dans StarterGui.Recompenses
-- (trouvée par les noms). Le bouton d'ouverture affiche « ! » quand quelque chose est à réclamer.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Profil = require(ReplicatedStorage.Shared.Profil)
local Recompenses = require(ReplicatedStorage.Shared.Recompenses)
local RecompensesConfig = require(ReplicatedStorage.Shared.RecompensesConfig)
local EtatClient = require(script.Parent.EtatClient)

local joueur = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local remoteQuotidienne = remotes:WaitForChild("ReclamerQuotidienne") :: RemoteEvent
local remoteTempsDeJeu = remotes:WaitForChild("ReclamerTempsDeJeu") :: RemoteEvent
local remoteEnAttente = remotes:WaitForChild("ReclamerEnAttente") :: RemoteEvent

local gui = joueur:WaitForChild("PlayerGui"):WaitForChild("Recompenses")
local panneau = gui:WaitForChild("Panneau") :: Frame
local boutonOuvrir = gui:WaitForChild("BoutonRecompenses") :: TextButton
local pastille = boutonOuvrir:WaitForChild("Pastille") :: GuiObject
local boutonFermer = panneau:WaitForChild("BoutonFermer") :: TextButton
local liste = panneau:WaitForChild("Liste") :: ScrollingFrame
local modeleLigne = liste:WaitForChild("ModeleLigne") :: Frame
modeleLigne.Visible = false

local COULEUR_BOUTON = (modeleLigne:WaitForChild("Bouton") :: TextButton).BackgroundColor3
local COULEUR_INDISPONIBLE = Color3.fromRGB(90, 100, 115)
local RARETES =
	{ Commun = "Commun", Rare = "Rare", Epique = "Épique", Legendaire = "Légendaire", Mythique = "Mythique" }

boutonOuvrir.Activated:Connect(function()
	panneau.Visible = not panneau.Visible
end)
boutonFermer.Activated:Connect(function()
	panneau.Visible = false
end)

-- Description d'une récompense avant de la réclamer.
local function decrire(recompense: RecompensesConfig.Recompense): string
	local type = recompense.type
	if type == "production" then
		return `{recompense.minutes} min de production`
	elseif type == "boost" then
		return `Boost ×2 pendant {recompense.minutes} min`
	elseif type == "animal" then
		return `Un animal {RARETES[recompense.rarete :: string] or "?"}`
	elseif type == "invocation" then
		return "Une invocation gratuite"
	elseif type == "alteration" then
		return `Objet d'altération {recompense.alteration}`
	elseif type == "decoration" then
		return "Une décoration du meilleur palier"
	end
	return "?"
end

-- Durée lisible en m:ss.
local function mmss(secondes: number): string
	local s = math.max(0, math.floor(secondes))
	return string.format("%d:%02d", s // 60, s % 60)
end

-- Ajoute une ligne ; `action` nil = bouton grisé.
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

local derniereSignature = ""

-- Reconstruit la liste (seulement si quelque chose a changé, pour ne pas recréer les boutons chaque seconde).
local function maj()
	local donnees: Profil.Donnees? = EtatClient.donnees
	if donnees == nil then
		return
	end
	local maintenant = workspace:GetServerTimeNow()
	local jourActuel = Recompenses.jour(maintenant)
	local memeJour = donnees.tempsJeuJour == jourActuel
	local secondes = if memeJour then joueur:GetAttribute("TempsDeJeu") or donnees.tempsJeuSecondes else 0
	local quotidienne = Recompenses.quotidienneDisponible(donnees, maintenant)

	-- Signature : ce qui change l'affichage.
	local signature = `{donnees.quotidienIndex}|{quotidienne}|{secondes // 1}|{#donnees.animauxEnAttente}`
	for cle in donnees.tempsJeuReclames do
		signature ..= `|{cle}`
	end
	if signature == derniereSignature then
		return
	end
	derniereSignature = signature

	for _, enfant in liste:GetChildren() do
		if enfant:IsA("Frame") and enfant ~= modeleLigne then
			enfant:Destroy()
		end
	end
	local aReclamer = false

	-- Quotidienne : la prochaine à recevoir.
	local recompense, cycle, jour = Recompenses.quotidienne(donnees.quotidienIndex + 1)
	ligne(
		1,
		`Jour {jour}/7 · cycle {cycle}`,
		decrire(recompense),
		if quotidienne then "Réclamer" else "Demain",
		if quotidienne
			then function()
				remoteQuotidienne:FireServer()
			end
			else nil
	)
	aReclamer = aReclamer or quotidienne

	-- Paliers de temps de jeu.
	for numero, palier in RecompensesConfig.TempsDeJeu do
		local reclame = memeJour and donnees.tempsJeuReclames[tostring(palier.minutes)] == true
		local atteint = secondes >= palier.minutes * 60
		local info = if reclame
			then "réclamé"
			else `{decrire(palier.recompense)} · {mmss(math.min(secondes, palier.minutes * 60))}/{palier.minutes}:00`
		ligne(
			1 + numero,
			`Temps de jeu : {palier.minutes} min`,
			info,
			if reclame then "✓" elseif atteint then "Réclamer" else "…",
			if atteint and not reclame
				then function()
					remoteTempsDeJeu:FireServer(palier.minutes)
				end
				else nil
		)
		aReclamer = aReclamer or (atteint and not reclame)
	end

	-- Animaux mis de côté.
	local enAttente = #donnees.animauxEnAttente
	if enAttente > 0 then
		ligne(
			0,
			`{enAttente} animal(aux) mis de côté`,
			"Inventaire plein : fais de la place",
			"Récupérer",
			function()
				remoteEnAttente:FireServer()
			end
		)
		aReclamer = true
	end

	pastille.Visible = aReclamer
end

EtatClient.Change:Connect(maj)
while true do
	maj()
	task.wait(1)
end
