--!strict
-- Attribution des parcelles (modèles tagués « Parcelle » dans la place) aux joueurs.
-- Le propriétaire est noté dans l'attribut « Proprietaire » (UserId) de la parcelle, lisible par les clients.
local CollectionService = game:GetService("CollectionService")

local Parcelles = {}

local attribuees: { [Player]: Model } = {}
local connexions: { [Player]: RBXScriptConnection } = {}

-- Parcelle du joueur, ou nil s'il n'en a pas.
function Parcelles.de(player: Player): Model?
	return attribuees[player]
end

-- Donne au joueur la première parcelle libre (par attribut « Numero ») et l'y fait apparaître (partie « Apparition »).
function Parcelles.attribuer(player: Player): Model?
	local toutes = CollectionService:GetTagged("Parcelle")
	table.sort(toutes, function(a, b)
		return (a:GetAttribute("Numero") or 0) < (b:GetAttribute("Numero") or 0)
	end)
	for _, parcelle in toutes do
		if parcelle:IsA("Model") and parcelle:GetAttribute("Proprietaire") == nil then
			parcelle:SetAttribute("Proprietaire", player.UserId)
			attribuees[player] = parcelle
			-- RespawnLocation ne marche pas sans équipe : on déplace le personnage à chaque apparition.
			local apparition = parcelle:FindFirstChild("Apparition")
			if apparition and apparition:IsA("BasePart") then
				local function deplacer(personnage: Model)
					personnage:PivotTo(apparition.CFrame + Vector3.new(0, 4, 0))
				end
				connexions[player] = player.CharacterAdded:Connect(deplacer)
				if player.Character then
					deplacer(player.Character)
				end
			end
			return parcelle
		end
	end
	warn(`Aucune parcelle libre pour {player.Name}`)
	return nil
end

-- Libère la parcelle du joueur qui part.
function Parcelles.liberer(player: Player)
	local parcelle = attribuees[player]
	if parcelle then
		parcelle:SetAttribute("Proprietaire", nil)
		attribuees[player] = nil
	end
	if connexions[player] then
		connexions[player]:Disconnect()
		connexions[player] = nil
	end
end

return Parcelles
