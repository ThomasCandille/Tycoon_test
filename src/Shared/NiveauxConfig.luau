--!strict
-- Niveaux des animaux (GDD, annexe « Équilibrage » > Niveaux).
-- Prix du niveau suivant = PrixFacteur × production de base de la rareté × PrixCroissance^(niveau − 1).

return {
	MultiplicateurParNiveau = 1.10,
	PrixFacteur = 20,
	PrixCroissance = 1.30,
	NiveauMax = 50,
}
