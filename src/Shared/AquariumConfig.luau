--!strict
-- Places de l'aquarium (GDD, annexe « Équilibrage » > Aquarium).

return {
	PlacesDepart = 2,
	TailleInventaire = 100, -- animaux possédés au maximum (aquarium compris)
	-- Prix de chaque place achetée en monnaie du jeu, indexé par numéro de place (3e à 10e).
	PrixPlaces = {
		[3] = 6_000,
		[4] = 30_000,
		[5] = 80_000,
		[6] = 240_000,
		[7] = 800_000,
		[8] = 3_000_000,
		[9] = 10_000_000,
		[10] = 30_000_000,
	} :: { [number]: number },
}
