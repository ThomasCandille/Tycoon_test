--!strict
local Loader = require("./Loader")

return {
	["résout require(script.Parent.X)"] = function()
		local Double = Loader.load("Double", "tests/fixtures/Shared")
		assert(Double.valeur == 4, `attendu 4, obtenu {Double.valeur}`)
	end,
}
