local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local PhysiqueService = require(script.Parent.PhysiqueService)

local CultivationService = {}

local function clamp(value, minimum, maximum)
	return math.max(minimum, math.min(maximum, value))
end

local function getStage(index)
	return Constants.CultivationPath[index or 1] or Constants.CultivationPath[1]
end

local function getNextStage(profile)
	return Constants.CultivationPath[(profile.CultivationPathIndex or 1) + 1]
end

local function getBreakthroughCosts(profile, currentStage, nextStage)
	if currentStage.Id == "Mortal" then
		return {
			Energy = 34,
			PrimevalEssence = 0,
		}
	end

	local rank = nextStage.Rank or 1
	return {
		Energy = 28 + rank * 8,
		PrimevalEssence = math.floor((profile.MaxPrimevalEssence or 0) * math.min(0.42, 0.22 + rank * 0.05)),
	}
end

local function hasCosts(profile, costs)
	if costs.Energy and profile.Energy < costs.Energy then
		return false, "Energy is too low."
	end

	for itemName, amount in pairs(costs) do
		if itemName == "PrimevalEssence" then
			if (profile.PrimevalEssence or 0) < amount then
				return false, "Primeval Essence is too thin."
			end
		elseif itemName ~= "Energy" and (profile.Inventory[itemName] or 0) < amount then
			return false, `Need {amount} {itemName}.`
		end
	end

	return true, nil
end

local function payCosts(profile, costs)
	if costs.Energy then
		profile.Energy = clamp(profile.Energy - costs.Energy, 0, profile.MaxEnergy)
	end

	for itemName, amount in pairs(costs) do
		if itemName == "PrimevalEssence" then
			profile.PrimevalEssence = clamp((profile.PrimevalEssence or 0) - amount, 0, profile.MaxPrimevalEssence or 0)
		elseif itemName ~= "Energy" then
			profile.Inventory[itemName] = math.max(0, (profile.Inventory[itemName] or 0) - amount)
		end
	end
end

function CultivationService.Ensure(profile)
	profile.CultivationPathIndex = profile.CultivationPathIndex or 1
	local stage = getStage(profile.CultivationPathIndex)
	profile.CultivationStageName = stage.Name

	if stage.Rank > 0 then
		profile.Realm = stage.Name
	elseif not profile.Realm then
		profile.Realm = Constants.Realms.MortalEarly
	end

	if stage.Rank > 0 and profile.Aperture ~= Constants.Aperture.Awakened then
		profile.Aperture = Constants.Aperture.Awakened
	end

	if stage.Essence and stage.Essence > (profile.MaxPrimevalEssence or 0) then
		profile.MaxPrimevalEssence = stage.Essence
		profile.PrimevalEssence = math.max(profile.PrimevalEssence or 0, math.floor(stage.Essence * 0.65))
	end

	return stage
end

function CultivationService.GetCurrentStage(profile)
	return CultivationService.Ensure(profile)
end

function CultivationService.GetNextStage(profile)
	CultivationService.Ensure(profile)
	return getNextStage(profile)
end

function CultivationService.GetThreshold(profile)
	return CultivationService.GetCurrentStage(profile).Threshold or 0
end

function CultivationService.AddProgress(profile, amount)
	local stage = CultivationService.GetCurrentStage(profile)
	if stage.Threshold <= 0 then
		return
	end

	profile.CultivationProgress = clamp(profile.CultivationProgress + amount, 0, stage.Threshold)
end

function CultivationService.CanBreakthrough(profile)
	local stage = CultivationService.GetCurrentStage(profile)
	local nextStage = getNextStage(profile)

	if not nextStage then
		return false, "No further stage is prepared in this prototype."
	end

	if stage.Threshold <= 0 or profile.CultivationProgress < stage.Threshold then
		return false, "Foundation is not ready."
	end

	if profile.Fatigue > 70 then
		return false, "Fatigue is too heavy."
	end

	if profile.Health < math.floor(profile.MaxHealth * 0.55) then
		return false, "Body is too wounded."
	end

	if profile.Morale < 18 then
		return false, "Morale is too shaken to hold the internal pressure."
	end

	if (profile.ApertureStability or 0.42) < 0.24 then
		return false, "Aperture walls are too unstable."
	end

	if (profile.ApertureInstability or 0.08) > 0.78 then
		return false, "Aperture pressure is too chaotic."
	end

	if nextStage.Rank >= 2 and (profile.PrimevalEssence or 0) < math.floor((profile.MaxPrimevalEssence or 0) * 0.6) then
		return false, "Primeval Essence is too thin."
	end

	local hasPreparation, costReason = hasCosts(profile, getBreakthroughCosts(profile, stage, nextStage))
	if not hasPreparation then
		return false, costReason
	end

	return true, nil
end

local function getPreparation(profile, nextStage)
	local physiqueModifiers = PhysiqueService.GetModifiers(profile)
	local body = (profile.Health / math.max(1, profile.MaxHealth)) * 0.18
	local calm = ((profile.MaxFatigue - profile.Fatigue) / math.max(1, profile.MaxFatigue)) * 0.2
	local morale = (profile.Morale / 100) * 0.12
	local essence = profile.MaxPrimevalEssence > 0 and (profile.PrimevalEssence / profile.MaxPrimevalEssence) * 0.18 or 0.08
	local aperture = (profile.ApertureStability or 0.42) * 0.16
	local stats = ((profile.Stats.Spirit or 0) + (profile.Stats.Vitality or 0) + (profile.Stats.Luck or 0)) * 0.01
	local instability = (profile.ApertureInstability or 0.08) * 0.16

	return body + calm + morale + essence + aperture + stats + (physiqueModifiers.Breakthrough or 0) - instability
end

function CultivationService.AttemptBreakthrough(profile, appendLog)
	local canBreakthrough, reason = CultivationService.CanBreakthrough(profile)
	if not canBreakthrough then
		appendLog(profile, `Breakthrough refused: {reason}`, Constants.MessageCategories.Cultivation)
		return false
	end

	local currentStage = CultivationService.GetCurrentStage(profile)
	local nextStage = getNextStage(profile)
	payCosts(profile, getBreakthroughCosts(profile, currentStage, nextStage))
	local preparation = getPreparation(profile, nextStage)
	local difficulty = nextStage.Difficulty or 1
	local roll = math.random()
	local success = roll + preparation >= difficulty

	if success then
		profile.CultivationPathIndex += 1
		profile.CultivationProgress = 0
		CultivationService.Ensure(profile)
		profile.Fatigue = clamp(profile.Fatigue + 18 + nextStage.Rank * 4, 0, profile.MaxFatigue)
		profile.Morale = clamp(profile.Morale + 8, 0, 100)
		profile.ApertureStability = clamp((profile.ApertureStability or 0.42) + 0.06 + nextStage.Rank * 0.01, 0.25, 0.96)
		profile.ApertureInstability = clamp((profile.ApertureInstability or 0.08) - 0.08, 0, 1)

		if currentStage.Id == "Mortal" then
			appendLog(profile, "The aperture opens like a dark well inside you. Mortal life is behind you now.", Constants.MessageCategories.Cultivation)
		elseif string.find(nextStage.Name, "Middle") then
			appendLog(profile, "Polished primeval essence feeds the aperture walls until a thicker water membrane reforms around your foundation.", Constants.MessageCategories.Cultivation)
		elseif string.find(nextStage.Name, "Upper") then
			appendLog(profile, "The aperture walls shudder, strengthen, and settle into a clearer, more stable pressure.", Constants.MessageCategories.Cultivation)
		elseif string.find(nextStage.Name, "Peak") then
			appendLog(profile, "Condensation nears completion. The aperture walls hold like a vessel filled to its limit.", Constants.MessageCategories.Cultivation)
		else
			appendLog(profile, `A quiet pressure breaks. You stabilize at {nextStage.Name}.`, Constants.MessageCategories.Cultivation)
		end

		return true
	end

	profile.CultivationProgress = math.floor(currentStage.Threshold * 0.55)
	profile.Fatigue = clamp(profile.Fatigue + 22 + nextStage.Rank * 5, 0, profile.MaxFatigue)
	profile.Morale = clamp(profile.Morale - 6, 0, 100)
	profile.ApertureStability = clamp((profile.ApertureStability or 0.42) - 0.04, 0.18, 0.96)
	profile.ApertureInstability = clamp((profile.ApertureInstability or 0.08) + 0.09, 0, 1)
	appendLog(profile, "The breakthrough pressure scatters. Your foundation survives, but the attempt leaves cracks of exhaustion.", Constants.MessageCategories.Danger)

	return false
end

function CultivationService.GetClientState(profile)
	local stage = CultivationService.GetCurrentStage(profile)
	local nextStage = getNextStage(profile)
	local canBreakthrough, reason = CultivationService.CanBreakthrough(profile)

	return {
		Current = stage,
		Next = nextStage,
		Threshold = stage.Threshold,
		CanBreakthrough = canBreakthrough,
		BreakthroughReason = reason,
		BreakthroughCosts = nextStage and getBreakthroughCosts(profile, stage, nextStage) or {},
		Preparation = nextStage and getPreparation(profile, nextStage) or 0,
	}
end

return CultivationService
