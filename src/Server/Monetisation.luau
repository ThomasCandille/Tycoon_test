--!strict
-- Achats Robux. Le client demande un achat (remote « AcheterRobux » avec la clé du GamePass ou du produit) ; le serveur
-- vérifie qu'il peut être proposé, ouvre la fenêtre d'achat, et n'accorde rien tant que Roblox n'a pas confirmé :
-- - GamePass : possession vérifiée à chaque connexion (UserOwnsGamePassAsync) et à la fin d'un achat ;
-- - produits : reçu traité une seule fois (noté dans la sauvegarde avec le contenu), et confirmé à Roblox seulement
--   une fois la sauvegarde faite.
-- Aussi : vente à distance (remote « VendreDistance ») pour le GamePass « Collecte et vente à distance ».
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MonetisationConfig = require(ReplicatedStorage.Shared.MonetisationConfig)
local Profil = require(ReplicatedStorage.Shared.Profil)
local Bourse = require(script.Parent.Bourse)
local Donnees = require(script.Parent.Donnees)
local creerRemote = require(script.Parent.Remotes)

local Monetisation = {}

local ATTENTE_SAUVEGARDE = 30 -- secondes max pour qu'un reçu soit sauvegardé avant de le confirmer

-- Produit Robux par identifiant Roblox.
local produitsParId: { [number]: MonetisationConfig.Produit } = {}
for _, produit in MonetisationConfig.Produits do
	if produit.id ~= 0 then
		produitsParId[produit.id] = produit
	end
end

-- Met à jour les GamePass possédés. Une vérification qui échoue ne retire jamais un GamePass (« inconnu »).
local function rafraichirGamePass(player: Player, donnees: Profil.Donnees)
	for cle, pass in MonetisationConfig.GamePass do
		if pass.id ~= 0 then
			local ok, possede =
				pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, pass.id)
			if ok then
				donnees.gamepass[cle] = possede == true
			else
				warn(`Vérification du GamePass {cle} impossible pour {player.Name} : {possede}`)
			end
		end
	end
end

-- Le reçu `recu` est-il dans la dernière sauvegarde du profil ?
local function recuSauvegarde(profil: any, recu: string): boolean
	local sauvegarde = profil.LastSavedData
	return sauvegarde ~= nil and sauvegarde.recus ~= nil and table.find(sauvegarde.recus, recu) ~= nil
end

-- Traitement des reçus des produits Robux (un seul gestionnaire pour tout le jeu).
local function traiterRecu(info): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(info.PlayerId)
	local produit = produitsParId[info.ProductId]
	if produit == nil then
		warn(`Reçu pour un produit inconnu : {info.ProductId}`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local profil = player and Donnees.profil(player)
	if player == nil or profil == nil or not profil:IsActive() then
		return Enum.ProductPurchaseDecision.NotProcessedYet -- reproposé à sa prochaine connexion
	end
	local recu = tostring(info.PurchaseId)
	if Profil.attribuerRecu(profil.Data, recu, produit, workspace:GetServerTimeNow()) then
		Donnees.publier(player)
		Donnees.notifier(player, { type = "achat", nom = produit.nom })
	end
	-- Confirmer seulement une fois le reçu (et son contenu) sauvegardés.
	profil:Save()
	local debut = os.clock()
	while not recuSauvegarde(profil, recu) and os.clock() - debut < ATTENTE_SAUVEGARDE and profil:IsActive() do
		task.wait(0.5)
	end
	return if recuSauvegarde(profil, recu)
		then Enum.ProductPurchaseDecision.PurchaseGranted
		else Enum.ProductPurchaseDecision.NotProcessedYet
end

-- Ouvre la fenêtre d'achat demandée par le client, si l'achat peut être proposé.
local function demanderAchat(player: Player, cle: unknown)
	local donnees = Donnees.de(player)
	if donnees == nil or typeof(cle) ~= "string" then
		return
	end
	local pass = MonetisationConfig.GamePass[cle]
	if pass then
		if pass.id ~= 0 and not donnees.gamepass[cle] then
			MarketplaceService:PromptGamePassPurchase(player, pass.id)
		end
		return
	end
	local produit = MonetisationConfig.Produits[cle]
	if produit and produit.id ~= 0 and Profil.produitDisponible(donnees, produit) then
		MarketplaceService:PromptProductPurchase(player, produit.id)
	end
end

-- Collecte puis vend tout, au cours actuel, depuis n'importe où (GamePass « Collecte et vente à distance »).
local function vendreDistance(player: Player)
	local donnees = Donnees.de(player)
	if donnees == nil or not donnees.gamepass.VenteDistance then
		return
	end
	Profil.collecter(donnees)
	player:SetAttribute("Collecteur", 0)
	if Profil.vendre(donnees, Bourse.cours()) > 0 then
		Donnees.publier(player)
	end
end

function Monetisation.demarrer()
	Donnees.avantGains = rafraichirGamePass
	MarketplaceService.ProcessReceipt = traiterRecu
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, achete)
		local donnees = Donnees.de(player)
		if not achete or donnees == nil then
			return
		end
		for cle, pass in MonetisationConfig.GamePass do
			if pass.id == passId then
				donnees.gamepass[cle] = true
				Donnees.publier(player)
				Donnees.notifier(player, { type = "achat", nom = pass.nom })
			end
		end
	end)
	creerRemote("AcheterRobux").OnServerEvent:Connect(demanderAchat)
	creerRemote("VendreDistance").OnServerEvent:Connect(vendreDistance)
end

return Monetisation
