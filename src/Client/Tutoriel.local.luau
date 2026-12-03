--!strict
-- Tutoriel : consigne courte (StarterGui.Tutoriel.Consigne) et guidage vers la cible de l'étape :
-- - partie de sa parcelle : contour, flèche qui rebondit au-dessus, faisceau depuis le joueur, et flèche au bord de
--   l'écran (FlecheEcran) quand la cible est hors champ ;
-- - bouton d'UI : contour et flèche à côté (FlecheUI) ; une fois le panneau ouvert, l'élément à utiliser dedans ;
-- - s'il manque des pièces pour l'étape, guidage d'abord vers le collecteur puis le comptoir.
-- L'avancement est décidé par le serveur.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AquariumConfig = require(ReplicatedStorage.Shared.AquariumConfig)
local Format = require(ReplicatedStorage.Shared.Format)
local InvocationConfig = require(ReplicatedStorage.Shared.InvocationConfig)
local Profil = require(ReplicatedStorage.Shared.Profil)
local TutorielConfig = require(ReplicatedStorage.Shared.TutorielConfig)
local EtatClient = require(script.Parent.EtatClient)
local Theme = require(script.Parent.Theme)

local joueur = Players.LocalPlayer
local playerGui = joueur:WaitForChild("PlayerGui")
local gui = playerGui:WaitForChild("Tutoriel")
local consigne = gui:WaitForChild("Consigne") :: TextLabel
local flecheEcran = gui:WaitForChild("FlecheEcran") :: GuiObject
local flecheUI = gui:WaitForChild("FlecheUI") :: GuiObject
consigne.Visible = false
flecheEcran.Visible = false
flecheUI.Visible = false

type Cible = { partie: BasePart?, element: GuiObject?, cle: string }

local marqueurs: { Instance } = {}
local cibleActuelle: Cible? = nil
local termineAffiche = false

local function effacer()
	for _, marqueur in marqueurs do
		marqueur:Destroy()
	end
	table.clear(marqueurs)
	cibleActuelle = nil
	flecheEcran.Visible = false
	flecheUI.Visible = false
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

-- Suit un chemin de noms depuis `racine`.
local function suivre(racine: Instance?, chemin: { string }): Instance?
	local courant = racine
	for _, nom in chemin do
		courant = courant and courant:FindFirstChild(nom)
	end
	return courant
end

-- Élément d'UI à montrer pour une cible « gui » : dans le panneau s'il est ouvert, sinon le bouton qui l'ouvre.
local function elementUI(cible): GuiObject?
	local ecran = playerGui:FindFirstChild(cible.gui)
	local panneau = ecran and ecran:FindFirstChild("Panneau")
	if cible.interieur and panneau and panneau:IsA("GuiObject") and panneau.Visible then
		local trouve = suivre(ecran, cible.interieur.chemin)
		if trouve and cible.interieur.texte then
			-- premier bouton visible de la liste portant ce texte
			for _, ligne in trouve:GetChildren() do
				local bouton = ligne:IsA("Frame") and ligne.Visible and ligne:FindFirstChild("Bouton")
				if bouton and bouton:IsA("TextButton") and bouton.Text == cible.interieur.texte then
					return bouton
				end
			end
			return nil
		end
		return if trouve and trouve:IsA("GuiObject") then trouve else nil
	end
	local bouton = ecran and ecran:FindFirstChild(cible.element, true)
	return if bouton and bouton:IsA("GuiObject") then bouton else nil
end

-- Pièces manquantes pour l'étape (0 si rien ne manque).
local function manque(donnees: Profil.Donnees, prix: string?): number
	local montant = if prix == "invocation"
		then InvocationConfig.Plateformes[donnees.plateforme].prixTirage
		elseif prix == "place" then AquariumConfig.PrixPlaces[donnees.places + 1] or 0
		else 0
	return math.max(0, montant - donnees.argent)
end

-- Décide de la consigne et de la cible de l'étape en cours.
local function choisir(donnees: Profil.Donnees): (string?, Cible?)
	local etape = TutorielConfig[donnees.tutoriel]
	if etape == nil then
		return nil, nil
	end
	local manquant = manque(donnees, etape.prix)
	if manquant > 0 then
		-- pas assez de pièces : collecter puis vendre d'abord
		local nom = if donnees.sac > 0 then "PointDeVente" else "Collecteur"
		local partie = partieDeMaParcelle(nom)
		local texte =
			`Il manque {Format.abreger(manquant)} 💰 : {if donnees.sac > 0 then "vends !" else "collecte !"}`
		return texte, if partie then { partie = partie, cle = nom } else nil
	end
	if etape.cible.partie then
		local partie = partieDeMaParcelle(etape.cible.partie)
		return etape.texte, if partie then { partie = partie, cle = etape.cible.partie } else nil
	end
	local element = elementUI(etape.cible)
	return etape.texte, if element then { element = element, cle = element:GetFullName() } else nil
end

-- Pose les marqueurs d'une nouvelle cible.
local function marquer(cible: Cible)
	effacer()
	cibleActuelle = cible
	local partie = cible.partie
	if partie then
		local contour = Instance.new("Highlight")
		contour.FillTransparency = 0.75
		contour.FillColor = Theme.Guide
		contour.OutlineColor = Theme.Guide
		contour.Adornee = partie
		contour.Parent = partie
		table.insert(marqueurs, contour)

		-- même flèche dessinée que FlecheEcran, tournée vers le bas
		local fleche = Instance.new("BillboardGui")
		fleche.Name = "FlecheTutoriel"
		fleche.Size = UDim2.fromOffset(70, 70)
		fleche.StudsOffset = Vector3.new(0, partie.Size.Y / 2 + 5, 0)
		fleche.ClipsDescendants = false -- sinon les formes tournées de la flèche ne s'affichent pas
		fleche.Adornee = partie
		local dessin = flecheEcran:Clone()
		dessin.Position = UDim2.fromScale(0.5, 0.5)
		dessin.Size = UDim2.fromScale(1, 1)
		dessin.Rotation = 90
		dessin.Visible = true
		dessin.Parent = fleche
		fleche.Parent = partie
		table.insert(marqueurs, fleche)

		-- Faisceau du joueur vers la cible.
		local arrivee = Instance.new("Attachment")
		arrivee.Position = Vector3.new(0, partie.Size.Y / 2 + 0.5, 0)
		arrivee.Parent = partie
		table.insert(marqueurs, arrivee)
		local racine = joueur.Character and joueur.Character:FindFirstChild("HumanoidRootPart")
		if racine then
			local depart = Instance.new("Attachment")
			depart.Position = Vector3.new(0, -2.5, 0)
			depart.Parent = racine
			table.insert(marqueurs, depart)
			local faisceau = Instance.new("Beam")
			faisceau.Attachment0 = depart
			faisceau.Attachment1 = arrivee
			faisceau.Color = ColorSequence.new(Theme.Guide)
			faisceau.Width0 = 0.6
			faisceau.Width1 = 0.6
			faisceau.FaceCamera = true
			faisceau.LightEmission = 1
			faisceau.Transparency = NumberSequence.new(0.2, 0.5)
			faisceau.Parent = partie
			table.insert(marqueurs, faisceau)
		end
	elseif cible.element then
		local trait = Instance.new("UIStroke")
		trait.Color = Theme.Guide
		trait.Thickness = 4
		trait.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		trait.Parent = cible.element
		table.insert(marqueurs, trait)
	end
end

-- Toutes les 0,2 s : consigne et cible (elles changent avec l'état et quand un panneau s'ouvre).
task.spawn(function()
	while true do
		local donnees = EtatClient.donnees
		if donnees then
			local texte, cible = choisir(donnees)
			if texte == nil then
				if not termineAffiche and cibleActuelle then
					consigne.Text = "🎉 Bravo !"
					task.delay(3, function()
						consigne.Visible = false
					end)
				else
					consigne.Visible = false
				end
				termineAffiche = true
				effacer()
			else
				consigne.Text = texte
				consigne.Visible = true
				if cible == nil then
					effacer()
				elseif
					cibleActuelle == nil
					or cibleActuelle.cle ~= cible.cle
					or cible.element ~= cibleActuelle.element
				then
					marquer(cible)
				end
			end
		end
		task.wait(0.2)
	end
end)

-- Chaque image : flèches à l'écran (bord de l'écran pour une partie hors champ, à côté d'un bouton d'UI).
RunService.RenderStepped:Connect(function()
	local cible = cibleActuelle
	local camera = workspace.CurrentCamera
	local rebond = math.sin(os.clock() * 6) * 6
	flecheEcran.Visible = false
	flecheUI.Visible = false
	if cible == nil then
		return
	end
	local taille = camera.ViewportSize
	if cible.partie then
		local point, devant = camera:WorldToViewportPoint(cible.partie.Position)
		local dansEcran = devant and point.X > 0 and point.X < taille.X and point.Y > 0 and point.Y < taille.Y
		if dansEcran then
			return
		end
		-- direction depuis le centre de l'écran (inversée si la cible est derrière la caméra)
		local centre = taille / 2
		local direction = Vector2.new(point.X, point.Y) - centre
		if not devant then
			-- cible derrière : flèche sur le côté où il faut se tourner
			local relatif = camera.CFrame:PointToObjectSpace(cible.partie.Position)
			direction = Vector2.new(if relatif.X >= 0 then 1 else -1, 0)
		end
		if direction.Magnitude < 1e-3 then
			return
		end
		direction = direction.Unit
		-- zone autorisée : loin des bords, au-dessus de la consigne et des contrôles tactiles
		local haut, bas, cote = 100, taille.Y - 170, 180 -- cote : au-delà des colonnes de boutons
		local milieu = Vector2.new(centre.X, (haut + bas) / 2)
		local echelleX = (centre.X - cote) / math.max(math.abs(direction.X), 1e-3)
		local echelleY = ((bas - haut) / 2) / math.max(math.abs(direction.Y), 1e-3)
		local position = milieu + direction * math.min(echelleX, echelleY)
		flecheEcran.Position = UDim2.fromOffset(position.X, position.Y)
		flecheEcran.Rotation = math.deg(math.atan2(direction.Y, direction.X))
		flecheEcran.Visible = true
	elseif cible.element and cible.element.Parent then
		local element = cible.element
		local haut = element.AbsolutePosition
		local dims = element.AbsoluteSize
		local aDroite = haut.X + dims.X / 2 > taille.X / 2 -- bouton à droite : flèche à sa gauche, vers la droite
		local y = haut.Y + dims.Y / 2
		if aDroite then
			flecheUI.Position = UDim2.fromOffset(haut.X - 34 + rebond, y)
			flecheUI.Rotation = 0
		else
			flecheUI.Position = UDim2.fromOffset(haut.X + dims.X + 34 - rebond, y)
			flecheUI.Rotation = 180
		end
		flecheUI.Visible = element.Visible
	end
end)

-- Flèche au-dessus de la cible : rebond.
RunService.Heartbeat:Connect(function()
	for _, marqueur in marqueurs do
		if marqueur:IsA("BillboardGui") then
			marqueur.ExtentsOffset = Vector3.new(0, math.abs(math.sin(os.clock() * 4)) * 1.5, 0)
		end
	end
end)
