--!strict
-- Événements côté client : bandeau (préavis, temps restant, charges d'étoile), poissons et étoiles affichés autour de
-- la plateforme centrale (positions calculées comme le serveur), prise au contact, et annonce des pics de la Bourse.
-- UI dans StarterGui.Evenements (Bandeau, Annonce, SonAnnonce) ; effet « EffetAnnonce » (ParticleEmitter) facultatif
-- dans la PlateformeCentrale.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BourseConfig = require(ReplicatedStorage.Shared.BourseConfig)
local Evenements = require(ReplicatedStorage.Shared.Evenements)
local EvenementsConfig = require(ReplicatedStorage.Shared.EvenementsConfig)
local EtatClient = require(script.Parent.EtatClient)

local joueur = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local remotePoisson = remotes:WaitForChild("AttraperPoisson") :: RemoteEvent
local remoteEtoile = remotes:WaitForChild("RamasserEtoile") :: RemoteEvent

local gui = joueur:WaitForChild("PlayerGui"):WaitForChild("Evenements")
local bandeau = gui:WaitForChild("Bandeau") :: TextLabel
local annonce = gui:WaitForChild("Annonce") :: TextLabel
local sonAnnonce = gui:FindFirstChild("SonAnnonce")
bandeau.Visible = false
annonce.Visible = false

local NOMS = { Banc = "Banc de poissons", Etoiles = "Étoiles filantes" }
local COULEURS = { Banc = Color3.fromRGB(255, 140, 50), Etoiles = Color3.fromRGB(255, 230, 80) }

-- `pris` : confirmé par le serveur ; `envoi` : heure de la dernière demande (on redemande tant qu'on est à portée,
-- car le serveur peut voir le joueur un peu en retard).
type Objet = { partie: BasePart, pris: boolean, envoi: number }
local objets: { Objet } = {}
local dossier: Folder? = nil
local debutAffiche = -1
local prises = 0

-- Durée lisible en m:ss.
local function mmss(secondes: number): string
	local s = math.max(0, math.ceil(secondes))
	return string.format("%d:%02d", s // 60, s % 60)
end

-- Centre du dessus de la plateforme centrale (nil tant qu'elle n'est pas chargée, avec le streaming).
local function centre(): Vector3?
	local plateforme = workspace:FindFirstChild("PlateformeCentrale")
	if plateforme and plateforme:IsA("BasePart") then
		return plateforme.Position + Vector3.new(0, plateforme.Size.Y / 2, 0)
	end
	return nil
end

-- Supprime les objets de l'événement affiché.
local function vider()
	if dossier then
		dossier:Destroy()
	end
	dossier = nil
	table.clear(objets)
	debutAffiche = -1
	prises = 0
end

-- Crée les objets (provisoires) de l'événement `type`, côté client seulement.
local function creer(type: string, debut: number)
	vider()
	local nouveau = Instance.new("Folder")
	nouveau.Name = "ObjetsEvenement"
	local nombre = if type == "Banc" then EvenementsConfig.Banc.nombre else EvenementsConfig.Etoiles.nombre
	for i = 1, nombre do
		local partie = Instance.new("Part")
		partie.Name = `{type}{i}`
		partie.Anchored = true
		partie.CanCollide = false
		partie.CanQuery = false
		partie.Color = COULEURS[type]
		if type == "Banc" then
			partie.Size = Vector3.new(1.2, 1.4, 2.4)
			partie.Material = Enum.Material.SmoothPlastic
		else
			partie.Size = Vector3.new(1.4, 1.4, 1.4)
			partie.Material = Enum.Material.Neon
			local lumiere = Instance.new("PointLight")
			lumiere.Color = COULEURS.Etoiles
			lumiere.Range = 8
			lumiere.Parent = partie
		end
		partie.Parent = nouveau
		table.insert(objets, { partie = partie, pris = false, envoi = 0 })
	end
	nouveau.Parent = workspace
	dossier = nouveau
	debutAffiche = debut
end

-- Annonce un pic de la Bourse à tout le serveur (bandeau en haut, son, effet sur la plateforme centrale).
local function annoncerPic(cours: number)
	annonce.Text = string.format("La Bourse s'envole : ×%.2f !", cours)
	annonce.Visible = true
	if sonAnnonce and sonAnnonce:IsA("Sound") and sonAnnonce.SoundId ~= "" then
		sonAnnonce:Play()
	end
	local plateforme = workspace:FindFirstChild("PlateformeCentrale")
	local effet = plateforme and plateforme:FindFirstChild("EffetAnnonce", true)
	if effet and effet:IsA("ParticleEmitter") then
		effet:Emit(40)
	end
	task.delay(5, function()
		annonce.Visible = false
	end)
end

local coursPrecedent = ReplicatedStorage:GetAttribute("CoursBourse")
ReplicatedStorage:GetAttributeChangedSignal("CoursBourse"):Connect(function()
	local cours = ReplicatedStorage:GetAttribute("CoursBourse")
	if typeof(cours) == "number" then
		local avant = if typeof(coursPrecedent) == "number" then coursPrecedent else 0
		if cours >= BourseConfig.SeuilAnnonce and avant < BourseConfig.SeuilAnnonce then
			annoncerPic(cours)
		end
		coursPrecedent = cours
	end
end)

RunService.Heartbeat:Connect(function()
	local maintenant = workspace:GetServerTimeNow()
	local etat = Evenements.etat(maintenant)
	local origine = centre()

	-- Bandeau.
	if etat.phase == "preavis" then
		bandeau.Text = `{NOMS[etat.type]} dans {mmss(etat.debut - maintenant)} : plateforme centrale !`
		bandeau.Visible = true
	elseif etat.phase == "actif" then
		local unite = if etat.type == "Banc" then "poissons" else "étoiles"
		bandeau.Text = `{NOMS[etat.type]} · {mmss(etat.fin - maintenant)} · {prises}/{#objets} {unite}`
		bandeau.Visible = true
	else
		local charges = if EtatClient.donnees then EtatClient.donnees.chargesEtoiles else 0
		bandeau.Text = `★ {charges} charge(s) d'étoile pour tes invocations`
		bandeau.Visible = charges > 0
	end

	-- Objets de l'événement.
	if etat.phase ~= "actif" or origine == nil then
		if dossier then
			vider()
		end
		return
	end
	if debutAffiche ~= etat.debut then
		creer(etat.type, etat.debut)
	end
	local personnage = joueur.Character
	local racine = personnage and personnage:FindFirstChild("HumanoidRootPart")
	for i, objet in objets do
		if not objet.pris then
			local x, y, z
			if etat.type == "Banc" then
				x, y, z = Evenements.positionPoisson(i, maintenant, etat.debut)
				local x2, y2, z2 = Evenements.positionPoisson(i, maintenant + 0.1, etat.debut)
				objet.partie.CFrame = CFrame.lookAt(origine + Vector3.new(x, y, z), origine + Vector3.new(x2, y2, z2))
			else
				x, y, z = Evenements.positionEtoile(i, etat.debut)
				local chute = math.max(0, 1.5 - (maintenant - etat.debut)) * 30 -- tombe pendant 1,5 s
				objet.partie.CFrame = CFrame.new(origine + Vector3.new(x, y + chute, z))
					* CFrame.Angles(0, maintenant * 2, math.rad(45))
			end
			if
				racine
				and racine:IsA("BasePart")
				and (racine.Position - objet.partie.Position).Magnitude <= EvenementsConfig.DistancePrise
				and os.clock() - objet.envoi > 0.5
			then
				objet.envoi = os.clock()
				if etat.type == "Banc" then
					remotePoisson:FireServer(i)
				else
					remoteEtoile:FireServer(i)
				end
			end
		end
	end
end)

-- Prise confirmée par le serveur : l'objet disparaît.
local remoteNotification = remotes:WaitForChild("Notification") :: RemoteEvent
remoteNotification.OnClientEvent:Connect(function(notification)
	if notification.type ~= "poisson" and notification.type ~= "etoile" then
		return
	end
	local objet = objets[notification.objet]
	if objet and not objet.pris then
		objet.pris = true
		objet.partie.Transparency = 1
		prises += 1
	end
end)
