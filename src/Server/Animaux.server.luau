--!strict
-- Applique les attributs des animaux au démarrage et à chaque changement.
-- Gère tous les types listés dans Shared/AnimauxConfig (Crevette, Requin, …) :
-- tout Model portant le tag d'un type est concerné.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AnimauxConfig = require(ReplicatedStorage.Shared.AnimauxConfig)

type TypeAnimal = AnimauxConfig.TypeAnimal

local connexions: { [Model]: RBXScriptConnection } = {}
local enAttente: { [Model]: boolean } = {}

-- regroupe plusieurs changements d'attributs en une seule application
local function planifier(modele: Model, t: TypeAnimal)
	if enAttente[modele] then
		return
	end
	enAttente[modele] = true
	task.defer(function()
		enAttente[modele] = nil
		if modele.Parent then
			t.appliquer(modele)
		end
	end)
end

local function ajouter(instance: Instance, t: TypeAnimal)
	if not instance:IsA("Model") or connexions[instance] then
		return
	end
	local modele = instance :: Model
	connexions[modele] = modele.AttributeChanged:Connect(function()
		planifier(modele, t)
	end)
	planifier(modele, t)
end

local function retirer(instance: Instance)
	if not instance:IsA("Model") then
		return
	end
	local c = connexions[instance :: Model]
	if c then
		c:Disconnect()
		connexions[instance :: Model] = nil
	end
end

for _, t in AnimauxConfig.Types do
	CollectionService:GetInstanceAddedSignal(t.Tag):Connect(function(instance)
		ajouter(instance, t)
	end)
	CollectionService:GetInstanceRemovedSignal(t.Tag):Connect(retirer)
	for _, instance in CollectionService:GetTagged(t.Tag) do
		ajouter(instance, t)
	end
end
