--!strict
-- Charge un module de src/Shared hors de Studio (Lune), en simulant `script.Parent.X`
-- pour que les modules gardent leurs require relatifs Roblox.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local Loader = {}

local cache: { [string]: any } = {}

-- Charge le module `name` du dossier `root` (par défaut "src/Shared", depuis la racine du dépôt).
function Loader.load(name: string, root: string?): any
	local dir = root or "src/Shared"
	local path = `{dir}/{name}.luau`
	if cache[path] ~= nil then
		return cache[path]
	end

	-- Faux `script` : Parent[X] désigne le module X du même dossier.
	local parent = setmetatable({}, {
		__index = function(_, child: string)
			return { __module = child, __root = dir }
		end,
	})
	local fakeScript = { Name = name, Parent = parent }

	local function fakeRequire(target: any): any
		assert(type(target) == "table" and target.__module, `require non géré dans {path}`)
		return Loader.load(target.__module, target.__root)
	end

	local chunk = luau.load(fs.readFile(path), {
		debugName = path,
		environment = { script = fakeScript, require = fakeRequire },
	})
	local result = chunk()
	cache[path] = result
	return result
end

return Loader
