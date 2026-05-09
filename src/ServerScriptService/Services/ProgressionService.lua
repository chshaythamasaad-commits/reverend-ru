local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local CultivationService = require(script.Parent.CultivationService)
local GuService = require(script.Parent.GuService)
local InventoryService = require(script.Parent.InventoryService)
local PhysiqueService = require(script.Parent.PhysiqueService)

local ProgressionService = {}

local function clamp(value, minimum, maximum)
	return math.max(minimum, math.min(maximum, value))
end

local function round(value)
	return math.floor(value + 0.5)
end

local function getStageForProgress(progress)
	if progress >= Constants.StageThresholds.Late then
		return Constants.MortalStages.Late
	end

	if progress >= Constants.StageThresholds.Middle then
		return Constants.MortalStages.Middle
	end

	return Constants.MortalStages.Early
end

function ProgressionService.GetMortalStage(profile)
	if profile.Aperture == Constants.Aperture.Awakened then
		return Constants.MortalStages.Late
	end

	return getStageForProgress(profile.CultivationProgress)
end

function ProgressionService.UpdateMortalStage(profile)
	if profile.Aperture == Constants.Aperture.Awakened then
		profile.CultivationStage = Constants.MortalStages.Late
		return
	end

	local previousStage = profile.CultivationStage
	local nextStage = ProgressionService.GetMortalStage(profile)
	profile.CultivationStage = nextStage

	if nextStage == Constants.MortalStages.Early then
		profile.Realm = Constants.Realms.MortalEarly
	elseif nextStage == Constants.MortalStages.Middle then
		profile.Realm = Constants.Realms.MortalMiddle
	else
		profile.Realm = Constants.Realms.MortalLate
	end

	if previousStage and previousStage ~= nextStage then
		ProgressionService.AppendLog(
			profile,
			`Your mortal foundation settles into the {nextStage} stage.`,
			Constants.MessageCategories.Cultivation
		)
	end
end

function ProgressionService.GetEfficiency(profile)
	GuService.ClearExpiredEffects(profile, ProgressionService.AppendLog)

	local stage = profile.CultivationStage or ProgressionService.GetMortalStage(profile)
	local modifiers = Constants.StageModifiers[stage] or Constants.StageModifiers.Early
	local cultivationStage = CultivationService.GetCurrentStage(profile)
	local rank = cultivationStage.Rank or 0
	local physiqueModifiers = PhysiqueService.GetModifiers(profile)

	return {
		Cultivation = modifiers.Cultivation * (1 + rank * 0.18) * (physiqueModifiers.Cultivation or 1),
		Resources = modifiers.Resources * (1 + rank * 0.08),
		Fatigue = modifiers.Fatigue * math.max(0.74, 1 - rank * 0.04) * (physiqueModifiers.Fatigue or 1),
	}
end

function ProgressionService.GetCultivationFlavor(profile)
	local stage = profile.CultivationStage or ProgressionService.GetMortalStage(profile)
	local modifiers = Constants.StageModifiers[stage] or Constants.StageModifiers.Early

	return modifiers.Flavor
end

function ProgressionService.ScaleCultivation(profile, amount)
	return math.max(1, round(amount * ProgressionService.GetEfficiency(profile).Cultivation))
end

function ProgressionService.ScaleResource(profile, amount)
	return math.max(1, round(amount * ProgressionService.GetEfficiency(profile).Resources))
end

function ProgressionService.GetEffectiveStats(profile)
	local modifiers = GuService.GetCombinedModifiers(profile)
	local physiqueModifiers = PhysiqueService.GetModifiers(profile)
	local stats = {}

	for statName, value in pairs(profile.Stats) do
		stats[statName] = value
	end

	stats.Strength = (stats.Strength or 0) + modifiers.StrengthBonus
	stats.Agility = (stats.Agility or 0) + modifiers.AgilityBonus
	for _, statName in ipairs({ "Strength", "Agility", "Vitality", "Spirit", "Perception", "Luck" }) do
		stats[statName] = (stats[statName] or 0) + (physiqueModifiers[statName] or 0)
	end

	return stats
end

function ProgressionService.ScaleFatigue(profile, amount)
	return math.max(0, round(amount * ProgressionService.GetEfficiency(profile).Fatigue))
end

function ProgressionService.GetScaledFatigueCost(profile, amount)
	return ProgressionService.ScaleFatigue(profile, amount or 0)
end

function ProgressionService.AppendLog(profile, message, category)
	table.insert(profile.Log, 1, {
		Text = message,
		Category = category or Constants.MessageCategories.System,
		Time = os.time(),
	})

	while #profile.Log > Constants.MaxLogEntries do
		table.remove(profile.Log)
	end
end

function ProgressionService.GetItemWeight(itemName)
	return InventoryService.GetItemWeight(itemName)
end

function ProgressionService.GetCarryWeight(profile)
	return InventoryService.GetCarryWeight(profile)
end

function ProgressionService.AddItem(profile, itemName, amount)
	return InventoryService.AddItem(profile, itemName, amount)
end

function ProgressionService.UpdateDerivedCaps(profile)
	local stage = CultivationService.GetCurrentStage(profile)
	local rank = stage.Rank or 0
	local stats = profile.Stats or {}
	local effectiveStats = ProgressionService.GetEffectiveStats(profile)
	local physiqueModifiers = PhysiqueService.GetModifiers(profile)
	local oldMaxEnergy = profile.MaxEnergy or Constants.Scaling.BaseEnergy
	local oldMaxEssence = profile.MaxPrimevalEssence or 0

	local newMaxEnergy = math.floor(Constants.Scaling.BaseEnergy + rank * Constants.Scaling.EnergyPerRank + (effectiveStats.Vitality or stats.Vitality or 0) * Constants.Scaling.EnergyPerVitality + (effectiveStats.Spirit or stats.Spirit or 0) * Constants.Scaling.EnergyPerSpirit)
	local baseEssence = stage.Essence or 0
	local newMaxEssence = rank > 0 and math.floor((baseEssence + (effectiveStats.Spirit or stats.Spirit or 0) * Constants.Scaling.EssencePerSpirit + (profile.CultivationPathIndex or 1) * Constants.Scaling.EssencePerStageIndex) * (physiqueModifiers.Capacity or 1)) or 0

	profile.MaxEnergy = math.max(50, newMaxEnergy)
	profile.Energy = clamp(profile.Energy + math.max(0, profile.MaxEnergy - oldMaxEnergy), 0, profile.MaxEnergy)

	profile.MaxPrimevalEssence = math.max(0, newMaxEssence)
	if profile.MaxPrimevalEssence > oldMaxEssence then
		profile.PrimevalEssence = clamp((profile.PrimevalEssence or 0) + math.floor((profile.MaxPrimevalEssence - oldMaxEssence) * 0.5), 0, profile.MaxPrimevalEssence)
	else
		profile.PrimevalEssence = clamp(profile.PrimevalEssence or 0, 0, profile.MaxPrimevalEssence)
	end

	profile.EssenceRecovery = rank > 0 and math.max(1, math.floor((6 + rank * 3 + (effectiveStats.Spirit or 0) * 0.7) * (physiqueModifiers.Recovery or 1))) or 0
	local guModifiers = GuService.GetCombinedModifiers(profile)
	profile.MaxCarryWeight = math.floor(Constants.Scaling.BaseCarryWeight + rank * Constants.Scaling.CarryPerRank + (effectiveStats.Strength or stats.Strength or 0) * Constants.Scaling.CarryPerStrength + (effectiveStats.Vitality or stats.Vitality or 0) * Constants.Scaling.CarryPerVitality + (guModifiers.CarryBonus or 0))
	profile.ApertureStability = clamp(profile.ApertureStability or 0.42, 0.16, 0.96)
	profile.ApertureInstability = clamp(profile.ApertureInstability or 0.08, 0, 1)
end

function ProgressionService.AddCultivation(profile, amount)
	CultivationService.AddProgress(profile, amount)
	ProgressionService.UpdateMortalStage(profile)
end

function ProgressionService.HasResources(profile, costs)
	if costs.Energy and profile.Energy < costs.Energy then
		return false, "Not enough energy."
	end

	if costs.Fatigue and profile.Fatigue + ProgressionService.GetScaledFatigueCost(profile, costs.Fatigue) > profile.MaxFatigue then
		return false, "Fatigue is too high."
	end

	for itemName, amount in pairs(costs) do
		if itemName ~= "Energy" and itemName ~= "Fatigue" then
			if (profile.Inventory[itemName] or 0) < amount then
				return false, `Need {amount} {itemName}.`
			end
		end
	end

	return true, nil
end

function ProgressionService.PayCosts(profile, costs)
	if costs.Energy then
		profile.Energy = clamp(profile.Energy - costs.Energy, 0, profile.MaxEnergy)
	end

	if costs.Fatigue then
		profile.Fatigue = clamp(profile.Fatigue + ProgressionService.ScaleFatigue(profile, costs.Fatigue), 0, profile.MaxFatigue)
	end

	for itemName, amount in pairs(costs) do
		if itemName ~= "Energy" and itemName ~= "Fatigue" then
			ProgressionService.AddItem(profile, itemName, -amount)
		end
	end
end

function ProgressionService.CanAct(profile, actionName)
	if actionName == Constants.Actions.Rest or actionName == Constants.Actions.CheckStatus then
		return true, nil
	end

	local costs = Constants.ActionCosts[actionName]
	if not costs then
		return true, nil
	end

	return ProgressionService.HasResources(profile, costs)
end

function ProgressionService.CanAwaken(profile)
	return CultivationService.CanBreakthrough(profile)
end

function ProgressionService.AttemptAwakening(profile)
	return CultivationService.AttemptBreakthrough(profile, ProgressionService.AppendLog)
end

function ProgressionService.CanRefine(profile)
	if profile.Aperture ~= Constants.Aperture.Awakened then
		return false, "Aperture unawakened."
	end

	local hasResources, reason = ProgressionService.HasResources(profile, ProgressionService.GetRefinementCost(profile))
	if not hasResources then
		return false, reason
	end

	local rank = ProgressionService.GetRefinementRank(profile)
	local material = ProgressionService.GetBestRefinementMaterial(profile)

	if rank >= 2 and not material then
		return false, "Need a distinct material for higher-rank refinement."
	end

	if rank >= 3 and material.Rarity ~= Constants.ItemRarity.Rare then
		return false, "Need a rare material for Rank 3 refinement."
	end

	return true, nil
end

function ProgressionService.GetRefinementRank(profile)
	local stage = CultivationService.GetCurrentStage(profile)
	return clamp(stage.Rank > 0 and stage.Rank or 1, 1, 3)
end

function ProgressionService.GetRefinementCost(profile)
	local rank = ProgressionService.GetRefinementRank(profile)
	local costs = {}

	for key, value in pairs(Constants.ActionCosts.Refinement) do
		costs[key] = value
	end

	costs.Energy += (rank - 1) * 6
	costs.Copper += (rank - 1) * 4
	costs.Herbs += (rank - 1) * 2

	if rank >= 2 then
		costs[Constants.InventoryItems.SpiritStones] = rank - 1
	end

	return costs
end

local function findOwnedMaterial(profile)
	local bestMaterial = nil

	for _, material in pairs(Constants.MaterialDefinitions) do
		if (profile.Inventory[material.DisplayName] or 0) > 0 then
			if not bestMaterial or material.Value > bestMaterial.Value then
				bestMaterial = material
			end
		end
	end

	return bestMaterial
end

function ProgressionService.GetBestRefinementMaterial(profile)
	return findOwnedMaterial(profile)
end

local function getMaterialInfluence(material)
	if not material then
		return {
			Stability = 0,
			Mutation = 0,
			Tendency = "",
			Text = "ordinary herbs and copper",
		}
	end

	local tendency = material.Tendency or ""
	local influence = {
		Stability = 0.02,
		Mutation = 0.02,
		Tendency = tendency,
		Text = material.DisplayName,
	}

	if string.find(tendency, "Instability") or string.find(tendency, "Danger") then
		influence.Stability -= 0.08
		influence.Mutation += 0.07
	end

	if string.find(tendency, "Resonance") or string.find(tendency, "Recovery") or string.find(tendency, "Control") then
		influence.Stability += 0.07
	end

	if material.Rarity == Constants.ItemRarity.Rare then
		influence.Mutation += 0.03
	end

	return influence
end

local function getRefinedGuItem(rank, tendency)
	if rank >= 3 then
		if string.find(tendency, "Water") then
			return Constants.InventoryItems.GravewaterGu
		elseif string.find(tendency, "Fire") then
			return Constants.InventoryItems.SmolderingLungGu
		elseif string.find(tendency, "Control") then
			return Constants.InventoryItems.SleepingResinGu
		elseif string.find(tendency, "Detection") then
			return Constants.InventoryItems.EchoChamberGu
		end

		return Constants.InventoryItems.LanternGraveGu
	elseif rank == 2 then
		if string.find(tendency, "Fire") or string.find(tendency, "Blood") then
			return Constants.InventoryItems.EmberVeinGu
		elseif string.find(tendency, "Water") then
			return Constants.InventoryItems.DrownedBellGu
		elseif string.find(tendency, "Control") then
			return Constants.InventoryItems.WidowWebGu
		elseif string.find(tendency, "Wind") or string.find(tendency, "Stealth") then
			return Constants.InventoryItems.FlickeringShadowGu
		end

		return Constants.InventoryItems.MirrorShellGu
	end

	if string.find(tendency, "Fire") then
		return Constants.InventoryItems.LanternMothGu
	elseif string.find(tendency, "Detection") then
		return Constants.InventoryItems.SplitPupilGu
	elseif string.find(tendency, "Wind") or string.find(tendency, "Stealth") then
		return Constants.InventoryItems.HollowReedGu
	elseif string.find(tendency, "Earth") then
		return Constants.InventoryItems.StonePulseGu
	elseif string.find(tendency, "Recovery") then
		return Constants.InventoryItems.ReturningBreathGu
	end

	return Constants.InventoryItems.BasicVitalityGu
end

function ProgressionService.FinishRefinement(profile, performance)
	local canRefine, reason = ProgressionService.CanRefine(profile)
	if not canRefine then
		ProgressionService.AppendLog(profile, `Refinement denied: {reason}`, Constants.MessageCategories.Cultivation)
		return false
	end

	local costs = ProgressionService.GetRefinementCost(profile)
	local quality = clamp(performance or 0, 0, 1)
	local rank = ProgressionService.GetRefinementRank(profile)
	local material = findOwnedMaterial(profile)
	local influence = getMaterialInfluence(material)
	local targetGu = getRefinedGuItem(rank, influence.Tendency)
	local vesselBonus = (profile.Inventory[Constants.InventoryItems.RefinementVessel] or 0) > 0 and 0.04 or 0

	ProgressionService.PayCosts(profile, costs)
	if material then
		ProgressionService.AddItem(profile, material.DisplayName, -1)
	end
	profile.Fatigue = clamp(profile.Fatigue + ProgressionService.ScaleFatigue(profile, 8), 0, profile.MaxFatigue)

	local hiddenChance = clamp(
		0.22
			+ profile.Stats.Spirit * 0.022
			+ profile.Stats.Perception * 0.018
			+ quality * 0.28
			+ influence.Stability
			+ vesselBonus
			- (rank - 1) * 0.1,
		0.08,
		0.78
	)
	local mutationChance = clamp(0.03 + influence.Mutation + (1 - quality) * 0.08, 0.03, 0.24)
	local roll = math.random()

	if roll <= hiddenChance then
		ProgressionService.AddItem(profile, targetGu, 1)
		if quality < 0.52 or influence.Stability < 0 then
			profile.Fatigue = clamp(profile.Fatigue + 8, 0, profile.MaxFatigue)
			ProgressionService.AppendLog(
				profile,
				`The refining flame suddenly becomes unstable, yet the Gu survives. {targetGu} forms with a distorted aura.`,
				Constants.MessageCategories.Reward
			)
		else
			ProgressionService.AppendLog(
				profile,
				`Your refinement stabilizes around {influence.Text}. {targetGu} forms in the vessel.`,
				Constants.MessageCategories.Reward
			)
		end
		return true
	end

	if roll <= hiddenChance + mutationChance then
		local strangeMaterial = Constants.InventoryItems.Gravewater
		ProgressionService.AddItem(profile, strangeMaterial, 1)
		ProgressionService.AppendLog(
			profile,
			"The Gu survives for a breath, then melts into a strange mutation. Gravewater beads on the cracked vessel.",
			Constants.MessageCategories.Cultivation
		)
		return false
	end

	if quality >= 0.58 then
		ProgressionService.AddItem(profile, Constants.InventoryItems.Herbs, 1)
		if material and math.random() < 0.5 then
			ProgressionService.AddItem(profile, material.DisplayName, 1)
		end
		ProgressionService.AppendLog(
			profile,
			"The vessel cracks as essence pressure spirals, but your steady hands preserve part of the materials.",
			Constants.MessageCategories.Cultivation
		)
	elseif quality >= 0.32 then
		ProgressionService.AppendLog(profile, "The Gu survives, but its aura feels distorted and slips beyond your control.", Constants.MessageCategories.Cultivation)
	else
		ProgressionService.AppendLog(profile, "The refinement vessel cracks. The materials are ruined.", Constants.MessageCategories.Danger)
	end

	return false
end

function ProgressionService.GetActionAvailability(profile)
	ProgressionService.UpdateMortalStage(profile)

	local availableActions = {}
	local locks = {}

	if profile.PendingCombat then
		for _, actionName in ipairs(Constants.ActionOrder) do
			locks[actionName] = "Resolve the combat encounter."
		end

		return availableActions, locks
	end

	if profile.PendingEvent then
		for _, actionName in ipairs(Constants.ActionOrder) do
			locks[actionName] = "Resolve the road event."
		end

		return availableActions, locks
	end

	for _, actionName in ipairs(Constants.ActionOrder) do
		local lockedReason = nil

		if actionName == Constants.Actions.AttemptAwakening then
			local canAwaken, reason = ProgressionService.CanAwaken(profile)
			if not canAwaken then
				lockedReason = reason
			end
		elseif actionName == Constants.Actions.Refinement then
			local canRefine, reason = ProgressionService.CanRefine(profile)
			if not canRefine then
				lockedReason = reason
			end
		else
			local canAct, reason = ProgressionService.CanAct(profile, actionName)
			if not canAct then
				lockedReason = reason
			end
		end

		if lockedReason then
			locks[actionName] = lockedReason
		else
			table.insert(availableActions, actionName)
		end
	end

	return availableActions, locks
end

return ProgressionService
