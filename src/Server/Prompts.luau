--!strict
-- ProximityPrompts des parcelles (Invoquer, Collecter, Vendre) : un par parcelle, utilisable par son seul propriétaire.
local CollectionService = game:GetService("CollectionService")

local Parcelles = require(script.Parent.Parcelles)

local Prompts = {}

-- Prompt `nomPrompt` de la partie `nomPartie` d'une parcelle (créé s'il n'existe pas, pour que les artistes puissent
-- le placer eux-mêmes).
function Prompts.de(parcelle: Model, nomPartie: string, nomPrompt: string): ProximityPrompt?
	local partie = parcelle:FindFirstChild(nomPartie)
	if not (partie and partie:IsA("BasePart")) then
		warn(`Parcelle {parcelle.Name} : pas de partie « {nomPartie} »`)
		return nil
	end
	local prompt = partie:FindFirstChild(nomPrompt)
	if prompt and prompt:IsA("ProximityPrompt") then
		return prompt
	end
	local nouveau = Instance.new("ProximityPrompt")
	nouveau.Name = nomPrompt
	nouveau.ActionText = nomPrompt
	nouveau.HoldDuration = 0
	nouveau.RequiresLineOfSight = false
	nouveau.Parent = partie
	return nouveau
end

-- Branche `action(player, parcelle)` sur ce prompt dans chaque parcelle ; ignore les joueurs non propriétaires.
function Prompts.brancher(nomPartie: string, nomPrompt: string, action: (Player, Model) -> ())
	for _, parcelle in CollectionService:GetTagged("Parcelle") do
		if parcelle:IsA("Model") then
			local prompt = Prompts.de(parcelle, nomPartie, nomPrompt)
			if prompt then
				prompt.Triggered:Connect(function(player)
					if Parcelles.de(player) == parcelle then
						action(player, parcelle)
					end
				end)
			end
		end
	end
end

return Prompts
