local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ApertureService = require(script.Parent.ApertureService)
local CombatEventService = require(script.Parent.CombatEventService)
local CombinationService = require(script.Parent.CombinationService)
local Constants = require(ReplicatedStorage.Shared.Constants)
local CultivationService = require(script.Parent.CultivationService)
local EventService = require(script.Parent.EventService)
local ExplorationService = require(script.Parent.ExplorationService)
local GatheringService = require(script.Parent.GatheringService)
local GuService = require(script.Parent.GuService)
local GuUsageService = require(script.Parent.GuUsageService)
local InnService = require(script.Parent.InnService)
local InventoryService = require(script.Parent.InventoryService)
local PhysiqueService = require(script.Parent.PhysiqueService)
local ProgressionService = require(script.Parent.ProgressionService)
local ShopService = require(script.Parent.ShopService)

local ActionService = {}

local pendingRefinements = {}
local validActions = {}

for _, actionName in ipairs(Constants.ActionOrder) do
	validActions[actionName] = true
end
validActions[Constants.Actions.Explore] = true
validActions[Constants.Actions.UseGu] = true
validActions[Constants.Actions.CombineGu] = true
validActions[Constants.Actions.DropItem] = true
validActions[Constants.Actions.ResolveEvent] = true
validActions[Constants.Actions.CombatAction] = true
validActions[Constants.Actions.SetEnhancement] = true
validActions[Constants.Actions.ShopPurchase] = true
validActions[Constants.Actions.InnRest] = true
validActions[Constants.Actions.SetUiState] = true

local function deepCopy(value)
	if type(value) ~= "table" then
		return value
	end

	local copy = {}
	for key, child in pairs(value) do
		copy[deepCopy(key)] = deepCopy(child)
	end

	return copy
end

local function clamp(value, minimum, maximum)
	return math.max(minimum, math.min(maximum, value))
end

local function getActionName(request)
	if type(request) == "table" then
		return request.Action or request.action or request.ActionName or request.actionName
	end

	return request
end

local function getRequestMode(request)
	if type(request) == "table" then
		return request.Mode or request.mode
	end

	return nil
end

local function getGuId(request)
	if type(request) == "table" then
		return request.GuId or request.guId or request.Id or request.id
	end

	return nil
end

local function getGuIds(request)
	if type(request) == "table" then
		return request.GuIds or request.guIds
	end

	return nil
end

local function getItemRequest(request)
	if type(request) == "table" then
		return request.ItemName or request.itemName, math.max(1, math.floor(tonumber(request.Amount or request.amount) or 1))
	end

	return nil, 1
end

local function getChoiceId(request)
	if type(request) == "table" then
		return request.ChoiceId or request.choiceId or request.Id or request.id
	end

	return nil
end

local function getShopItemId(request)
	if type(request) == "table" then
		return request.ItemId or request.itemId or request.Id or request.id
	end

	return nil
end

local function getShopId(request)
	if type(request) == "table" then
		return request.ShopId or request.shopId or request.Shop or request.shop
	end

	return nil
end

local function getCombatAction(request)
	if type(request) == "table" then
		return request.CombatAction or request.combatAction or request.Move or request.move
	end

	return nil
end

local function getEnhancementRequest(request)
	if type(request) == "table" then
		return {
			Type = request.EnhancementType or request.enhancementType or request.Type or request.type,
			Id = request.EnhancementId or request.enhancementId or request.Id or request.id,
		}
	end

	return nil
end

local function getUiStateRequest(request)
	if type(request) == "table" then
		return request.UiState or request.uiState or request.State or request.state
	end

	return nil
end

local function getDirectionFromAction(actionName)
	if actionName == Constants.Actions.ExploreNorth then
		return "North"
	elseif actionName == Constants.Actions.ExploreEast then
		return "East"
	elseif actionName == Constants.Actions.ExploreSouth then
		return "South"
	elseif actionName == Constants.Actions.ExploreWest then
		return "West"
	end

	return nil
end

local function removeAvailableAction(availableActions, actionName)
	for index = #availableActions, 1, -1 do
		if availableActions[index] == actionName then
			table.remove(availableActions, index)
		end
	end
end

local function getEffectiveUiState(profile)
	if profile.PendingCombat then
		return Constants.UiStates.Combat
	end

	if profile.PendingEvent then
		local category = profile.PendingEvent.MessageCategory
		if category == Constants.MessageCategories.Gathering then
			return Constants.UiStates.Gathering
		end

		return Constants.UiStates.Exploring
	end

	if Constants.UiStates[profile.UiState] then
		return profile.UiState
	end

	return Constants.UiStates.Main
end

local stateAllowedActions = {
	Main = {
		[Constants.Actions.Train] = true,
		[Constants.Actions.Work] = true,
		[Constants.Actions.CheckStatus] = true,
		[Constants.Actions.UseGu] = true,
		[Constants.Actions.DropItem] = true,
		[Constants.Actions.SetUiState] = true,
	},
	Village = {
		[Constants.Actions.CheckStatus] = true,
		[Constants.Actions.UseGu] = true,
		[Constants.Actions.DropItem] = true,
		[Constants.Actions.SetUiState] = true,
	},
	Shop = {
		[Constants.Actions.ShopPurchase] = true,
		[Constants.Actions.CheckStatus] = true,
		[Constants.Actions.DropItem] = true,
		[Constants.Actions.SetUiState] = true,
	},
	Inn = {
		[Constants.Actions.InnRest] = true,
		[Constants.Actions.CheckStatus] = true,
		[Constants.Actions.UseGu] = true,
		[Constants.Actions.SetUiState] = true,
	},
	Exploring = {
		[Constants.Actions.Explore] = true,
		[Constants.Actions.ExploreNorth] = true,
		[Constants.Actions.ExploreEast] = true,
		[Constants.Actions.ExploreSouth] = true,
		[Constants.Actions.ExploreWest] = true,
		[Constants.Actions.Gather] = true,
		[Constants.Actions.CheckStatus] = true,
		[Constants.Actions.SetEnhancement] = true,
		[Constants.Actions.UseGu] = true,
		[Constants.Actions.SetUiState] = true,
	},
	Cultivation = {
		[Constants.Actions.Cultivate] = true,
		[Constants.Actions.AttemptAwakening] = true,
		[Constants.Actions.Refinement] = true,
		[Constants.Actions.CheckStatus] = true,
		[Constants.Actions.CombineGu] = true,
		[Constants.Actions.SetEnhancement] = true,
		[Constants.Actions.UseGu] = true,
		[Constants.Actions.SetUiState] = true,
	},
}

local stateTransitions = {
	Main = {
		Main = true,
		Village = true,
		Exploring = true,
		Cultivation = true,
	},
	Village = {
		Main = true,
		Village = true,
		Shop = true,
		Inn = true,
	},
	Shop = {
		Village = true,
		Shop = true,
	},
	Inn = {
		Village = true,
		Inn = true,
	},
	Exploring = {
		Main = true,
		Village = true,
		Exploring = true,
	},
	Cultivation = {
		Main = true,
		Cultivation = true,
	},
}

local function canTransitionUiState(profile, requestedState)
	local currentState = getEffectiveUiState(profile)
	local allowed = stateTransitions[currentState]
	return allowed and allowed[requestedState]
end

local function isActionAllowedInState(profile, actionName)
	local uiState = getEffectiveUiState(profile)
	local allowed = stateAllowedActions[uiState]
	if not allowed then
		return true, nil
	end

	if allowed[actionName] then
		return true, nil
	end

	return false, `Leave {uiState} before using that action.`
end

local function payActionCost(profile, actionName)
	local costs = Constants.ActionCosts[actionName]
	if costs then
		ProgressionService.PayCosts(profile, costs)
	end
end

local function applyRewards(profile, rewards, multiplier)
	for itemName, amount in pairs(rewards or {}) do
		if type(itemName) ~= "string" or type(amount) ~= "number" or amount <= 0 then
			continue
		end

		local scaledAmount = ProgressionService.ScaleResource(profile, amount)
		scaledAmount = math.max(1, math.floor(scaledAmount * (multiplier or 1) + 0.5))
		ProgressionService.AddItem(profile, itemName, scaledAmount)
	end
end

local function applyFeedbackBonuses(profile, feedback, baseProgress)
	local progress = baseProgress

	if feedback.Outcome == "Critical" then
		progress += 4
		profile.Morale = clamp(profile.Morale + 2, 0, 100)
	elseif feedback.Outcome == "Rare" then
		progress += 7
		profile.Morale = clamp(profile.Morale + 5, 0, 100)
	elseif feedback.Outcome == "Setback" then
		progress = math.max(1, progress - 3)
		profile.Health = clamp(profile.Health - math.random(2, 6), 1, profile.MaxHealth)
		profile.Morale = clamp(profile.Morale - 3, 0, 100)
	end

	return ProgressionService.ScaleCultivation(profile, progress)
end

local function applyEventOutcome(profile, event, rewardMultiplier)
	applyRewards(profile, event.Rewards, rewardMultiplier)

	if event.Damage then
		local guModifiers = GuService.GetCombinedModifiers(profile)
		local mitigation = math.floor(profile.Stats.Vitality / 3)
		local damage = math.max(1, event.Damage - mitigation)
		damage = math.max(1, math.floor(damage * (1 - guModifiers.DamageReduction)))
		profile.Health = clamp(profile.Health - damage, 1, profile.MaxHealth)
	end

	if event.Cultivation then
		ProgressionService.AddCultivation(profile, ProgressionService.ScaleCultivation(profile, event.Cultivation))
	end

	if event.Clue then
		profile.InheritanceClues = type(profile.InheritanceClues) == "table" and profile.InheritanceClues or {}
		table.insert(profile.InheritanceClues, event.Clue)
	end

	if event.Morale then
		profile.Morale = clamp(profile.Morale + event.Morale, 0, 100)
	end

	if event.Combat then
		CombatEventService.Start(profile, event.Combat, event.Text, ProgressionService.AppendLog)
	end

	if event.FollowUp then
		profile.PendingEvent = event.FollowUp
	end
end

local function train(profile)
	local canAct, reason = ProgressionService.CanAct(profile, Constants.Actions.Train)
	if not canAct then
		ProgressionService.AppendLog(profile, `Training refused: {reason}`, Constants.MessageCategories.Cultivation)
		return
	end

	payActionCost(profile, Constants.Actions.Train)

	local feedback = EventService.RollActionFeedback("Train", profile)
	local statRoll = math.random(1, 3)
	local statGain = feedback.Outcome == "Critical" and 2 or 1

	if statRoll == 1 then
		profile.Stats.Strength += statGain
	elseif statRoll == 2 then
		profile.Stats.Agility += statGain
	else
		profile.Stats.Vitality += statGain
		profile.MaxHealth += statGain * 2
	end

	ProgressionService.AddCultivation(profile, applyFeedbackBonuses(profile, feedback, math.random(7, 12)))
	profile.Morale = clamp(profile.Morale - 1, 0, 100)
	ProgressionService.AppendLog(profile, feedback.Text, feedback.Category)
end

local function work(profile)
	local canAct, reason = ProgressionService.CanAct(profile, Constants.Actions.Work)
	if not canAct then
		ProgressionService.AppendLog(profile, `Work refused: {reason}`, Constants.MessageCategories.System)
		return
	end

	payActionCost(profile, Constants.Actions.Work)

	local feedback = EventService.RollActionFeedback("Work", profile)
	local copper = ProgressionService.ScaleResource(profile, math.random(6, 12))

	if feedback.Outcome == "Critical" then
		copper += ProgressionService.ScaleResource(profile, 5)
	elseif feedback.Outcome == "Rare" then
		copper += ProgressionService.ScaleResource(profile, 8)
		ProgressionService.AddItem(profile, Constants.InventoryItems.SpiritStones, 1)
	elseif feedback.Outcome == "Setback" then
		copper = math.max(2, copper - 4)
	end

	ProgressionService.AddItem(profile, Constants.InventoryItems.Copper, copper)

	if math.random() < 0.35 then
		ProgressionService.AddItem(profile, Constants.InventoryItems.Rice, 1)
	end

	profile.Morale = clamp(profile.Morale - 2, 0, 100)
	ProgressionService.AppendLog(profile, `{feedback.Text} You earn {copper} copper.`, feedback.Category)
end

local function explore(profile)
	GuService.ClearExpiredEffects(profile, ProgressionService.AppendLog)

	local canAct, reason = ProgressionService.CanAct(profile, Constants.Actions.Explore)
	if not canAct then
		ProgressionService.AppendLog(profile, `Exploration refused: {reason}`, Constants.MessageCategories.Exploration)
		return
	end

	payActionCost(profile, Constants.Actions.Explore)

	local event = EventService.RollExplorationEvent(profile)
	local guModifiers = GuService.GetCombinedModifiers(profile)

	if event.Choices then
		profile.PendingEvent = {
			Key = event.Key,
			Name = event.Name or "Road Event",
			Text = event.Text,
			MessageCategory = event.MessageCategory,
			Choices = event.Choices,
			PreviousUiState = profile.UiState,
		}
		ProgressionService.AppendLog(profile, `{event.Text} Choose your response.`, event.MessageCategory)
		return
	end

	applyEventOutcome(profile, event, guModifiers.ExploreGatherEfficiency)

	if event.Category == Constants.EventCategories.Rare then
		profile.Morale = clamp(profile.Morale + 5, 0, 100)
	elseif event.Category == Constants.EventCategories.Dangerous then
		profile.Morale = clamp(profile.Morale - 2, 0, 100)
	elseif event.Category == Constants.EventCategories.Inheritance then
		profile.Morale = clamp(profile.Morale + 8, 0, 100)
	end

	ProgressionService.AppendLog(profile, event.Text, event.MessageCategory)
end

local function exploreDirection(profile, actionName)
	GuService.ClearExpiredEffects(profile, ProgressionService.AppendLog)

	local canAct, reason = ProgressionService.CanAct(profile, actionName)
	if not canAct then
		ProgressionService.AppendLog(profile, `Exploration refused: {reason}`, Constants.MessageCategories.Exploration)
		return
	end

	payActionCost(profile, actionName)

	local direction = getDirectionFromAction(actionName) or "North"
	local enhancement = GuUsageService.ConsumeForFieldAction(profile, "Explore", ProgressionService.AppendLog)
	local event = ExplorationService.Roll(profile, direction, enhancement)
	local guModifiers = GuService.GetCombinedModifiers(profile)
	local fatigueCost = Constants.ActionCosts[actionName] and Constants.ActionCosts[actionName].Fatigue or 0
	if (guModifiers.TravelFatigueReduction or 0) > 0 and fatigueCost > 0 then
		profile.Fatigue = clamp(profile.Fatigue - math.floor(fatigueCost * guModifiers.TravelFatigueReduction), 0, profile.MaxFatigue)
	end
	local rewardMultiplier = (guModifiers.ExploreGatherEfficiency or 1) * (enhancement.Travel or 1)

	if event.Choices then
		profile.PendingEvent = {
			Key = event.Key,
			Name = event.Name or "Road Event",
			Text = event.Text,
			MessageCategory = event.MessageCategory,
			Choices = event.Choices,
			PreviousUiState = profile.UiState,
		}
		ProgressionService.AppendLog(profile, `{event.Text} Choose your response.`, event.MessageCategory)
		return
	end

	applyEventOutcome(profile, event, rewardMultiplier)

	if event.Category == Constants.EventCategories.Rare then
		profile.Morale = clamp(profile.Morale + 5, 0, 100)
	elseif event.Category == Constants.EventCategories.Dangerous then
		profile.Morale = clamp(profile.Morale - 2, 0, 100)
	elseif event.Category == Constants.EventCategories.Inheritance then
		profile.Morale = clamp(profile.Morale + 8, 0, 100)
	end

	if not event.Combat then
		ProgressionService.AppendLog(profile, event.Text, event.MessageCategory)
	end
end

local function gather(profile)
	GuService.ClearExpiredEffects(profile, ProgressionService.AppendLog)

	local canAct, reason = ProgressionService.CanAct(profile, Constants.Actions.Gather)
	if not canAct then
		ProgressionService.AppendLog(profile, `Gathering refused: {reason}`, Constants.MessageCategories.Exploration)
		return
	end

	payActionCost(profile, Constants.Actions.Gather)

	local feedback = EventService.RollGatherEvent(profile)
	local guModifiers = GuService.GetCombinedModifiers(profile)
	local herbs = ProgressionService.ScaleResource(profile, math.random(1, 3))
	herbs = math.max(1, math.floor(herbs * guModifiers.ExploreGatherEfficiency * guModifiers.GatheringEfficiency + 0.5))

	if feedback.Outcome == "Critical" then
		herbs += 2
	elseif feedback.Outcome == "Rare" then
		herbs += 3
		ProgressionService.AddItem(profile, Constants.InventoryItems.SpiritStones, 1)
	elseif feedback.Outcome == "Setback" then
		herbs = math.max(1, herbs - 1)
		profile.Fatigue = clamp(profile.Fatigue + 3, 0, profile.MaxFatigue)
	end

	if guModifiers.GatheringEfficiency > 1 then
		herbs += 1
	end

	ProgressionService.AddItem(profile, Constants.InventoryItems.Herbs, herbs)

	if math.random() < 0.22 then
		ProgressionService.AddItem(profile, Constants.InventoryItems.Ironwood, 1)
	end

	if feedback.ExtraOre or math.random() < 0.18 + guModifiers.ExtraMaterialChance then
		ProgressionService.AddItem(profile, Constants.InventoryItems.Ore, 1)
	end
	applyRewards(profile, feedback.Rewards, guModifiers.GatheringEfficiency)

	ProgressionService.AddCultivation(profile, ProgressionService.ScaleCultivation(profile, 2))
	ProgressionService.AppendLog(profile, `{feedback.Text} You gather {herbs} herbs.`, feedback.Category)
end

local function startGathering(profile)
	GuService.ClearExpiredEffects(profile, ProgressionService.AppendLog)

	local canAct, reason = ProgressionService.CanAct(profile, Constants.Actions.Gather)
	if not canAct then
		ProgressionService.AppendLog(profile, `Gathering refused: {reason}`, Constants.MessageCategories.Gathering)
		return
	end

	payActionCost(profile, Constants.Actions.Gather)

	local enhancement = GuUsageService.ConsumeForFieldAction(profile, "Gather", ProgressionService.AppendLog)
	local prompt = GatheringService.CreatePrompt(profile, enhancement)
	profile.PendingEvent = {
		Key = prompt.Key,
		Name = prompt.Name,
		Text = prompt.Text,
		MessageCategory = prompt.Category or Constants.MessageCategories.Gathering,
		Choices = prompt.Choices,
		PreviousUiState = profile.UiState,
	}
	profile.UiState = Constants.UiStates.Gathering
	ProgressionService.AppendLog(profile, `{prompt.Text} Choose how to handle it.`, Constants.MessageCategories.Gathering)
end

local function rest(profile)
	InnService.Rest(profile, "StreetRest", ProgressionService.AppendLog)
end

local function checkStatus(profile)
	local aperture = ApertureService.GetClientState(profile)
	ProgressionService.AppendLog(
		profile,
		`Status: {profile.CultivationName}, {profile.Realm}, {profile.ApertureGrade}, {aperture.WallState}, foundation {profile.CultivationProgress}/{CultivationService.GetThreshold(profile)}.`,
		Constants.MessageCategories.System
	)
end

local function cultivate(profile, request)
	ApertureService.Cultivate(profile, getRequestMode(request) or "Short", ProgressionService.AppendLog)
end

local function startRefinement(player, profile)
	local canRefine, reason = ProgressionService.CanRefine(profile)
	if not canRefine then
		ProgressionService.AppendLog(profile, `Refinement denied: {reason}`, Constants.MessageCategories.Cultivation)
		return
	end

	local startedAt = os.clock()
	pendingRefinements[player] = {
		StartedAt = startedAt,
		TargetAt = startedAt + math.random(95, 215) / 100,
		EndsAt = startedAt + 3.1,
	}

	ProgressionService.AppendLog(profile, "The refinement vessel warms. Stabilize the flow when it feels steady.", Constants.MessageCategories.Cultivation)
end

local function stabilizeRefinement(player, profile)
	local pending = pendingRefinements[player]
	if not pending then
		startRefinement(player, profile)
		return
	end

	pendingRefinements[player] = nil

	local now = os.clock()
	local delta = math.abs(now - pending.TargetAt)
	local performance = clamp(1 - delta / 1.15, 0, 1)

	if now > pending.EndsAt + 0.4 then
		performance = 0
	end

	if performance >= 0.78 then
		ProgressionService.AppendLog(profile, "Your timing is steady and the vessel quiets.", Constants.MessageCategories.Cultivation)
	elseif performance >= 0.45 then
		ProgressionService.AppendLog(profile, "The vessel wavers, but you keep it from scattering completely.", Constants.MessageCategories.Cultivation)
	else
		ProgressionService.AppendLog(profile, "The vessel bucks against your control.", Constants.MessageCategories.Cultivation)
	end

	ProgressionService.FinishRefinement(profile, performance)
end

local function useGu(profile, request)
	GuService.UseGu(profile, getGuId(request), ProgressionService.AppendLog)
end

local function combineGu(profile, request)
	CombinationService.TryDiscover(profile, getGuIds(request), ProgressionService.AppendLog)
end

local function dropItem(profile, request)
	local itemName, amount = getItemRequest(request)
	if type(itemName) ~= "string" or (profile.Inventory[itemName] or 0) <= 0 then
		ProgressionService.AppendLog(profile, "Nothing useful was abandoned.", Constants.MessageCategories.System)
		return
	end

	local definition = Constants.ItemDefinitions[itemName]
	if definition and definition.Category == Constants.ItemCategories.Gu then
		ProgressionService.AppendLog(profile, "You refuse to abandon a Gu during this prototype.", Constants.MessageCategories.System)
		return
	end

	local removed = math.min(amount, profile.Inventory[itemName] or 0)
	ProgressionService.AddItem(profile, itemName, -removed)
	ProgressionService.AppendLog(profile, `You abandon {removed} {itemName} to lighten your load.`, Constants.MessageCategories.System)
end

local function setEnhancement(profile, request)
	GuUsageService.SetEnhancement(profile, getEnhancementRequest(request), ProgressionService.AppendLog)
end

local function shopPurchase(profile, request)
	ShopService.Purchase(profile, getShopId(request), getShopItemId(request), ProgressionService.AppendLog)
end

local function innRest(profile, request)
	InnService.Rest(profile, getRequestMode(request) or "StreetRest", ProgressionService.AppendLog)
end

local function setUiState(profile, request)
	local requestedState = getUiStateRequest(request)
	if type(requestedState) ~= "string" or not Constants.UiStates[requestedState] then
		ProgressionService.AppendLog(profile, "That screen state is not available.", Constants.MessageCategories.System)
		return
	end

	if requestedState == Constants.UiStates.Combat or requestedState == Constants.UiStates.Gathering then
		ProgressionService.AppendLog(profile, "That state is controlled by road events.", Constants.MessageCategories.System)
		return
	end

	if not canTransitionUiState(profile, requestedState) then
		ProgressionService.AppendLog(profile, `Leave {getEffectiveUiState(profile)} before going there.`, Constants.MessageCategories.System)
		return
	end

	profile.UiState = requestedState
end

local function combatAction(profile, request)
	CombatEventService.Resolve(profile, getCombatAction(request), request, ProgressionService.AppendLog)
end

local function resolveEvent(profile, request)
	local pendingEvent = profile.PendingEvent
	if type(pendingEvent) ~= "table" then
		ProgressionService.AppendLog(profile, "No unresolved road event remains.", Constants.MessageCategories.System)
		return
	end

	local choiceId = getChoiceId(request)
	local chosen = nil

	for _, choice in ipairs(pendingEvent.Choices or {}) do
		if choice.Id == choiceId then
			chosen = choice
			break
		end
	end

	if not chosen then
		ProgressionService.AppendLog(profile, "That response is no longer available.", Constants.MessageCategories.System)
		return
	end

	profile.PendingEvent = nil
	local guModifiers = GuService.GetCombinedModifiers(profile)
	if chosen.Combat then
		profile.UiState = pendingEvent.PreviousUiState or Constants.UiStates.Main
	end
	applyEventOutcome(profile, chosen, guModifiers.ExploreGatherEfficiency)

	if not chosen.Combat then
		profile.UiState = pendingEvent.PreviousUiState or Constants.UiStates.Main
		ProgressionService.AppendLog(
			profile,
			chosen.Text or "The road event resolves in silence.",
			chosen.Category or pendingEvent.MessageCategory or Constants.MessageCategories.Exploration
		)
	end
end

function ActionService.CreateState(profile, player)
	GuService.ClearExpiredEffects(profile, ProgressionService.AppendLog)
	ProgressionService.UpdateMortalStage(profile)
	CultivationService.GetCurrentStage(profile)
	PhysiqueService.Ensure(profile)
	ProgressionService.UpdateDerivedCaps(profile)

	local state = deepCopy(profile)
	local availableActions, actionLocks = ProgressionService.GetActionAvailability(profile)
	local guState = GuService.CreateClientState(profile)

	local hasCultivationMode = false
	for mode in pairs(Constants.CultivationOptions) do
		local canCultivate, reason = ApertureService.CanCultivate(profile, mode)
		if not canCultivate then
			actionLocks[`Cultivate:{mode}`] = reason
		else
			hasCultivationMode = true
		end
	end

	if not hasCultivationMode then
		actionLocks[Constants.Actions.Cultivate] = "No cultivation cycle is currently safe."
		removeAvailableAction(availableActions, Constants.Actions.Cultivate)
	end

	local hasInnOption = false
	for optionId in pairs(Constants.InnOptions) do
		local canRest, reason = InnService.CanRest(profile, optionId)
		if not canRest then
			actionLocks[`InnRest:{optionId}`] = reason
		else
			hasInnOption = true
		end
	end

	if not hasInnOption then
		actionLocks[Constants.Actions.InnRest] = "No rest option is currently affordable."
		removeAvailableAction(availableActions, Constants.Actions.InnRest)
	end

	state.AvailableActions = availableActions
	state.ActionLocks = actionLocks
	state.UiState = getEffectiveUiState(profile)
	state.Efficiency = ProgressionService.GetEfficiency(profile)
	state.RegionFlavor = Constants.RegionFlavor[profile.Region] or ""
	state.RegionalPower = Constants.RegionalPowers[profile.Region]
	state.CultivationFlavor = ProgressionService.GetCultivationFlavor(profile)
	state.ItemDefinitions = Constants.ItemDefinitions
	state.GuDefinitions = Constants.GuDefinitions
	state.GuCooldowns = guState.Cooldowns
	state.GuEssenceCosts = guState.EssenceCosts
	state.ActiveEffects = guState.ActiveEffects
	state.GuModifiers = guState.Modifiers
	state.EffectiveStats = ProgressionService.GetEffectiveStats(profile)
	state.CultivationState = CultivationService.GetClientState(profile)
	state.ApertureState = ApertureService.GetClientState(profile)
	state.PhysiqueState = PhysiqueService.CreateClientState(profile)
	state.InventoryState = InventoryService.CreateClientState(profile)
	state.ShopState = ShopService.CreateClientState(profile)
	state.InnState = InnService.CreateClientState(profile)
	state.EnhancementState = GuUsageService.CreateClientState(profile)
	state.CarryWeight = ProgressionService.GetCarryWeight(profile)
	state.MaxCarryWeight = profile.MaxCarryWeight or Constants.MaxCarryWeight
	state.CombinationState = CombinationService.CreateClientState(profile)

	local pending = player and pendingRefinements[player]
	if pending then
		state.PendingRefinement = {
			Active = true,
			Duration = pending.EndsAt - pending.StartedAt,
			TargetAlpha = (pending.TargetAt - pending.StartedAt) / (pending.EndsAt - pending.StartedAt),
		}
	end

	return state
end

function ActionService.HandleAction(player, profile, request)
	local actionName = getActionName(request)

	if type(actionName) ~= "string" or not validActions[actionName] then
		ProgressionService.AppendLog(profile, "An invalid action was ignored.", Constants.MessageCategories.System)
		return ActionService.CreateState(profile, player)
	end

	GuService.ClearExpiredEffects(profile, ProgressionService.AppendLog)
	ProgressionService.UpdateDerivedCaps(profile)

	if profile.PendingCombat and actionName ~= Constants.Actions.CombatAction then
		ProgressionService.AppendLog(profile, "Resolve the combat encounter before continuing.", Constants.MessageCategories.Combat)
		return ActionService.CreateState(profile, player)
	end

	if profile.PendingEvent and actionName ~= Constants.Actions.ResolveEvent then
		ProgressionService.AppendLog(profile, "Resolve the road event before continuing.", Constants.MessageCategories.System)
		return ActionService.CreateState(profile, player)
	end

	local allowedInState, stateReason = isActionAllowedInState(profile, actionName)
	if not allowedInState then
		ProgressionService.AppendLog(profile, stateReason, Constants.MessageCategories.System)
		return ActionService.CreateState(profile, player)
	end

	if actionName ~= Constants.Actions.Refinement then
		pendingRefinements[player] = nil
	end

	if actionName == Constants.Actions.SetUiState then
		setUiState(profile, request)
	elseif actionName == Constants.Actions.Train then
		train(profile)
	elseif actionName == Constants.Actions.Work then
		work(profile)
	elseif actionName == Constants.Actions.Cultivate then
		cultivate(profile, request)
	elseif actionName == Constants.Actions.Explore then
		explore(profile)
	elseif getDirectionFromAction(actionName) then
		exploreDirection(profile, actionName)
	elseif actionName == Constants.Actions.Gather then
		startGathering(profile)
	elseif actionName == Constants.Actions.Rest then
		rest(profile)
	elseif actionName == Constants.Actions.CheckStatus then
		checkStatus(profile)
	elseif actionName == Constants.Actions.AttemptAwakening then
		ProgressionService.AttemptAwakening(profile)
	elseif actionName == Constants.Actions.Refinement then
		if getRequestMode(request) == "Stabilize" then
			stabilizeRefinement(player, profile)
		else
			startRefinement(player, profile)
		end
	elseif actionName == Constants.Actions.UseGu then
		useGu(profile, request)
	elseif actionName == Constants.Actions.CombineGu then
		combineGu(profile, request)
	elseif actionName == Constants.Actions.DropItem then
		dropItem(profile, request)
	elseif actionName == Constants.Actions.ResolveEvent then
		resolveEvent(profile, request)
	elseif actionName == Constants.Actions.CombatAction then
		combatAction(profile, request)
	elseif actionName == Constants.Actions.SetEnhancement then
		setEnhancement(profile, request)
	elseif actionName == Constants.Actions.ShopPurchase then
		shopPurchase(profile, request)
	elseif actionName == Constants.Actions.InnRest then
		innRest(profile, request)
	end

	return ActionService.CreateState(profile, player)
end

function ActionService.Release(player)
	pendingRefinements[player] = nil
end

return ActionService
