--!strict
-- File de messages : un seul message à la fois en haut de l'écran (StarterGui.Messages.Carte), qui glisse en place.
-- Les annonces passent devant les autres messages.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)

local carte = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Messages"):WaitForChild("Carte") :: TextLabel
carte.Visible = false
local positionFinale = carte.Position
local positionCachee = positionFinale - UDim2.fromOffset(0, 80)

type Message = { texte: string, style: string, duree: number }
local file: { Message } = {}
local enCours = false

local Messages = {}

-- Affiche les messages de la file l'un après l'autre.
local function derouler()
	enCours = true
	while #file > 0 do
		local message = table.remove(file, 1) :: Message
		local style = Theme.Messages[message.style] or Theme.Messages.info
		carte.Text = message.texte
		carte.BackgroundColor3 = style.fond
		carte.TextColor3 = style.texte
		carte.Position = positionCachee
		carte.Visible = true
		TweenService:Create(carte, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Position = positionFinale }):Play()
		task.wait(message.duree)
		local sortie = TweenService:Create(carte, TweenInfo.new(0.18), { Position = positionCachee })
		sortie:Play()
		sortie.Completed:Wait()
		carte.Visible = false
	end
	enCours = false
end

-- Ajoute un message à la file. `style` : info (défaut), succes, erreur, annonce (passe devant).
function Messages.afficher(texte: string, style: string?, duree: number?)
	local message = { texte = texte, style = style or "info", duree = duree or 2.5 }
	if message.style == "annonce" then
		table.insert(file, 1, message)
	else
		table.insert(file, message)
	end
	if not enCours then
		task.spawn(derouler)
	end
end

return Messages
