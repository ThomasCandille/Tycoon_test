--!strict
-- Décorations : achat, pose et retrait (demandés par le client, vérifiés ici), et modèles posés sur la grille.
-- La grille est la partie « GrilleDecorations » de la parcelle, découpée selon ses attributs Colonnes × Lignes ;
-- la case 1 est dans un coin, les cases suivent ligne par ligne.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local DecorationsConfig = require(ReplicatedStorage.Shared.DecorationsConfig)
local Profil = require(ReplicatedStorage.Shared.Profil)
local Donnees = require(script.Parent.Donnees)
local Parcelles = require(script.Parent.Parcelles)
local creerRemote = require(script.Parent.Remotes)

local Decorations = {}

-- Modèle d'une décoration : d'abord celui des artistes (ReplicatedStorage.Assets.Decorations), puis le provisoire
-- (ServerStorage.DecorationsProvisoires), sinon un bloc. Le pivot du modèle doit être au centre de sa base.
local function creerModele(type: string): Model
	for _, dossier in
		{
			ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Decorations"),
			ServerStorage:FindFirstChild("DecorationsProvisoires"),
		}
	do
		local source = dossier and dossier:FindFirstChild(type)
		if source and source:IsA("Model") then
			return source:Clone()
		end
	end
	local modele = Instance.new("Model")
	local bloc = Instance.new("Part")
	bloc.Size = Vector3.new(2, 2, 2)
	bloc.CFrame = CFrame.new(0, 1, 0)
	bloc.Parent = modele
	modele.PrimaryPart = bloc
	modele.WorldPivot = CFrame.new()
	return modele
end

-- Position (dessus de la grille) du centre de la case `case`, ou nil si la grille n'a pas assez de cases.
local function positionCase(grille: BasePart, case: number): CFrame?
	local colonnes = grille:GetAttribute("Colonnes")
	local lignes = grille:GetAttribute("Lignes")
	if typeof(colonnes) ~= "number" or typeof(lignes) ~= "number" or case > colonnes * lignes then
		warn(`{grille:GetFullName()} : attributs Colonnes × Lignes absents ou trop petits pour la case {case}`)
		return nil
	end
	local colonne, ligne = (case - 1) % colonnes, (case - 1) // colonnes
	local largeur, profondeur = grille.Size.X / colonnes, grille.Size.Z / lignes
	return grille.CFrame
		* CFrame.new(
			-grille.Size.X / 2 + (colonne + 0.5) * largeur,
			grille.Size.Y / 2,
			-grille.Size.Z / 2 + (ligne + 0.5) * profondeur
		)
end

-- Recrée les modèles des décorations posées dans la parcelle du joueur (dossier « Decorations » de la parcelle).
function Decorations.charger(player: Player)
	local parcelle = Parcelles.de(player)
	local donnees = Donnees.de(player)
	if parcelle == nil or donnees == nil then
		return
	end
	local grille = parcelle:FindFirstChild("GrilleDecorations")
	if not (grille and grille:IsA("BasePart")) then
		warn(`Parcelle {parcelle.Name} : pas de partie « GrilleDecorations »`)
		return
	end
	local dossier = parcelle:FindFirstChild("Decorations") or Instance.new("Folder")
	dossier.Name = "Decorations"
	dossier:ClearAllChildren()
	for id, decoration in donnees.decorations do
		local position = decoration.case and positionCase(grille, decoration.case)
		if position then
			local modele = creerModele(decoration.type)
			modele.Name = id
			modele:SetAttribute("Type", decoration.type)
			for _, partie in modele:GetDescendants() do
				if partie:IsA("BasePart") then
					partie.Anchored = true
					partie.CanCollide = false
				end
			end
			modele:PivotTo(position)
			modele.Parent = dossier
		end
	end
	dossier.Parent = parcelle
end

-- Enlève les modèles d'un joueur qui part (avant que sa parcelle soit libérée).
function Decorations.vider(player: Player)
	local parcelle = Parcelles.de(player)
	local dossier = parcelle and parcelle:FindFirstChild("Decorations")
	if dossier then
		dossier:ClearAllChildren()
	end
end

-- Branche le remote `nom` : `action(donnees, texte)` avec un texte venu du client, puis modèles et état si réussi.
local function brancher(nom: string, action: (Profil.Donnees, string) -> any)
	creerRemote(nom).OnServerEvent:Connect(function(player, texte: unknown)
		local donnees = Donnees.de(player)
		if donnees == nil or typeof(texte) ~= "string" then
			return
		end
		if action(donnees, texte) then
			Decorations.charger(player)
			Donnees.publier(player)
		end
	end)
end

function Decorations.demarrer()
	brancher("AcheterDecoration", function(donnees, type)
		return DecorationsConfig.ParId[type] ~= nil and Profil.acheterDecoration(donnees, type)
	end)
	brancher("PlacerDecoration", Profil.placerDecoration)
	brancher("RetirerDecoration", Profil.retirerDecoration)
end

return Decorations
