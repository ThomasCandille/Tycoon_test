--!strict
-- Effets visuels des altérations sur les animaux des aquariums (tag « AnimalAquarium », attribut « Alteration »).
-- Purement visuel, côté client. Le serveur recrée le modèle quand l'altération change : l'effet est posé une fois.
-- l'animal prend une couleur unie (la texture est retirée), avec des particules et une lueur :
-- - Nature : mousse verte et feuilles ;
-- - Bronze, Silver, Gold : statue de métal brillant, étincelles ;
-- - Cosmic : corps de verre violet nuit, étoiles aux couleurs changeantes.
local CollectionService = game:GetService("CollectionService")

local TEXTURE_ETINCELLE = "rbxasset://textures/particles/sparkles_main.dds"

type Effet = {
	couleur: Color3?, -- couleur unie du corps (retire la texture), nil = garder le modèle d'origine
	matiere: Enum.Material?,
	particules: ColorSequence,
	debit: number, -- particules par seconde
	taille: number,
	vitesse: number, -- vitesse de montée des particules
	lumiere: Color3?,
	portee: number,
}

local EFFETS: { [string]: Effet } = {
	Nature = {
		couleur = Color3.fromRGB(95, 190, 80),
		matiere = Enum.Material.Grass,
		particules = ColorSequence.new(Color3.fromRGB(120, 230, 90), Color3.fromRGB(40, 160, 70)),
		debit = 8,
		taille = 0.63,
		vitesse = 1,
		lumiere = Color3.fromRGB(110, 255, 120),
		portee = 6,
	},
	Bronze = {
		couleur = Color3.fromRGB(230, 145, 75),
		matiere = Enum.Material.Foil,
		particules = ColorSequence.new(Color3.fromRGB(255, 190, 120), Color3.fromRGB(200, 110, 50)),
		debit = 8,
		taille = 0.63,
		vitesse = 1.2,
		portee = 0,
	},
	Silver = {
		couleur = Color3.fromRGB(205, 215, 230),
		matiere = Enum.Material.Metal,
		particules = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(170, 200, 255)),
		debit = 12,
		taille = 0.72,
		vitesse = 1.4,
		lumiere = Color3.fromRGB(200, 220, 255),
		portee = 6,
	},
	Gold = {
		couleur = Color3.fromRGB(255, 185, 30),
		matiere = Enum.Material.Foil,
		particules = ColorSequence.new(Color3.fromRGB(255, 245, 160), Color3.fromRGB(255, 170, 20)),
		debit = 20,
		taille = 0.81,
		vitesse = 1.6,
		lumiere = Color3.fromRGB(255, 200, 60),
		portee = 10,
	},
	Cosmic = {
		couleur = Color3.fromRGB(70, 35, 170),
		matiere = Enum.Material.Glass,
		particules = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 120, 230)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(140, 90, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 220, 255)),
		}),
		debit = 28,
		taille = 0.9,
		vitesse = 0.8,
		lumiere = Color3.fromRGB(170, 100, 255),
		portee = 12,
	},
}

-- Habille une partie visible du modèle (couleur, matière, particules) selon l'effet.
local function habiller(partie: BasePart, effet: Effet)
	if partie.Transparency >= 1 then
		return -- la racine invisible ne porte pas d'effet
	end
	if effet.couleur then
		if partie:IsA("MeshPart") then
			partie.TextureID = ""
		end
		partie.Color = effet.couleur
		partie.Material = effet.matiere or partie.Material
	end
	local particules = Instance.new("ParticleEmitter")
	particules.Name = "EffetAlteration"
	particules.Texture = TEXTURE_ETINCELLE
	particules.Color = effet.particules
	particules.Rate = effet.debit
	particules.Lifetime = NumberRange.new(1.2, 2)
	particules.Speed = NumberRange.new(effet.vitesse * 0.5, effet.vitesse)
	particules.SpreadAngle = Vector2.new(25, 25)
	particules.EmissionDirection = Enum.NormalId.Top
	particules.Acceleration = Vector3.new(0, effet.vitesse * 0.5, 0)
	particules.Rotation = NumberRange.new(0, 360)
	particules.RotSpeed = NumberRange.new(-90, 90)
	particules.LightEmission = 1
	particules.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.2, effet.taille),
		NumberSequenceKeypoint.new(1, 0),
	})
	particules.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(1, 1),
	})
	particules.Parent = partie
end

-- Pose l'effet de l'altération du modèle, y compris sur les parties qui arrivent plus tard (streaming).
local function ajouter(instance: Instance)
	if not instance:IsA("Model") then
		return
	end
	local alteration = instance:GetAttribute("Alteration")
	if alteration == nil then
		return
	end
	local effet = EFFETS[alteration :: string]
	if effet == nil then
		warn(`Altération inconnue sur {instance:GetFullName()} : {alteration}`)
		return
	end
	local function surPartie(partie: Instance)
		if partie:IsA("BasePart") then
			habiller(partie, effet)
		end
	end
	for _, partie in instance:GetDescendants() do
		surPartie(partie)
	end
	instance.DescendantAdded:Connect(surPartie)
	if effet.lumiere then
		local function eclairer()
			local primaire = instance.PrimaryPart
			if primaire and not primaire:FindFirstChild("LueurAlteration") then
				local lueur = Instance.new("PointLight")
				lueur.Name = "LueurAlteration"
				lueur.Color = effet.lumiere :: Color3
				lueur.Range = effet.portee
				lueur.Brightness = 1.5
				lueur.Shadows = false
				lueur.Parent = primaire
			end
		end
		eclairer()
		instance:GetPropertyChangedSignal("PrimaryPart"):Connect(eclairer)
	end
end

for _, modele in CollectionService:GetTagged("AnimalAquarium") do
	task.spawn(ajouter, modele)
end
CollectionService:GetInstanceAddedSignal("AnimalAquarium"):Connect(ajouter)
