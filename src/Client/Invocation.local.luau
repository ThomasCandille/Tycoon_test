--!strict
-- Invocation côté client : révélation avec suspense (carte StarterGui.Invocation.Revelation, colonne de lumière et
-- éclats sur sa plateforme, à la couleur de la rareté), et messages du serveur envoyés dans la file de messages.
local Debris = game:GetService("Debris")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local AnimauxConfig = require(ReplicatedStorage.Shared.AnimauxConfig)
local AlterationsConfig = require(ReplicatedStorage.Shared.AlterationsConfig)
local Economie = require(ReplicatedStorage.Shared.Economie)
local Format = require(ReplicatedStorage.Shared.Format)
local InvocationConfig = require(ReplicatedStorage.Shared.InvocationConfig)
local Messages = require(script.Parent.Messages)
local Theme = require(script.Parent.Theme)

local joueur = Players.LocalPlayer
local carte = joueur:WaitForChild("PlayerGui"):WaitForChild("Invocation"):WaitForChild("Revelation") :: Frame
local texteRarete = carte:WaitForChild("Rarete") :: TextLabel
local texteNom = carte:WaitForChild("Nom") :: TextLabel
local texteDetail = carte:WaitForChild("Detail") :: TextLabel
local bord = carte:WaitForChild("Bord") :: UIStroke
local taille = carte:WaitForChild("UIScale") :: UIScale
carte.Visible = false

local RAISONS = { argent = "💰 Pas assez de pièces", inventaire = "📦 Inventaire plein" }
local ORDRE = AnimauxConfig.Raretes -- de la plus commune à la plus rare

local numeroRevelation = 0

-- Plateforme d'invocation de sa parcelle (nil tant qu'elle n'est pas chargée).
local function maPlateforme(): BasePart?
	for _, parcelle in CollectionService:GetTagged("Parcelle") do
		if parcelle:GetAttribute("Proprietaire") == joueur.UserId then
			local plateforme = parcelle:FindFirstChild("PlateformeInvocation")
			return if plateforme and plateforme:IsA("BasePart") then plateforme else nil
		end
	end
	return nil
end

-- Colonne de lumière qui monte de la plateforme pendant le suspense ; renvoie la partie (à recolorer à la fin).
local function colonne(plateforme: BasePart): BasePart
	local partie = Instance.new("Part")
	partie.Anchored = true
	partie.CanCollide = false
	partie.CanQuery = false
	partie.CastShadow = false
	partie.Material = Enum.Material.Neon
	partie.Shape = Enum.PartType.Cylinder
	partie.Color = Color3.new(1, 1, 1)
	partie.Transparency = 0.35
	partie.Size = Vector3.new(0.2, 3, 3)
	partie.CFrame = plateforme.CFrame * CFrame.new(0, plateforme.Size.Y / 2, 0) * CFrame.Angles(0, 0, math.rad(90))
	partie.Parent = workspace
	local lumiere = Instance.new("PointLight")
	lumiere.Range = 18
	lumiere.Brightness = 2
	lumiere.Parent = partie
	local hauteur = 40
	TweenService:Create(partie, TweenInfo.new(InvocationConfig.DureeInvocation, Enum.EasingStyle.Quad), {
		Size = Vector3.new(hauteur, 4, 4),
		CFrame = plateforme.CFrame
			* CFrame.new(0, plateforme.Size.Y / 2 + hauteur / 2, 0)
			* CFrame.Angles(0, 0, math.rad(90)),
	}):Play()
	Debris:AddItem(partie, InvocationConfig.DureeInvocation + 2.5)
	return partie
end

-- Éclats à la couleur de la rareté ; plus la rareté est haute, plus ils sont nombreux.
local function eclats(plateforme: BasePart, couleur: Color3, rang: number)
	local attache = Instance.new("Attachment")
	attache.Position = Vector3.new(0, plateforme.Size.Y / 2 + 2, 0)
	attache.Parent = plateforme
	local emetteur = Instance.new("ParticleEmitter")
	emetteur.Color = ColorSequence.new(couleur)
	emetteur.LightEmission = 1
	emetteur.Size = NumberSequence.new(0.5 + rang * 0.15, 0)
	emetteur.Lifetime = NumberRange.new(0.8, 1.6)
	emetteur.Speed = NumberRange.new(12, 18 + rang * 4)
	emetteur.SpreadAngle = Vector2.new(180, 180)
	emetteur.Acceleration = Vector3.new(0, -20, 0)
	emetteur.Enabled = false
	emetteur.Parent = attache
	emetteur:Emit(20 * rang)
	Debris:AddItem(attache, 3)
end

-- Révèle le résultat : 3 s de suspense (couleurs qui défilent), puis la rareté, le nom et l'altération.
local function reveler(resultat: { espece: string, alteration: string? })
	numeroRevelation += 1
	local numero = numeroRevelation
	local config = AnimauxConfig.ParId[resultat.espece]
	local rarete = Theme.Raretes[config.rarete]
	local rang = table.find(ORDRE, config.rarete) or 1
	local plateforme = maPlateforme()
	local lumiere = if plateforme then colonne(plateforme) else nil

	carte.Visible = true
	texteRarete.Text = "Invocation…"
	texteNom.Text = "?"
	texteDetail.Text = ""
	taille.Scale = 0.6
	TweenService:Create(taille, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()

	-- Suspense : les couleurs des raretés défilent de plus en plus lentement.
	local debut = os.clock()
	local i = 0
	while os.clock() - debut < InvocationConfig.DureeInvocation do
		i += 1
		local couleur = Theme.Raretes[ORDRE[i % #ORDRE + 1]].couleur
		bord.Color = couleur
		texteNom.TextColor3 = couleur
		carte.Rotation = (i % 2 == 0 and 1 or -1) * 2
		task.wait(0.06 + (os.clock() - debut) * 0.06)
	end
	carte.Rotation = 0

	-- Révélation.
	bord.Color = rarete.couleur
	texteRarete.Text = rarete.nom
	texteRarete.TextColor3 = rarete.couleur
	texteNom.Text = config.nom
	texteNom.TextColor3 = Color3.new(1, 1, 1)
	local production = Format.abreger(Economie.production(resultat.espece, 1, resultat.alteration))
	if resultat.alteration then
		local multiplicateur = AlterationsConfig.ParId[resultat.alteration].multiplicateur
		texteDetail.Text = `✨ {resultat.alteration} ×{multiplicateur} · {production}/s`
	else
		texteDetail.Text = `⚡ {production}/s`
	end
	taille.Scale = 1.25 + rang * 0.05
	TweenService:Create(taille, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	if lumiere then
		lumiere.Color = rarete.couleur
		local point = lumiere:FindFirstChildOfClass("PointLight")
		if point then
			point.Color = rarete.couleur
			point.Brightness = 2 + rang
		end
		TweenService:Create(lumiere, TweenInfo.new(2), { Transparency = 1 }):Play()
	end
	if plateforme then
		eclats(plateforme, rarete.couleur, rang)
	end

	task.wait(2.5)
	if numero == numeroRevelation then
		carte.Visible = false
	end
end

local remotes = ReplicatedStorage:WaitForChild("Remotes")

local remoteResultat = remotes:WaitForChild("ResultatInvocation") :: RemoteEvent
remoteResultat.OnClientEvent:Connect(function(resultat)
	if resultat.erreur then
		Messages.afficher(RAISONS[resultat.erreur] or "Invocation impossible", "erreur", 2)
		return
	end
	reveler(resultat)
end)

-- Texte d'une récompense reçue (voir Shared/Recompenses, type Gain).
local function texteGain(gain): string
	if gain.type == "production" then
		return `+{Format.abreger(gain.valeur)} au collecteur`
	elseif gain.type == "boost" then
		return `⚡ Boost ×2 pendant {gain.valeur} min`
	elseif gain.type == "animal" then
		local config = AnimauxConfig.ParId[gain.id]
		local suite = if gain.misDeCote then " (mis de côté)" else ""
		return `{config.nom} ({Theme.Raretes[config.rarete].nom}){suite}`
	elseif gain.type == "alteration" then
		return `✨ Objet {gain.id}`
	elseif gain.type == "decoration" then
		return `🐚 Décoration {gain.id}`
	end
	return "?"
end

-- Notifications du serveur.
local remoteNotification = remotes:WaitForChild("Notification") :: RemoteEvent
remoteNotification.OnClientEvent:Connect(function(notification)
	if notification.type == "achat" then
		Messages.afficher(`🛍️ Merci ! {notification.nom}`, "succes", 3)
	elseif notification.type == "recompense" then
		Messages.afficher(`🎁 {texteGain(notification.gain)}`, "succes", 3)
	elseif notification.type == "poisson" then
		Messages.afficher(`🐟 +{Format.abreger(notification.gain)}`, "succes", 1.2)
	elseif notification.type == "horsLigne" then
		local minutes = math.floor(notification.secondes / 60)
		local duree = if minutes >= 60
			then `{minutes // 60} h {minutes % 60} min`
			elseif minutes >= 1 then `{minutes} min`
			else "quelques secondes"
		Messages.afficher(`😴 Absence ({duree}) : +{Format.abreger(notification.gain)}`, "info", 5)
	end
end)
