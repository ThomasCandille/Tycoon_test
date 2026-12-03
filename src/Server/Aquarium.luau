--!strict
-- Aquarium : placement et retrait des animaux, production vers le collecteur, modèles des animaux placés.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local AnimauxConfig = require(ReplicatedStorage.Shared.AnimauxConfig)
local Bonus = require(ReplicatedStorage.Shared.Bonus)
local Profil = require(ReplicatedStorage.Shared.Profil)
local Donnees = require(script.Parent.Donnees)
local Parcelles = require(script.Parent.Parcelles)
local creerRemote = require(script.Parent.Remotes)

local Aquarium = {}

-- Couleurs des modèles provisoires, en attendant les modèles des artistes.
local COULEURS_PROVISOIRES = {
	Commun = Color3.fromRGB(160, 170, 180),
	Rare = Color3.fromRGB(70, 140, 255),
	Epique = Color3.fromRGB(170, 80, 255),
	Legendaire = Color3.fromRGB(255, 180, 40),
	Mythique = Color3.fromRGB(255, 70, 90),
}

-- Modèle d'un animal : d'abord celui des artistes (ReplicatedStorage.Assets.Animaux), puis le provisoire voxel
-- (ServerStorage.AnimauxProvisoires), sinon un bloc coloré. La tête suit le LookVector (−Z) du PrimaryPart.
local function creerModele(espece: string): Model
	for _, dossier in
		{
			ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Animaux"),
			ServerStorage:FindFirstChild("AnimauxProvisoires"),
		}
	do
		local source = dossier and dossier:FindFirstChild(espece)
		if source and source:IsA("Model") then
			return source:Clone()
		end
	end
	local modele = Instance.new("Model")
	local corps = Instance.new("Part")
	corps.Name = "Corps"
	corps.Size = Vector3.new(2, 1.5, 3)
	corps.Color = COULEURS_PROVISOIRES[AnimauxConfig.ParId[espece].rarete]
	corps.Material = Enum.Material.SmoothPlastic
	corps.Parent = modele
	modele.PrimaryPart = corps
	return modele
end

-- Recrée les modèles des animaux placés dans la parcelle du joueur (dossier « Animaux » de la parcelle).
local function rafraichirModeles(player: Player)
	local parcelle = Parcelles.de(player)
	local donnees = Donnees.de(player)
	if parcelle == nil or donnees == nil then
		return
	end
	local eau = parcelle:FindFirstChild("Eau")
	if not (eau and eau:IsA("BasePart")) then
		warn(`Parcelle {parcelle.Name} : pas de partie « Eau »`)
		return
	end
	local dossier = parcelle:FindFirstChild("Animaux") or Instance.new("Folder")
	dossier.Name = "Animaux"
	dossier:ClearAllChildren()
	for id, animal in donnees.animaux do
		if animal.place then
			local modele = creerModele(animal.espece)
			modele.Name = id
			modele:SetAttribute("Espece", animal.espece)
			modele:SetAttribute("Alteration", animal.alteration)
			for _, partie in modele:GetDescendants() do
				if partie:IsA("BasePart") then
					partie.Anchored = true
					partie.CanCollide = false
				end
			end
			-- Position de départ au hasard dans l'eau ; la nage est animée côté client.
			-- marge aux parois : au moins la demi-longueur de l'animal, pour qu'il reste dans l'eau
			local taille = modele:GetExtentsSize()
			local marge = math.max(2, math.max(taille.X, taille.Y, taille.Z) / 2 + 0.5)
			local demi = (eau.Size / 2 - Vector3.one * marge):Max(Vector3.zero)
			local decalage = Vector3.new(
				(math.random() * 2 - 1) * demi.X,
				(math.random() * 2 - 1) * demi.Y,
				(math.random() * 2 - 1) * demi.Z
			)
			modele:PivotTo(eau.CFrame * CFrame.new(decalage))
			CollectionService:AddTag(modele, "AnimalAquarium")
			modele.Parent = dossier
		end
	end
	dossier.Parent = parcelle
end

-- Applique une action (placer ou retirer) demandée par le client, après validation.
local function surAction(action: (Profil.Donnees, string) -> any)
	return function(player: Player, id: unknown)
		local donnees = Donnees.de(player)
		if donnees == nil or typeof(id) ~= "string" then
			return
		end
		if action(donnees, id) then
			rafraichirModeles(player)
			Donnees.publier(player)
		end
	end
end

-- Installe les modèles d'un joueur qui vient de charger.
function Aquarium.charger(player: Player)
	rafraichirModeles(player)
end

-- Enlève les modèles d'un joueur qui part (avant que sa parcelle soit libérée).
function Aquarium.vider(player: Player)
	local parcelle = Parcelles.de(player)
	local dossier = parcelle and parcelle:FindFirstChild("Animaux")
	if dossier then
		dossier:ClearAllChildren()
	end
end

-- Branche les remotes et lance la production : chaque seconde, la production (avec bonus) va dans le collecteur.
-- Le collecteur est répliqué par l'attribut « Collecteur » du joueur (pas de renvoi de l'état complet).
function Aquarium.demarrer()
	creerRemote("Placer").OnServerEvent:Connect(surAction(Profil.placer))
	creerRemote("Retirer").OnServerEvent:Connect(surAction(Profil.retirer))

	task.spawn(function()
		while true do
			task.wait(1)
			local maintenant = workspace:GetServerTimeNow()
			for _, player in Players:GetPlayers() do
				local donnees = Donnees.de(player)
				if donnees then
					Profil.produire(donnees, maintenant)
					player:SetAttribute("Collecteur", donnees.collecteur)
					player:SetAttribute(
						"Production",
						Profil.productionTotale(donnees) * Bonus.total(donnees, maintenant)
					)
				end
			end
		end
	end)
end

return Aquarium
