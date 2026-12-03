--!strict
-- Lanceur de tests hors Studio : `lune run tests/run`.
-- Chaque fichier `*.spec.luau` de tests/ (sous-dossiers compris) renvoie une table { [nom du test] = fonction }.
-- Un test échoue s'il lève une erreur. Code de sortie 1 si au moins un test échoue.

local fs = require("@lune/fs")
local process = require("@lune/process")

type Spec = { [string]: () -> () }

-- Liste récursivement les fichiers de spec, triés pour un ordre stable.
local function listerSpecs(dossier: string, resultat: { string })
	local noms = fs.readDir(dossier)
	table.sort(noms)
	for _, nom in noms do
		local chemin = dossier .. "/" .. nom
		if fs.isDir(chemin) then
			listerSpecs(chemin, resultat)
		elseif string.match(nom, "%.spec%.luau$") then
			table.insert(resultat, chemin)
		end
	end
end

local specs = {}
listerSpecs("tests", specs)

local reussis, echecs = 0, 0
for _, chemin in specs do
	-- Les require par chaîne sont relatifs à ce fichier (tests/run.luau).
	local spec = (require :: any)("./" .. string.sub(string.gsub(chemin, "%.luau$", ""), #"tests/" + 1)) :: Spec
	local noms = {}
	for nom in spec do
		table.insert(noms, nom)
	end
	table.sort(noms)
	for _, nom in noms do
		local ok, err = pcall(spec[nom])
		if ok then
			reussis += 1
		else
			echecs += 1
			print(`ÉCHEC  {chemin} > {nom}\n       {err}`)
		end
	end
end

print(`{reussis} réussi(s), {echecs} échec(s), {#specs} fichier(s)`)
if echecs > 0 or #specs == 0 then
	process.exit(1)
end
