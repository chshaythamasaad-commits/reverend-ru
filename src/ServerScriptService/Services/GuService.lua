local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)

local GuService = {}

local function clamp(value, minimum, maximum)
	return math.max(minimum, math.min(maximum, value))
end

local function now()
	return os.time()
end

local function getDefinition(guId)
	if type(guId) ~= "string" then
		return nil
	end

	return Constants.GuDefinitions[guId]
end

local function getPlayerRank(profile)
	local stage = Constants.CultivationPath[profile.CultivationPathIndex or 1] or Constants.CultivationPath[1]
	return stage.Rank or 0
end

local function getScaledEssenceCost(profile, definition)
	local baseCost = definition.PrimevalEssenceCost or 0
	local guRank = definition.Rank or 1
	local playerRank = getPlayerRank(profile)
	local rankGap = guRank - math.max(playerRank, 1)

	if playerRank <= 0 then
		return baseCost
	end

	if rankGap > 0 then
		return math.floor(baseCost * (1 + rankGap * 1.25 + rankGap * rankGap * 0.5) + 0.5)
	elseif rankGap < 0 then
		return math.floor(baseCost * math.max(0.55, 1 + rankGap * 0.16) + 0.5)
	end

	return baseCost
end

local function ensureGuState(profile)
	profile.GuCooldowns = type(profile.GuCooldowns) == "table" and profile.GuCooldowns or {}
	profile.ActiveEffects = type(profile.ActiveEffects) == "table" and profile.ActiveEffects or {}
end

function GuService.GetDefinition(guId)
	return getDefinition(guId)
end

function GuService.OwnsGu(profile, guId)
	local definition = getDefinition(guId)
	if not definition then
		return false
	end

	return (profile.Inventory[definition.InventoryItem] or 0) > 0
end

function GuService.IsEffectActive(profile, guId)
	ensureGuState(profile)

	local effect = profile.ActiveEffects[guId]
	return type(effect) == "table" and (effect.ExpiresAt or 0) > now()
end

function GuService.GetEffect(profile, guId)
	ensureGuState(profile)

	if GuService.IsEffectActive(profile, guId) then
		return profile.ActiveEffects[guId]
	end

	return nil
end

function GuService.ClearExpiredEffects(profile, appendLog)
	ensureGuState(profile)

	local currentTime = now()

	for guId, effect in pairs(profile.ActiveEffects) do
		if type(effect) ~= "table" or (effect.ExpiresAt or 0) <= currentTime then
			if type(effect) == "table" and effect.FatigueAfter then
				profile.Fatigue = clamp(profile.Fatigue + effect.FatigueAfter, 0, profile.MaxFatigue)
				if appendLog then
					appendLog(profile, "A strengthening effect fades and fatigue settles in.", Constants.MessageCategories.System)
				end
			end

			profile.ActiveEffects[guId] = nil
		end
	end
end

function GuService.GetReadyAt(profile, guId)
	ensureGuState(profile)
	return profile.GuCooldowns[guId] or 0
end

function GuService.GetCooldownRemaining(profile, guId)
	return math.max(0, GuService.GetReadyAt(profile, guId) - now())
end

function GuService.GetCombinedModifiers(profile)
	GuService.ClearExpiredEffects(profile)

	local modifiers = {
		StrengthBonus = 0,
		AgilityBonus = 0,
		ExploreGatherEfficiency = 1,
		ExplorationLuck = 1,
		InheritanceBonus = 1,
		GatheringEfficiency = 1,
		ExtraMaterialChance = 0,
		DamageReduction = 0,
		OutdoorRestBonus = 0,
		CarryBonus = 0,
		TravelFatigueReduction = 0,
	}

	for _, effect in pairs(profile.ActiveEffects) do
		if type(effect) == "table" then
			modifiers.StrengthBonus += effect.StrengthBonus or 0
			modifiers.AgilityBonus += effect.AgilityBonus or 0
			modifiers.ExploreGatherEfficiency *= effect.ExploreGatherEfficiency or 1
			modifiers.ExplorationLuck *= effect.ExplorationLuck or 1
			modifiers.InheritanceBonus *= effect.InheritanceBonus or 1
			modifiers.GatheringEfficiency *= effect.GatheringEfficiency or 1
			modifiers.ExtraMaterialChance += effect.ExtraMaterialChance or 0
			modifiers.DamageReduction = math.max(modifiers.DamageReduction, effect.DamageReduction or 0)
			modifiers.OutdoorRestBonus = math.max(modifiers.OutdoorRestBonus, effect.OutdoorRestBonus or 0)
			modifiers.CarryBonus += effect.CarryBonus or 0
			modifiers.TravelFatigueReduction = math.max(modifiers.TravelFatigueReduction, effect.TravelFatigueReduction or 0)
		end
	end

	return modifiers
end

local function buildTimedEffect(definition)
	return {
		ExpiresAt = now() + (definition.Duration or 0),
		StrengthBonus = definition.StrengthBonus,
		AgilityBonus = definition.AgilityBonus,
		ExploreGatherEfficiency = definition.ExploreGatherEfficiency,
		ExplorationLuck = definition.ExplorationLuck,
		InheritanceBonus = definition.InheritanceBonus,
		GatheringEfficiency = definition.GatheringEfficiency,
		ExtraMaterialChance = definition.ExtraMaterialChance,
		DamageReduction = definition.DamageReduction,
		OutdoorRestBonus = definition.OutdoorRestBonus,
		CarryBonus = definition.CarryBonus,
		TravelFatigueReduction = definition.TravelFatigueReduction,
		FatigueAfter = definition.FatigueAfter,
	}
end

function GuService.UseGu(profile, guId, appendLog)
	ensureGuState(profile)
	GuService.ClearExpiredEffects(profile, appendLog)

	local definition = getDefinition(guId)
	if not definition then
		if appendLog then
			appendLog(profile, "Unknown Gu request ignored.", Constants.MessageCategories.System)
		end
		return false
	end

	if not GuService.OwnsGu(profile, guId) then
		if appendLog then
			appendLog(profile, `You do not possess {definition.DisplayName}.`, Constants.MessageCategories.System)
		end
		return false
	end

	if definition.RequiresAwakenedAperture and profile.Aperture ~= Constants.Aperture.Awakened then
		if appendLog then
			appendLog(profile, "Your aperture is unawakened, so the Gu remains still.", Constants.MessageCategories.Cultivation)
		end
		return false
	end

	if GuService.GetCooldownRemaining(profile, guId) > 0 then
		if appendLog then
			appendLog(profile, `{definition.DisplayName} is still recovering.`, Constants.MessageCategories.System)
		end
		return false
	end

	local essenceCost = getScaledEssenceCost(profile, definition)
	local playerRank = getPlayerRank(profile)
	local rankGap = (definition.Rank or 1) - math.max(playerRank, 1)
	local forcedActivation = false

	if essenceCost > 0 and (profile.PrimevalEssence or 0) < essenceCost then
		local available = profile.PrimevalEssence or 0
		if available <= math.max(2, math.floor(essenceCost * 0.15)) then
			if appendLog then
				appendLog(profile, "Primeval Essence is too thin to wake the Gu.", Constants.MessageCategories.Cultivation)
			end
			return false
		end

		forcedActivation = true
		local shortfall = 1 - available / math.max(1, essenceCost)
		profile.PrimevalEssence = 0
		profile.Fatigue = clamp(profile.Fatigue + math.floor(8 + shortfall * 18 + math.max(0, rankGap) * 8), 0, profile.MaxFatigue)
		profile.ApertureInstability = clamp((profile.ApertureInstability or 0.08) + 0.08 + shortfall * 0.16 + math.max(0, rankGap) * 0.08, 0, 1)

		if math.random() < shortfall * 0.45 then
			profile.Health = clamp(profile.Health - math.random(3, 9), 1, profile.MaxHealth)
			if appendLog then
				appendLog(profile, "You forcefully activate the Gu. Your aperture trembles as essence drains violently, and backlash scatters the effect.", Constants.MessageCategories.Danger)
			end
			return false
		end
	elseif essenceCost > 0 then
		profile.PrimevalEssence = clamp((profile.PrimevalEssence or 0) - essenceCost, 0, profile.MaxPrimevalEssence or 0)
	end

	if rankGap > 0 then
		profile.ApertureInstability = clamp((profile.ApertureInstability or 0.08) + rankGap * 0.06, 0, 1)
	end

	if definition.HealthRestore then
		profile.Health = clamp(profile.Health + definition.HealthRestore, 0, profile.MaxHealth)
	end

	if definition.Duration and definition.Duration > 0 then
		profile.ActiveEffects[guId] = buildTimedEffect(definition)
	end

	if definition.IsConsumable then
		profile.Inventory[definition.InventoryItem] = math.max(0, (profile.Inventory[definition.InventoryItem] or 0) - 1)
	else
		profile.GuCooldowns[guId] = now() + definition.Cooldown
	end

	if appendLog then
		if definition.IsConsumable then
			appendLog(profile, `{definition.DisplayName} dissolves into warm medicine.`, Constants.MessageCategories.Reward)
		elseif forcedActivation then
			appendLog(profile, `You forcefully activate {definition.DisplayName}. The aperture shakes, but the Gu answers.`, Constants.MessageCategories.Danger)
		else
			appendLog(profile, `{definition.DisplayName} answers your Primeval Essence.`, Constants.MessageCategories.Cultivation)
		end
	end

	return true
end

function GuService.CreateClientState(profile)
	GuService.ClearExpiredEffects(profile)

	local cooldowns = {}
	local essenceCosts = {}
	local currentTime = now()

	for guId in pairs(Constants.GuDefinitions) do
		cooldowns[guId] = math.max(0, (profile.GuCooldowns[guId] or 0) - currentTime)
		essenceCosts[guId] = GuService.GetScaledEssenceCost(profile, guId)
	end

	return {
		Cooldowns = cooldowns,
		EssenceCosts = essenceCosts,
		ActiveEffects = profile.ActiveEffects,
		Modifiers = GuService.GetCombinedModifiers(profile),
	}
end

function GuService.GetScaledEssenceCost(profile, guId)
	local definition = getDefinition(guId)
	if not definition then
		return 0
	end

	return getScaledEssenceCost(profile, definition)
end

return GuService
