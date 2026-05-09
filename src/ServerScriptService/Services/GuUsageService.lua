local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local GuService = require(script.Parent.GuService)

local GuUsageService = {}

local function emptyModifiers()
	return {
		Travel = 1,
		Rare = 0,
		Hidden = 0,
		Inheritance = 0,
		Ore = 0,
		Herb = 0,
		RarePlant = 0,
		Stability = 0,
		BeastOrCold = 0,
		DangerReduction = 0,
		AmbushReduction = 0,
	}
end

local function addMoveModifiers(result, move, scope)
	local modifiers = move[scope] or {}

	for key, value in pairs(modifiers) do
		if key == "Travel" then
			result.Travel *= value
		else
			result[key] = (result[key] or 0) + value
		end
	end
end

local function hasFieldUse(definition)
	return definition.ExploreGatherEfficiency
		or definition.ExplorationLuck
		or definition.InheritanceBonus
		or definition.GatheringEfficiency
		or definition.ExtraMaterialChance
		or definition.DamageReduction
		or definition.TravelFatigueReduction
end

function GuUsageService.SetEnhancement(profile, enhancement, appendLog)
	if type(enhancement) ~= "table" or enhancement.Type == "None" then
		profile.SelectedEnhancement = nil
		appendLog(profile, "You clear your exploration aid.", Constants.MessageCategories.System)
		return true
	end

	if enhancement.Type == "Gu" then
		local definition = GuService.GetDefinition(enhancement.Id)
		if not definition or not GuService.OwnsGu(profile, enhancement.Id) then
			appendLog(profile, "That Gu cannot be prepared.", Constants.MessageCategories.System)
			return false
		end

		if not hasFieldUse(definition) then
			appendLog(profile, `{definition.DisplayName} has no useful field method to prepare.`, Constants.MessageCategories.System)
			return false
		end

		profile.SelectedEnhancement = {
			Type = "Gu",
			Id = enhancement.Id,
			Name = definition.DisplayName,
		}
		appendLog(profile, `{definition.DisplayName} is prepared for your next field action.`, Constants.MessageCategories.Cultivation)
		return true
	elseif enhancement.Type == "KillerMove" then
		if not profile.DiscoveredCombinations or not profile.DiscoveredCombinations[enhancement.Id] then
			appendLog(profile, "That killer move has not been stabilized yet.", Constants.MessageCategories.System)
			return false
		end

		local move = Constants.KillerMoveDefinitions[enhancement.Id]
		if not move or (type(move.Explore) ~= "table" and type(move.Gather) ~= "table") then
			appendLog(profile, "That killer move has no useful field application yet.", Constants.MessageCategories.System)
			return false
		end

		profile.SelectedEnhancement = {
			Type = "KillerMove",
			Id = enhancement.Id,
			Name = enhancement.Id,
		}
		appendLog(profile, `{enhancement.Id} is prepared for your next field action.`, Constants.MessageCategories.Cultivation)
		return true
	end

	return false
end

function GuUsageService.ConsumeForFieldAction(profile, scope, appendLog)
	local result = emptyModifiers()
	local enhancement = profile.SelectedEnhancement

	if type(enhancement) ~= "table" then
		return result
	end

	if enhancement.Type == "Gu" then
		if GuService.UseGu(profile, enhancement.Id, appendLog) then
			local guModifiers = GuService.GetCombinedModifiers(profile)
			result.Hidden += (guModifiers.ExplorationLuck or 1) - 1
			result.Inheritance += ((guModifiers.InheritanceBonus or 1) - 1) * 0.04
			result.Herb += (guModifiers.GatheringEfficiency or 1) - 1
			result.Rare += guModifiers.ExtraMaterialChance or 0
			result.DangerReduction += guModifiers.DamageReduction or 0
			profile.SelectedEnhancement = nil
		end
	elseif enhancement.Type == "KillerMove" then
		local move = Constants.KillerMoveDefinitions[enhancement.Id]
		if move then
			if type(move[scope]) ~= "table" then
				appendLog(profile, `{enhancement.Id} has no useful shape for this action.`, Constants.MessageCategories.System)
				return result
			end

			if (profile.PrimevalEssence or 0) < (move.EssenceCost or 0) then
				appendLog(profile, "Primeval Essence is too thin to support the prepared killer move.", Constants.MessageCategories.Cultivation)
				return result
			end

			profile.PrimevalEssence = math.max(0, profile.PrimevalEssence - (move.EssenceCost or 0))
			profile.Fatigue = math.min(profile.MaxFatigue, profile.Fatigue + (move.Fatigue or 0))
			addMoveModifiers(result, move, scope)
			appendLog(profile, `{enhancement.Id} briefly shapes the road ahead.`, Constants.MessageCategories.Cultivation)
			profile.SelectedEnhancement = nil
		end
	end

	return result
end

function GuUsageService.CreateClientState(profile)
	return {
		Selected = profile.SelectedEnhancement,
	}
end

return GuUsageService
