--!strict
-- Variantes de crevette + application des « sélecteurs » (attributs du modèle).
--
-- Sélecteurs (attributs sur le Model tagué "Crevette") :
--   Apparence  (string) : nom de variante -> texture de palette
--   Effets     (string) : nom de variante, ou "Auto" (= Apparence)
--   Son        (string) : nom de variante, "Auto" (= Apparence) ou "Aucun"
--   EtincellesActives / EclatActif / LueurActive / AmbianceActive / Flottement (bool)
--   Volume     (number 0-1)
-- Noms valides : Normale, Cosmique, Radioactive, Lunaire, Foret, Doree
--
-- Utilisé par Server/Crevettes.server.luau (en jeu) et peut être appelé en édition.

local CollectionService = game:GetService("CollectionService")

local CrevetteVariantes = {}

local ETINCELLE = "rbxasset://textures/particles/sparkles_main.dds"
local FUMEE = "rbxasset://textures/particles/smoke_main.dds"

export type Emetteur = {
	Texture: string,
	Couleurs: { Color3 },
	Debit: number, -- particules / seconde (0 = rafale seulement)
	Quantite: number?, -- nombre de particules par rafale (Eclat)
	Taille: { number }, -- début, pic, fin
	Vie: { number }, -- min, max
	Vitesse: { number }, -- min, max
	Acceleration: Vector3,
	Transparence: { number }, -- début, fin
	Emission: number, -- LightEmission
	Luminosite: number,
	Freinage: number?,
}

export type Variante = {
	Palette: string,
	Son: string,
	Lueur: { Couleur: Color3, Luminosite: number, Portee: number },
	Etincelles: Emetteur,
	Eclat: Emetteur,
	Ambiance: Emetteur?,
}

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local function etincelles(c: { Color3 }, debit: number, taille: number, vie: { number }, vitesse: { number }, acc: Vector3): Emetteur
	return {
		Texture = ETINCELLE, Couleurs = c, Debit = debit, Taille = { 0, taille, 0 }, Vie = vie,
		Vitesse = vitesse, Acceleration = acc, Transparence = { 0.05, 0.05 }, Emission = 1, Luminosite = 4,
	}
end

local function eclat(c: { Color3 }, quantite: number, taille: number): Emetteur
	return {
		Texture = ETINCELLE, Couleurs = c, Debit = 0, Quantite = quantite, Taille = { 0.4, taille, 0 },
		Vie = { 0.5, 0.9 }, Vitesse = { 3, 6 }, Acceleration = Vector3.zero, Transparence = { 0, 0 },
		Emission = 1, Luminosite = 5, Freinage = 4,
	}
end

CrevetteVariantes.Noms = { "Normale", "Cosmique", "Radioactive", "Lunaire", "Foret", "Doree" }

CrevetteVariantes.Liste = {
	Normale = {
		Palette = "rbxassetid://104510414735265",
		Son = "rbxassetid://71773708824913",
		Lueur = { Couleur = rgb(255, 160, 120), Luminosite = 1.6, Portee = 10 },
		Etincelles = etincelles({ rgb(255, 255, 255), rgb(255, 230, 160), rgb(255, 170, 130) }, 14, 0.9, { 0.6, 1.2 }, { 0.3, 1.2 }, Vector3.new(0, 0.6, 0)),
		Eclat = eclat({ rgb(255, 255, 255), rgb(255, 215, 120), rgb(255, 140, 100) }, 14, 1.5),
	},
	Cosmique = {
		Palette = "rbxassetid://124766609370429",
		Son = "rbxassetid://82301263798357",
		Lueur = { Couleur = rgb(150, 90, 255), Luminosite = 2, Portee = 12 },
		Etincelles = etincelles({ rgb(190, 230, 255), rgb(200, 120, 255), rgb(255, 120, 230) }, 18, 0.9, { 0.8, 1.6 }, { 0.2, 0.6 }, Vector3.zero),
		Eclat = eclat({ rgb(120, 230, 255), rgb(190, 110, 255), rgb(255, 110, 220) }, 20, 1.6),
		-- poussière d'étoiles qui scintille lentement
		Ambiance = {
			Texture = ETINCELLE, Couleurs = { rgb(255, 255, 255), rgb(170, 200, 255), rgb(220, 160, 255) },
			Debit = 25, Taille = { 0, 0.35, 0 }, Vie = { 2, 3 }, Vitesse = { 0, 0.1 }, Acceleration = Vector3.zero,
			Transparence = { 0, 0.3 }, Emission = 1, Luminosite = 3,
		},
	},
	Radioactive = {
		Palette = "rbxassetid://117506282241624",
		Son = "rbxassetid://93550426219507",
		Lueur = { Couleur = rgb(120, 255, 60), Luminosite = 2.5, Portee = 12 },
		Etincelles = etincelles({ rgb(230, 255, 150), rgb(150, 255, 60), rgb(80, 200, 40) }, 16, 0.8, { 0.5, 1 }, { 0.5, 1.5 }, Vector3.new(0, 1, 0)),
		Eclat = eclat({ rgb(240, 255, 180), rgb(150, 255, 60), rgb(60, 180, 30) }, 18, 1.5),
		-- vapeurs toxiques qui montent
		Ambiance = {
			Texture = FUMEE, Couleurs = { rgb(150, 255, 80), rgb(110, 220, 50), rgb(70, 160, 30) },
			Debit = 4, Taille = { 1, 2.5, 3.5 }, Vie = { 2, 3 }, Vitesse = { 0.3, 0.8 }, Acceleration = Vector3.new(0, 1.2, 0),
			Transparence = { 0.6, 1 }, Emission = 0.6, Luminosite = 2,
		},
	},
	Lunaire = {
		Palette = "rbxassetid://139774009109066",
		Son = "rbxassetid://139268045663604",
		Lueur = { Couleur = rgb(190, 210, 255), Luminosite = 1.4, Portee = 12 },
		Etincelles = etincelles({ rgb(255, 255, 255), rgb(210, 225, 255), rgb(170, 190, 240) }, 10, 0.8, { 1, 2 }, { 0.1, 0.4 }, Vector3.new(0, 0.2, 0)),
		Eclat = eclat({ rgb(255, 255, 255), rgb(220, 230, 255), rgb(160, 180, 230) }, 12, 1.4),
		-- brume pâle
		Ambiance = {
			Texture = FUMEE, Couleurs = { rgb(220, 230, 255), rgb(200, 215, 250), rgb(180, 195, 240) },
			Debit = 3, Taille = { 2, 3.5, 4.5 }, Vie = { 3, 4 }, Vitesse = { 0.1, 0.3 }, Acceleration = Vector3.zero,
			Transparence = { 0.75, 1 }, Emission = 0.4, Luminosite = 1.5,
		},
	},
	Foret = {
		Palette = "rbxassetid://115024875248634",
		Son = "rbxassetid://119667639364854",
		Lueur = { Couleur = rgb(200, 255, 120), Luminosite = 1, Portee = 9 },
		-- lucioles : peu nombreuses, lentes, longue durée
		Etincelles = etincelles({ rgb(255, 255, 170), rgb(220, 255, 90), rgb(160, 230, 60) }, 8, 0.55, { 2, 3.5 }, { 0.4, 1 }, Vector3.zero),
		Eclat = eclat({ rgb(255, 255, 180), rgb(190, 255, 90), rgb(110, 200, 60) }, 12, 1.2),
	},
	Doree = {
		Palette = "rbxassetid://98269571339595",
		Son = "rbxassetid://126046886491252",
		Lueur = { Couleur = rgb(255, 200, 80), Luminosite = 2.2, Portee = 12 },
		Etincelles = etincelles({ rgb(255, 255, 230), rgb(255, 220, 90), rgb(255, 170, 40) }, 22, 1, { 0.6, 1.2 }, { 0.3, 1.2 }, Vector3.new(0, 0.6, 0)),
		Eclat = eclat({ rgb(255, 255, 255), rgb(255, 225, 100), rgb(240, 160, 30) }, 26, 1.8),
	},
} :: { [string]: Variante }

-- Valeurs par défaut des sélecteurs
CrevetteVariantes.Defauts = {
	Apparence = "Normale",
	Effets = "Auto",
	Son = "Auto",
	EtincellesActives = true,
	EclatActif = true,
	LueurActive = true,
	AmbianceActive = true,
	Flottement = true,
	Volume = 0.5,
} :: { [string]: any }

local NOMS_ENFANTS = { "Etincelles", "Eclat", "Lueur", "Scintille", "Ambiance" }

local function lire(modele: Model, nom: string): any
	local v = modele:GetAttribute(nom)
	if v == nil then
		return CrevetteVariantes.Defauts[nom]
	end
	return v
end

local function variante(nom: string, repli: string, modele: Model, selecteur: string): Variante
	local v = CrevetteVariantes.Liste[nom]
	if not v then
		warn(`[Crevette] {modele:GetFullName()} : {selecteur} = "{nom}" inconnu. Valeurs : {table.concat(CrevetteVariantes.Noms, ", ")}`)
		v = CrevetteVariantes.Liste[repli]
	end
	return v
end

local function creerEmetteur(nom: string, e: Emetteur, parent: BasePart): ParticleEmitter
	local p = Instance.new("ParticleEmitter")
	p.Name = nom
	p.Texture = e.Texture
	p.Shape = Enum.ParticleEmitterShape.Box
	p.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	p.Rate = e.Debit
	p.Lifetime = NumberRange.new(e.Vie[1], e.Vie[2])
	p.Speed = NumberRange.new(e.Vitesse[1], e.Vitesse[2])
	p.SpreadAngle = Vector2.new(180, 180)
	p.Acceleration = e.Acceleration
	p.Drag = e.Freinage or 0
	p.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, e.Taille[1]),
		NumberSequenceKeypoint.new(0.35, e.Taille[2]),
		NumberSequenceKeypoint.new(1, e.Taille[3]),
	})
	p.Transparency = NumberSequence.new(e.Transparence[1], e.Transparence[2])
	p.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, e.Couleurs[1]),
		ColorSequenceKeypoint.new(0.5, e.Couleurs[2]),
		ColorSequenceKeypoint.new(1, e.Couleurs[3]),
	})
	p.LightEmission = e.Emission
	p.LightInfluence = 0
	p.Brightness = e.Luminosite
	p.Rotation = NumberRange.new(0, 360)
	p.RotSpeed = NumberRange.new(-120, 120)
	p.ZOffset = 1
	if e.Quantite then
		p:SetAttribute("Quantite", e.Quantite)
	end
	p.Parent = parent
	return p
end

-- Applique les sélecteurs du modèle : texture, effets, son, tags d'animation.
function CrevetteVariantes.appliquer(modele: Model)
	local racine = modele.PrimaryPart
	if not racine or not racine:IsA("MeshPart") then
		warn(`[Crevette] {modele:GetFullName()} : PrimaryPart MeshPart manquant`)
		return
	end

	-- initialise les attributs absents pour qu'ils apparaissent dans les Propriétés
	for nom, defaut in CrevetteVariantes.Defauts do
		if modele:GetAttribute(nom) == nil then
			modele:SetAttribute(nom, defaut)
		end
	end

	local apparence: string = lire(modele, "Apparence")
	local vApp = variante(apparence, "Normale", modele, "Apparence")
	local nomEffets: string = lire(modele, "Effets")
	local vEff = if nomEffets == "Auto" then vApp else variante(nomEffets, apparence, modele, "Effets")
	local nomSon: string = lire(modele, "Son")

	racine.TextureID = vApp.Palette

	for _, n in NOMS_ENFANTS do
		local ancien = racine:FindFirstChild(n)
		if ancien then
			ancien:Destroy()
		end
	end

	if lire(modele, "EtincellesActives") then
		creerEmetteur("Etincelles", vEff.Etincelles, racine)
	end
	if lire(modele, "EclatActif") then
		creerEmetteur("Eclat", vEff.Eclat, racine)
	end
	if lire(modele, "AmbianceActive") and vEff.Ambiance then
		creerEmetteur("Ambiance", vEff.Ambiance :: Emetteur, racine)
	end
	if lire(modele, "LueurActive") then
		local l = Instance.new("PointLight")
		l.Name = "Lueur"
		l.Color = vEff.Lueur.Couleur
		l.Brightness = vEff.Lueur.Luminosite
		l.Range = vEff.Lueur.Portee
		l.Shadows = false
		l.Parent = racine
	end
	if nomSon ~= "Aucun" then
		local vSon = if nomSon == "Auto" then vApp else variante(nomSon, apparence, modele, "Son")
		local s = Instance.new("Sound")
		s.Name = "Scintille"
		s.SoundId = vSon.Son
		s.Volume = math.clamp(lire(modele, "Volume"), 0, 1)
		s.RollOffMode = Enum.RollOffMode.InverseTapered
		s.RollOffMinDistance = 8
		s.RollOffMaxDistance = 45
		s.Parent = racine
	end

	-- tags lus par les scripts client (Brillance, CrevetteIdle)
	if not CollectionService:HasTag(modele, "Brillant") then
		CollectionService:AddTag(modele, "Brillant")
	end
	local flotte = lire(modele, "Flottement") == true
	if flotte and not CollectionService:HasTag(modele, "CrevetteIdle") then
		CollectionService:AddTag(modele, "CrevetteIdle")
	elseif not flotte and CollectionService:HasTag(modele, "CrevetteIdle") then
		CollectionService:RemoveTag(modele, "CrevetteIdle")
	end
end

return CrevetteVariantes
