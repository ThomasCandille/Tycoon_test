--!strict
-- Nage des animaux de tous les aquariums (tag « AnimalAquarium ») : chacun va d'un point au hasard de l'eau
-- à un autre, tête en avant (LookVector −Z). Purement visuel, côté client.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local VITESSE = 4 -- studs/s
local MARGE = 2 -- distance minimale aux parois de l'eau

type Nageur = { modele: Model, cible: Vector3, marge: number }
local nageurs: { [Model]: Nageur } = {}

-- Marge aux parois pour un modèle : au moins sa demi-longueur, pour qu'il reste dans l'eau.
local function margeDe(modele: Model): number
	local taille = modele:GetExtentsSize()
	return math.max(MARGE, math.max(taille.X, taille.Y, taille.Z) / 2 + 0.5)
end

-- Point au hasard dans la partie « Eau » de la parcelle du modèle (modèle → dossier Animaux → parcelle),
-- à `marge` studs au moins des parois.
local function pointAuHasard(modele: Model, marge: number): Vector3?
	local parcelle = modele.Parent and modele.Parent.Parent
	local eau = parcelle and parcelle:FindFirstChild("Eau")
	if not (eau and eau:IsA("BasePart")) then
		return nil
	end
	local demi = (eau.Size / 2 - Vector3.one * marge):Max(Vector3.zero)
	return (
		eau.CFrame
		* Vector3.new(
			(math.random() * 2 - 1) * demi.X,
			(math.random() * 2 - 1) * demi.Y,
			(math.random() * 2 - 1) * demi.Z
		)
	)
end

local function ajouter(instance: Instance)
	if not instance:IsA("Model") then
		return
	end
	-- Le tag peut arriver avant le PrimaryPart (voir CLAUDE.md).
	while instance.Parent and not instance.PrimaryPart do
		instance:GetPropertyChangedSignal("PrimaryPart"):Wait()
	end
	-- Avec le streaming, l'eau peut arriver après le modèle.
	local parcelle = instance.Parent and instance.Parent.Parent
	if parcelle then
		parcelle:WaitForChild("Eau", 10)
	end
	local marge = margeDe(instance)
	local cible = pointAuHasard(instance, marge)
	if cible and instance.Parent then
		nageurs[instance] = { modele = instance, cible = cible, marge = marge }
	end
end

for _, modele in CollectionService:GetTagged("AnimalAquarium") do
	task.spawn(ajouter, modele)
end
CollectionService:GetInstanceAddedSignal("AnimalAquarium"):Connect(ajouter)
CollectionService:GetInstanceRemovedSignal("AnimalAquarium"):Connect(function(instance)
	nageurs[instance :: Model] = nil
end)

RunService.Heartbeat:Connect(function(dt)
	for modele, nageur in nageurs do
		local position = modele:GetPivot().Position
		local vers = nageur.cible - position
		if vers.Magnitude < 0.5 then
			nageur.cible = pointAuHasard(modele, nageur.marge) or position
		else
			local suivante = position + vers.Unit * math.min(VITESSE * dt, vers.Magnitude)
			modele:PivotTo(CFrame.lookAt(suivante, nageur.cible))
		end
	end
end)
