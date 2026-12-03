--!strict
-- Dernier état du joueur reçu du serveur, partagé par les scripts du client.
-- Une seule écoute du remote « Etat » : le premier envoi (en file avant l'écoute) n'est reçu qu'une fois.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Profil = require(ReplicatedStorage.Shared.Profil)

local evenement = Instance.new("BindableEvent")

local EtatClient = {
	donnees = nil :: Profil.Donnees?,
	Change = evenement.Event, -- (donnees)
}

ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Etat").OnClientEvent:Connect(function(donnees)
	EtatClient.donnees = donnees
	evenement:Fire(donnees)
end)

-- Appelle `rappel(donnees)` maintenant si l'état est déjà connu, puis à chaque changement.
function EtatClient.suivre(rappel: (Profil.Donnees) -> ())
	if EtatClient.donnees then
		task.spawn(rappel, EtatClient.donnees)
	end
	EtatClient.Change:Connect(rappel)
end

return EtatClient
