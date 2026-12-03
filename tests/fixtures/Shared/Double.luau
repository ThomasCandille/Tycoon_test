--!strict
-- Module factice qui dépend d'un voisin, comme les modules de src/Shared.
local Base = require(script.Parent.Base)

return { valeur = Base.valeur * 2 }
