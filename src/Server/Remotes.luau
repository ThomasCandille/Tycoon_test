--!strict
-- Crée les remotes du jeu dans ReplicatedStorage.Remotes (le client les trouve par leur nom).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local dossier = Instance.new("Folder")
dossier.Name = "Remotes"
dossier.Parent = ReplicatedStorage

-- Crée la RemoteEvent `nom`.
return function(nom: string): RemoteEvent
	local remote = Instance.new("RemoteEvent")
	remote.Name = nom
	remote.Parent = dossier
	return remote
end
