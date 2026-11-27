--!strict
-- Éclats périodiques des objets « brillants » : rafale d'étincelles + flash de lumière + son.
-- S'applique à tout Model tagué "Brillant". Sur son PrimaryPart, le script cherche :
--   - ParticleEmitter "Eclat"   (rafale ponctuelle, Rate = 0)
--   - PointLight      "Lueur"   (lueur continue, flashée pendant l'éclat)
--   - Sound           "Scintille"
-- Les étincelles continues (ParticleEmitter "Etincelles") tournent seules, sans script.
-- Purement visuel/sonore : exécuté côté client.
-- Attributs optionnels sur le modèle : IntervalleMin / IntervalleMax (secondes).

local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")

local TAG = "Brillant"
local INTERVALLE_MIN = 3
local INTERVALLE_MAX = 6
local NB_PARTICULES_ECLAT = 14

-- Boucle active par modèle (true tant que le modèle est présent)
local actifs: { [Model]: boolean } = {}

local function eclat(racine: BasePart)
	local emetteur = racine:FindFirstChild("Eclat")
	if emetteur and emetteur:IsA("ParticleEmitter") then
		local quantite = (emetteur:GetAttribute("Quantite") :: number?) or NB_PARTICULES_ECLAT
		emetteur:Emit(quantite)
	end

	local lueur = racine:FindFirstChild("Lueur")
	if lueur and lueur:IsA("PointLight") then
		local base = lueur:GetAttribute("LuminositeBase") :: number?
		if not base then
			base = lueur.Brightness
			lueur:SetAttribute("LuminositeBase", base)
		end
		lueur.Brightness = (base :: number) * 3
		TweenService:Create(lueur, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Brightness = base,
		}):Play()
	end

	local son = racine:FindFirstChild("Scintille")
	if son and son:IsA("Sound") then
		-- légère variation de hauteur pour éviter la répétition
		son.PlaybackSpeed = 0.92 + math.random() * 0.16
		son:Play()
	end
end

local function demarrer(instance: Instance)
	if not instance:IsA("Model") or actifs[instance] then
		return
	end
	local modele = instance :: Model
	actifs[modele] = true

	task.spawn(function()
		local mini = (modele:GetAttribute("IntervalleMin") :: number?) or INTERVALLE_MIN
		local maxi = (modele:GetAttribute("IntervalleMax") :: number?) or INTERVALLE_MAX
		-- décalage initial aléatoire pour désynchroniser plusieurs objets
		task.wait(math.random() * maxi)
		while actifs[modele] do
			local racine = modele.PrimaryPart
			if racine then
				eclat(racine)
			end
			task.wait(mini + math.random() * (maxi - mini))
		end
	end)
end

local function arreter(instance: Instance)
	if instance:IsA("Model") then
		actifs[instance :: Model] = nil
	end
end

CollectionService:GetInstanceAddedSignal(TAG):Connect(demarrer)
CollectionService:GetInstanceRemovedSignal(TAG):Connect(arreter)
for _, instance in CollectionService:GetTagged(TAG) do
	demarrer(instance)
end
