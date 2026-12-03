--!strict
-- Affichage des montants en abrégé, échelle anglaise (K, M, B, T, Qa, Qi, Sx…). Seul module de formatage du jeu.

local Format = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

-- Abrège `n` (ex. 1 234 567 → "1.23M"), tronqué (jamais arrondi au-dessus) à 3 chiffres significatifs.
function Format.abreger(n: number): string
	if n < 0 then
		return "-" .. Format.abreger(-n)
	end
	local rang = 1
	while n >= 1000 and rang < #SUFFIXES do
		n /= 1000
		rang += 1
	end
	if n >= 1000 then
		return string.format("%.2e", n * 1000 ^ (rang - 1)) -- au-delà de Dc
	end
	local decimales = if rang == 1 or n >= 100 then 0 elseif n >= 10 then 1 else 2
	local facteur = 10 ^ decimales
	-- + 1e-9 : évite que 1.15 devienne 1.14 à cause de l'arrondi des doubles
	local tronque = math.floor(n * facteur + 1e-9) / facteur
	local texte = string.format(`%.{decimales}f`, tronque)
	if decimales > 0 then
		texte = (string.gsub(texte, "%.?0+$", ""))
	end
	return texte .. SUFFIXES[rang]
end

return Format
