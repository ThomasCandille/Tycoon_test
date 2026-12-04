--!strict
local Loader = require("../lib/Loader")

local Format = Loader.load("Format")

local cas = {
	{ 0, "0" },
	{ 999, "999" },
	{ 1000, "1K" },
	{ 1500, "1.5K" },
	{ 12_345, "12.3K" },
	{ 999_999, "999K" },
	{ 1_234_567, "1.23M" },
	{ 2_500_000_000, "2.5B" },
	{ 1e12, "1T" },
	{ 1.15e15, "1.15Qa" },
	{ 4.2e18, "4.2Qi" },
	{ -1500, "-1.5K" },
}

return {
	["abréviations, échelle anglaise"] = function()
		for _, c in cas do
			local obtenu = Format.abreger(c[1])
			assert(obtenu == c[2], `{c[1]} → {obtenu} au lieu de {c[2]}`)
		end
	end,
}
