--!strict
-- Événements de la plateforme centrale (partie « PlateformeCentrale » du Workspace) : le client signale qu'il touche
-- un poisson ou une étoile, le serveur vérifie l'événement en cours, la distance et qu'il ne l'a pas déjà pris.
-- Les positions viennent de Shared/Evenements (même calcul que le client, à partir de l'heure du serveur).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Evenements = require(ReplicatedStorage.Shared.Evenements)
local EvenementsConfig = require(ReplicatedStorage.Shared.EvenementsConfig)
local Profil = require(ReplicatedStorage.Shared.Profil)
local Donnees = require(script.Parent.Donnees)
local creerRemote = require(script.Parent.Remotes)

local ServeurEvenements = {}

-- Objets déjà pris par chaque joueur pendant l'événement commencé à `debut` (oubliés à l'événement suivant).
local pris: { [Player]: { debut: number, numeros: { [number]: boolean } } } = {}

-- Centre du dessus de la plateforme centrale, ou nil si elle manque.
local function centre(): Vector3?
	local plateforme = workspace:FindFirstChild("PlateformeCentrale")
	if plateforme and plateforme:IsA("BasePart") then
		return plateforme.Position + Vector3.new(0, plateforme.Size.Y / 2, 0)
	end
	warn("Workspace : pas de partie « PlateformeCentrale »")
	return nil
end

-- Vérifie une prise de l'objet `i` pendant un événement `type` ; renvoie les données du joueur si elle est valide
-- (et la note comme faite), nil sinon. `position(i, maintenant, debut)` donne la position relative de l'objet.
local function priseValide(
	player: Player,
	i: unknown,
	type: string,
	nombre: number,
	position: (number, number, number) -> (number, number, number)
): Profil.Donnees?
	local donnees = Donnees.de(player)
	local personnage = player.Character
	local racine = personnage and personnage:FindFirstChild("HumanoidRootPart")
	local origine = centre()
	if donnees == nil or not (racine and racine:IsA("BasePart")) or origine == nil then
		return nil
	end
	if typeof(i) ~= "number" or i ~= math.floor(i) or i < 1 or i > nombre then
		return nil
	end
	local maintenant = workspace:GetServerTimeNow()
	local etat = Evenements.etat(maintenant)
	if etat.phase ~= "actif" or etat.type ~= type then
		return nil
	end
	local dejaPris = pris[player]
	if dejaPris == nil or dejaPris.debut ~= etat.debut then
		dejaPris = { debut = etat.debut, numeros = {} }
		pris[player] = dejaPris
	end
	if dejaPris.numeros[i] then
		return nil
	end
	local x, y, z = position(i, maintenant, etat.debut)
	local distance = (racine.Position - (origine + Vector3.new(x, y, z))).Magnitude
	if distance > EvenementsConfig.DistancePrise + EvenementsConfig.ToleranceServeur then
		return nil
	end
	dejaPris.numeros[i] = true
	return donnees
end

function ServeurEvenements.demarrer()
	creerRemote("AttraperPoisson").OnServerEvent:Connect(function(player, i: unknown)
		local donnees = priseValide(player, i, "Banc", EvenementsConfig.Banc.nombre, Evenements.positionPoisson)
		if donnees then
			local gain = Profil.attraperPoisson(donnees)
			player:SetAttribute("Collecteur", donnees.collecteur)
			Donnees.notifier(player, { type = "poisson", objet = i, gain = gain })
		end
	end)
	creerRemote("RamasserEtoile").OnServerEvent:Connect(function(player, i: unknown)
		local donnees = priseValide(player, i, "Etoiles", EvenementsConfig.Etoiles.nombre, function(n, _, debut)
			return Evenements.positionEtoile(n, debut)
		end)
		if donnees then
			Profil.ramasserEtoile(donnees) -- au maximum de charges, l'étoile est prise sans rien donner
			Donnees.publier(player)
			Donnees.notifier(player, { type = "etoile", objet = i })
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		pris[player] = nil
	end)
end

return ServeurEvenements
