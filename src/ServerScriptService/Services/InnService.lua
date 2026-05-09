local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local GuService = require(script.Parent.GuService)
local InventoryService = require(script.Parent.InventoryService)
local PhysiqueService = require(script.Parent.PhysiqueService)

local InnService = {}

local function clamp(value, minimum, maximum)
	return math.max(minimum, math.min(maximum, value))
end

local function getOption(optionId)
	if type(optionId) == "string" and Constants.InnOptions[optionId] then
		return optionId, Constants.InnOptions[optionId]
	end

	return "StreetRest", Constants.InnOptions.StreetRest
end

local function canPay(profile, option)
	if (profile.Inventory[Constants.InventoryItems.Copper] or 0) < (option.Copper or 0) then
		return false, "Not enough copper."
	end

	if (profile.Inventory[Constants.InventoryItems.SpiritStones] or 0) < (option.SpiritStones or 0) then
		return false, "Not enough spirit stones."
	end

	return true, nil
end

function InnService.CanRest(profile, optionId)
	local _, option = getOption(optionId)
	return canPay(profile, option)
end

function InnService.Rest(profile, optionId, appendLog)
	local normalizedOptionId, option = getOption(optionId)
	local canAfford, reason = canPay(profile, option)
	if not canAfford then
		appendLog(profile, `Rest refused: {reason}`, Constants.MessageCategories.System)
		return false
	end

	local guModifiers = GuService.GetCombinedModifiers(profile)
	local physiqueModifiers = PhysiqueService.GetModifiers(profile)
	local outdoorBonus = normalizedOptionId == "StreetRest" and (guModifiers.OutdoorRestBonus or 0) or 0
	local restMultiplier = 1 + outdoorBonus
	local penaltyMultiplier = math.max(0.25, 1 - outdoorBonus)

	InventoryService.AddItem(profile, Constants.InventoryItems.Copper, -(option.Copper or 0))
	if (option.SpiritStones or 0) > 0 then
		InventoryService.AddItem(profile, Constants.InventoryItems.SpiritStones, -option.SpiritStones)
	end

	profile.Energy = clamp(profile.Energy + math.floor((option.Energy or 0) * restMultiplier), 0, profile.MaxEnergy)
	profile.Fatigue = clamp(profile.Fatigue + math.floor((option.Fatigue or 0) * restMultiplier), 0, profile.MaxFatigue)

	local healthChange = option.Health or 0
	if healthChange >= 0 then
		healthChange = math.floor(healthChange * (physiqueModifiers.HealthRecovery or 1) * restMultiplier)
	else
		healthChange = math.ceil(healthChange * penaltyMultiplier)
	end

	local moraleChange = option.Morale or 0
	if moraleChange >= 0 then
		moraleChange = math.floor(moraleChange * (physiqueModifiers.MoraleRecovery or 1) * restMultiplier)
	else
		moraleChange = math.ceil(moraleChange * penaltyMultiplier)
	end

	profile.Health = clamp(profile.Health + healthChange, 1, profile.MaxHealth)
	profile.Morale = clamp(profile.Morale + moraleChange, 0, 100)

	if profile.MaxPrimevalEssence and profile.MaxPrimevalEssence > 0 then
		local essenceRecovery = math.floor((profile.EssenceRecovery or 0) * (normalizedOptionId == "StreetRest" and 0.4 or 1.1) + (option.Energy or 0) * 0.18)
		profile.PrimevalEssence = clamp((profile.PrimevalEssence or 0) + essenceRecovery, 0, profile.MaxPrimevalEssence)
	end

	local theftChance = math.max(0, (option.TheftChance or 0) - outdoorBonus * 0.12)
	if theftChance > 0 and math.random() < theftChance then
		local stolen = math.min(profile.Inventory.Copper or 0, math.random(1, 6))
		InventoryService.AddItem(profile, Constants.InventoryItems.Copper, -stolen)
		appendLog(profile, `A rough hand finds your pouch while you sleep. {stolen} copper is gone.`, Constants.MessageCategories.Danger)
	end

	local dangerChance = math.max(0, (option.DangerChance or 0) - outdoorBonus * 0.14)
	if dangerChance > 0 and math.random() < dangerChance then
		local damage = math.random(2, 7)
		profile.Health = clamp(profile.Health - damage, 1, profile.MaxHealth)
		profile.Fatigue = clamp(profile.Fatigue + 5, 0, profile.MaxFatigue)
		appendLog(profile, `Street sleep turns ugly. You wake bruised for {damage} damage.`, Constants.MessageCategories.Danger)
	end

	if (option.WellRestedChance or 0) > 0 and math.random() < option.WellRestedChance then
		profile.WellRestedUntil = os.time() + 600
		appendLog(profile, "The room is quiet enough that your next cultivation cycle feels cleaner.", Constants.MessageCategories.Reward)
	end

	if normalizedOptionId == "StreetRest" and outdoorBonus > 0 then
		appendLog(profile, "A resting Gu softens the worst of sleeping outside.", Constants.MessageCategories.Cultivation)
	end

	appendLog(profile, `{option.Label}: {option.Description}`, Constants.MessageCategories.System)
	return true
end

function InnService.CreateClientState()
	return {
		Options = Constants.InnOptions,
	}
end

return InnService
