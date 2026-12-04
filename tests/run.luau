--!strict
-- Lance tous les tests/**/*.spec.luau. Chaque spec renvoie une table { ["nom du test"] = function() ... end }.
-- Code de sortie : 0 tout passe, 1 au moins un échec, 2 aucun test trouvé.
local fs = require("@lune/fs")
local process = require("@lune/process")

-- Liste récursivement les fichiers .spec.luau sous `dir`.
local function findSpecs(dir: string, out: { string })
	for _, entry in fs.readDir(dir) do
		local path = `{dir}/{entry}`
		if fs.isDir(path) then
			findSpecs(path, out)
		elseif string.match(entry, "%.spec%.luau$") then
			table.insert(out, path)
		end
	end
end

local specs = {}
findSpecs("tests", specs)
table.sort(specs)

local passed, failed = 0, 0
for _, path in specs do
	-- require est relatif à ce fichier (tests/run.luau)
	local cases = require(`./{string.sub(path, #"tests/" + 1, -#".luau" - 1)}`) :: { [string]: () -> () }
	for name, case in cases do
		local ok, err = pcall(case)
		if ok then
			passed += 1
		else
			failed += 1
			print(`ÉCHEC  {path} > {name}\n       {err}`)
		end
	end
end

print(`{passed} réussi(s), {failed} échoué(s)`)
if passed + failed == 0 then
	print("Aucun test trouvé")
	process.exit(2)
end
process.exit(if failed > 0 then 1 else 0)
