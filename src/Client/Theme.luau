--!strict
-- Couleurs et réglages d'affichage communs à l'UI du client (affichage seulement, aucune valeur d'équilibrage).

local Theme = {}

Theme.Raretes = {
	Commun = { nom = "Commun", couleur = Color3.fromRGB(190, 200, 210) },
	Rare = { nom = "Rare", couleur = Color3.fromRGB(70, 160, 255) },
	Epique = { nom = "Épique", couleur = Color3.fromRGB(180, 90, 255) },
	Legendaire = { nom = "Légendaire", couleur = Color3.fromRGB(255, 190, 40) },
	Mythique = { nom = "Mythique", couleur = Color3.fromRGB(255, 70, 110) },
}

-- Styles des messages (Client/Messages).
Theme.Messages = {
	info = { fond = Color3.fromRGB(25, 45, 75), texte = Color3.fromRGB(240, 245, 255) },
	succes = { fond = Color3.fromRGB(30, 120, 70), texte = Color3.fromRGB(240, 255, 240) },
	erreur = { fond = Color3.fromRGB(150, 40, 50), texte = Color3.fromRGB(255, 235, 235) },
	annonce = { fond = Color3.fromRGB(230, 150, 20), texte = Color3.fromRGB(255, 255, 255) },
}

Theme.Guide = Color3.fromRGB(255, 220, 60) -- flèches et contours du tutoriel

return Theme
