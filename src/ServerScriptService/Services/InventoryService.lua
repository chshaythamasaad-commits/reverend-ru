local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)

local InventoryService = {}

function InventoryService.GetInventoryTab(itemName)
	local definition = Constants.ItemDefinitions[itemName]
	if definition and definition.Category == Constants.ItemCategories.Gu then
		return "Gu"
	end

	if definition and (
		definition.Category == Constants.ItemCategories.Materials
			or definition.Category == Constants.ItemCategories.Herbs
			or definition.Category == Constants.ItemCategories.Ore
	) then
		return "Materials"
	end

	return "Other"
end

function InventoryService.GetItemWeight(itemName)
	local definition = Constants.ItemDefinitions[itemName]
	if definition and definition.Category == Constants.ItemCategories.Gu then
		return 0
	end

	for _, material in pairs(Constants.MaterialDefinitions) do
		if material.DisplayName == itemName then
			return material.Weight
		end
	end

	if not definition then
		return 1
	end

	if definition.Category == Constants.ItemCategories.Currency then
		return 0.01
	elseif definition.Category == Constants.ItemCategories.Ore then
		return 2
	elseif definition.Category == Constants.ItemCategories.Food then
		return 1
	end

	return 0.6
end

function InventoryService.GetCarryWeight(profile)
	local weight = 0

	for itemName, amount in pairs(profile.Inventory) do
		weight += InventoryService.GetItemWeight(itemName) * amount
	end

	return weight
end

function InventoryService.AddItem(profile, itemName, amount)
	profile.Inventory[itemName] = profile.Inventory[itemName] or 0

	if amount > 0 then
		local itemWeight = InventoryService.GetItemWeight(itemName)
		local maxWeight = profile.MaxCarryWeight or Constants.MaxCarryWeight
		local room = math.max(0, maxWeight - InventoryService.GetCarryWeight(profile))
		local allowed = itemWeight <= 0 and amount or math.min(amount, math.floor(room / itemWeight))

		if allowed <= 0 then
			return 0
		end

		profile.Inventory[itemName] += allowed
		return allowed
	end

	local removed = math.min(math.abs(amount), profile.Inventory[itemName])
	profile.Inventory[itemName] -= removed
	return -removed
end

function InventoryService.CreateClientState(profile)
	local tabs = {
		Gu = {},
		Materials = {},
		Other = {},
	}

	for itemName, amount in pairs(profile.Inventory) do
		if amount > 0 then
			table.insert(tabs[InventoryService.GetInventoryTab(itemName)], itemName)
		end
	end

	for _, items in pairs(tabs) do
		table.sort(items)
	end

	return {
		Tabs = tabs,
		CarryWeight = InventoryService.GetCarryWeight(profile),
		MaxCarryWeight = profile.MaxCarryWeight or Constants.MaxCarryWeight,
	}
end

return InventoryService
