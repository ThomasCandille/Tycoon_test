--!strict
-- Vérifie que `obtenu == attendu`, avec un message lisible en cas d'échec.
return function(obtenu: any, attendu: any)
	if obtenu ~= attendu then
		error(`obtenu {obtenu}, attendu {attendu}`, 2)
	end
end
