--!strict
-- Vérifie que le lanceur exécute les tests et que les échecs sont bien détectés.

return {
	["un test qui réussit"] = function()
		assert(1 + 1 == 2, "1 + 1 devrait valoir 2")
	end,

	["une erreur est détectée"] = function()
		local ok = pcall(function()
			error("échec volontaire")
		end)
		assert(not ok, "pcall devrait renvoyer false")
	end,
}
