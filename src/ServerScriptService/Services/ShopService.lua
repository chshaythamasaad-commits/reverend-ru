local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local InventoryService = require(script.Parent.InventoryService)

local ShopService = {}

local function getCatalog(shopId)
	if type(shopId) == "string" and Constants.ShopCatalog[shopId] then
		return Constants.ShopCatalog[shopId]
	end

	return nil
end

local function getShopItem(shopId, itemId)
	local catalog = getCatalog(shopId)
	if not catalog then
		return nil
	end

	for _, item in ipairs(catalog.Items or {}) do
		if item.Id == itemId then
			return item
		end
	end

	return nil
end

function ShopService.Purchase(profile, shopId, itemId, appendLog)
	local shopItem = getShopItem(shopId, itemId)
	if not shopItem then
		appendLog(profile, "The shopkeeper does not recognize that request.", Constants.MessageCategories.System)
		return false
	end

	local copperCost = shopItem.Copper or 0
	local stoneCost = shopItem.SpiritStones or 0

	if (profile.Inventory.Copper or 0) < copperCost then
		appendLog(profile, "Not enough copper for that purchase.", Constants.MessageCategories.System)
		return false
	end

	if (profile.Inventory.SpiritStones or 0) < stoneCost then
		appendLog(profile, "Not enough spirit stones for that purchase.", Constants.MessageCategories.System)
		return false
	end

	InventoryService.AddItem(profile, Constants.InventoryItems.Copper, -copperCost)
	if stoneCost > 0 then
		InventoryService.AddItem(profile, Constants.InventoryItems.SpiritStones, -stoneCost)
	end

	local requestedAmount = math.max(1, math.floor(tonumber(shopItem.Amount) or 1))
	local added = InventoryService.AddItem(profile, shopItem.ItemName, requestedAmount)
	if added < requestedAmount then
		if added > 0 then
			InventoryService.AddItem(profile, shopItem.ItemName, -added)
		end
		InventoryService.AddItem(profile, Constants.InventoryItems.Copper, copperCost)
		if stoneCost > 0 then
			InventoryService.AddItem(profile, Constants.InventoryItems.SpiritStones, stoneCost)
		end
		appendLog(profile, "Your pack is too full for that purchase.", Constants.MessageCategories.System)
		return false
	end

	appendLog(profile, `You buy {added} {shopItem.ItemName}.`, Constants.MessageCategories.Reward)
	return true
end

function ShopService.CreateClientState()
	return {
		Catalog = Constants.ShopCatalog,
		Items = Constants.ShopItems,
	}
end

return ShopService
