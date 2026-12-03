--!strict
-- HUD : argent, sac, production et cours de la Bourse avec son historique. UI dans StarterGui.HUD (trouvée par les noms).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Format = require(ReplicatedStorage.Shared.Format)
local EtatClient = require(script.Parent.EtatClient)

local joueur = Players.LocalPlayer
local cadre = joueur:WaitForChild("PlayerGui"):WaitForChild("HUD"):WaitForChild("Cadre")
local argent = cadre:WaitForChild("Argent") :: TextLabel
local sac = cadre:WaitForChild("Sac") :: TextLabel
local production = cadre:WaitForChild("Production") :: TextLabel
local cours = cadre:WaitForChild("Cours") :: TextLabel
local historique = cadre:WaitForChild("Historique") :: TextLabel

EtatClient.suivre(function(donnees)
	argent.Text = `{Format.abreger(donnees.argent)} pièces`
	sac.Text = `Sac : {Format.abreger(donnees.sac)}`
end)

local function majProduction()
	production.Text = `Production : {Format.abreger(joueur:GetAttribute("Production") or 0)}/s`
end
joueur:GetAttributeChangedSignal("Production"):Connect(majProduction)
majProduction()

local function majBourse()
	local valeur = ReplicatedStorage:GetAttribute("CoursBourse")
	cours.Text = if valeur then string.format("Bourse ×%.2f", valeur) else "Bourse"
	local liste = ReplicatedStorage:GetAttribute("HistoriqueBourse")
	-- l'historique commence par le cours actuel, déjà affiché au-dessus
	historique.Text = if typeof(liste) == "string" then string.gsub(liste, "^%S+%s*", "") else ""
end
ReplicatedStorage:GetAttributeChangedSignal("HistoriqueBourse"):Connect(majBourse)
majBourse()
