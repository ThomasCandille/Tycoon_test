--!strict
-- Animation idle des crevettes : flottement de haut en bas.
-- S'applique à tout Model tagué "CrevetteIdle" dont le PrimaryPart est ancré
-- et auquel les autres parts sont soudées (WeldConstraint).
-- Purement visuel, donc exécuté côté client pour un mouvement fluide.
-- Attributs optionnels sur le modèle : Amplitude (studs), Periode (secondes).

local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")

local TAG = "CrevetteIdle"
local AMPLITUDE_DEFAUT = 0.5
local PERIODE_DEFAUT = 1.4

-- Tween actif par modèle, pour pouvoir l'arrêter proprement
local tweensActifs: { [Model]: Tween } = {}
-- Position de départ par modèle, restaurée à l'arrêt
local departs: { [Model]: CFrame } = {}

local function demarrer(instance: Instance)
	if not instance:IsA("Model") or tweensActifs[instance] then
		return
	end
	local modele = instance :: Model
	local racine = modele.PrimaryPart
	if not racine then
		-- le tag peut arriver avant la réplication du PrimaryPart : on réessaie quand il apparaît
		local connexion: RBXScriptConnection
		connexion = modele:GetPropertyChangedSignal("PrimaryPart"):Connect(function()
			if modele.PrimaryPart then
				connexion:Disconnect()
				if CollectionService:HasTag(modele, TAG) then
					demarrer(modele)
				end
			end
		end)
		return
	end

	local amplitude = (modele:GetAttribute("Amplitude") :: number?) or AMPLITUDE_DEFAUT
	local periode = (modele:GetAttribute("Periode") :: number?) or PERIODE_DEFAUT

	-- Part du point bas et monte jusqu'à la hauteur d'amplitude, en aller-retour infini
	local depart = racine.CFrame
	departs[modele] = depart
	local info = TweenInfo.new(periode / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local tween = TweenService:Create(racine, info, { CFrame = depart + Vector3.new(0, amplitude, 0) })
	tweensActifs[modele] = tween

	-- Petit décalage aléatoire pour que plusieurs crevettes ne bougent pas en même temps
	task.delay(math.random() * periode, function()
		if tweensActifs[modele] == tween then
			tween:Play()
		end
	end)
end

local function arreter(instance: Instance)
	if not instance:IsA("Model") then
		return
	end
	local modele = instance :: Model
	local tween = tweensActifs[modele]
	if tween then
		tween:Cancel()
		tweensActifs[modele] = nil
	end
	-- remet la crevette à sa position de départ (sinon elle reste figée en l'air)
	local depart = departs[modele]
	departs[modele] = nil
	if depart and modele.PrimaryPart then
		modele.PrimaryPart.CFrame = depart
	end
end

CollectionService:GetInstanceAddedSignal(TAG):Connect(demarrer)
CollectionService:GetInstanceRemovedSignal(TAG):Connect(arreter)
for _, instance in CollectionService:GetTagged(TAG) do
	demarrer(instance)
end
