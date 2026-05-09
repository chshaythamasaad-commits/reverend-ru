local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local CultivationService = require(script.Parent.CultivationService)
local PhysiqueService = require(script.Parent.PhysiqueService)

local ApertureService = {}

local function clamp(value, minimum, maximum)
	return math.max(minimum, math.min(maximum, value))
end

local function getStage(profile)
	return Constants.CultivationPath[profile.CultivationPathIndex or 1] or Constants.CultivationPath[1]
end

local function getPhase(stage)
	if string.find(stage.Name, "Middle") then
		return "Middle"
	elseif string.find(stage.Name, "Upper") then
		return "Upper"
	elseif string.find(stage.Name, "Peak") then
		return "Peak"
	end

	return "Initial"
end

local function getCultivationOption(mode)
	return Constants.CultivationOptions[mode] or Constants.CultivationOptions.Short
end

local function getFatigueCost(profile, option)
	local modifiers = PhysiqueService.GetModifiers(profile)
	return math.max(0, math.floor((option.Fatigue or 0) * (modifiers.Fatigue or 1) + 0.5))
end

function ApertureService.GetWallState(profile)
	local stage = getStage(profile)
	if profile.Aperture ~= Constants.Aperture.Awakened then
		return "sealed mortal aperture walls", "The aperture is still dark and unawakened."
	end

	local phase = getPhase(stage)
	if stage.Rank == 1 then
		if phase == "Middle" then
			return "thickening water membrane walls", "Green copper essence repeatedly washes the aperture walls."
		elseif phase == "Upper" then
			return "dense stable aperture walls", "The walls answer essence pressure with a steadier ring."
		elseif phase == "Peak" then
			return "condensed peak membrane walls", "Condensation nears completion before the next rank pressure."
		end

		return "thin green copper aperture walls", "Weak walls ripple whenever essence gathers."
	elseif stage.Rank == 2 then
		return `{string.lower(phase)} red steel aperture walls`, "Red steel essence presses against a hotter, stronger vessel."
	elseif stage.Rank == 3 then
		return `{string.lower(phase)} white silver aperture walls`, "White silver essence moves with a cold internal shine."
	elseif stage.Rank >= 4 then
		return "light gold aperture walls", "Yellow gold pressure has only begun to settle in this prototype."
	end

	return "sealed mortal aperture walls", "The aperture is still dark and unawakened."
end

function ApertureService.GetEssenceState(profile)
	local stage = getStage(profile)
	if stage.Rank <= 0 then
		return {
			Name = "No Primeval Essence",
			Color = Color3.fromRGB(88, 84, 76),
		}
	end

	local phase = getPhase(stage)
	local rankStates = Constants.EssenceStates[stage.Rank] or Constants.EssenceStates[1]
	return rankStates[phase] or rankStates.Initial
end

function ApertureService.GetClientState(profile)
	PhysiqueService.Ensure(profile)
	local wallState, wallDescription = ApertureService.GetWallState(profile)
	local essence = ApertureService.GetEssenceState(profile)
	local maxEssence = profile.MaxPrimevalEssence or 0
	local currentEssence = profile.PrimevalEssence or 0

	return {
		Grade = profile.ApertureGrade,
		WallState = wallState,
		WallDescription = wallDescription,
		EssenceName = essence.Name,
		EssenceColor = essence.Color,
		PrimevalEssence = currentEssence,
		MaxPrimevalEssence = maxEssence,
		EssenceFill = maxEssence > 0 and currentEssence / maxEssence or 0,
		EssenceRecovery = profile.EssenceRecovery or 0,
		Stability = profile.ApertureStability or 0.42,
		Instability = profile.ApertureInstability or 0.08,
		CrackIntensity = clamp((profile.ApertureInstability or 0.08) - (profile.ApertureStability or 0.42) * 0.18, 0, 1),
	}
end

function ApertureService.CanCultivate(profile, mode)
	PhysiqueService.Ensure(profile)

	local option = getCultivationOption(mode)
	if profile.Energy < (option.Energy or 0) then
		return false, "Your body lacks the energy to sit steadily."
	end

	if profile.Fatigue + getFatigueCost(profile, option) > profile.MaxFatigue then
		return false, "Fatigue pressure would scatter the session."
	end

	return true, nil
end

function ApertureService.Cultivate(profile, mode, appendLog)
	PhysiqueService.Ensure(profile)

	local option = getCultivationOption(mode)
	local canCultivate, reason = ApertureService.CanCultivate(profile, mode)
	if not canCultivate then
		appendLog(profile, `Cultivation refused: {reason}`, Constants.MessageCategories.Cultivation)
		return false
	end

	local modifiers = PhysiqueService.GetModifiers(profile)
	local fatigueRatio = profile.Fatigue / math.max(1, profile.MaxFatigue)
	local fatigueMultiplier = clamp(1 - fatigueRatio * 0.42, 0.58, 1)
	local moraleMultiplier = clamp(0.75 + profile.Morale / 180, 0.75, 1.3)
	local stabilityMultiplier = clamp(0.72 + (profile.ApertureStability or 0.42), 0.72, 1.55)
	local restedMultiplier = (profile.WellRestedUntil or 0) > os.time() and 1.12 or 1
	local gainMultiplier = modifiers.Cultivation * fatigueMultiplier * moraleMultiplier * stabilityMultiplier * restedMultiplier
	local progressGain = math.max(1, math.floor(option.Progress * gainMultiplier + 0.5))

	profile.Energy = clamp(profile.Energy - option.Energy, 0, profile.MaxEnergy)
	profile.Fatigue = clamp(profile.Fatigue + getFatigueCost(profile, option), 0, profile.MaxFatigue)

	if profile.Aperture == Constants.Aperture.Awakened then
		local essenceGain = math.max(1, math.floor(option.Essence * modifiers.Recovery * restedMultiplier + 0.5))
		profile.PrimevalEssence = clamp((profile.PrimevalEssence or 0) + essenceGain, 0, profile.MaxPrimevalEssence or 0)
		profile.ApertureStability = clamp((profile.ApertureStability or 0.42) + option.Stability + (modifiers.Breakthrough or 0) * 0.08, 0.16, 0.98)
	else
		progressGain = math.max(1, math.floor(progressGain * 0.82))
		profile.ApertureStability = clamp((profile.ApertureStability or 0.42) + option.Stability * 0.5, 0.16, 0.9)
	end

	CultivationService.AddProgress(profile, progressGain)

	local instabilityPressure = math.max(0, option.Instability + (modifiers.Instability or 0) * (mode == "Forced" and 0.55 or 0.25))
	if mode == "Forced" or math.random() < instabilityPressure then
		profile.ApertureInstability = clamp((profile.ApertureInstability or 0.08) + instabilityPressure, 0, 1)
	else
		profile.ApertureInstability = clamp((profile.ApertureInstability or 0.08) - 0.015, 0, 1)
	end

	if mode == "Forced" and math.random() < 0.22 + (profile.ApertureInstability or 0) * 0.2 then
		local injury = math.random(3, 8)
		profile.Health = clamp(profile.Health - injury, 1, profile.MaxHealth)
		appendLog(profile, `You force essence through a harsh cycle. The aperture trembles and your body loses {injury} health.`, Constants.MessageCategories.Danger)
	elseif mode == "Long" and math.random() < 0.18 then
		profile.Morale = clamp(profile.Morale + 3, 0, 100)
		appendLog(profile, `A quiet insight passes through the cycle before fading. Foundation deepens by {progressGain}.`, Constants.MessageCategories.Cultivation)
	else
		appendLog(profile, `{option.Description} Foundation deepens by {progressGain}.`, Constants.MessageCategories.Cultivation)
	end

	return true
end

return ApertureService
