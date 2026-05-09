local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local GuService = require(script.Parent.GuService)
local InventoryService = require(script.Parent.InventoryService)

local CombatEventService = {}

local function clamp(value, minimum, maximum)
	return math.max(minimum, math.min(maximum, value))
end

local function chooseOwnedGu(profile)
	for guId in pairs(Constants.GuDefinitions) do
		if GuService.OwnsGu(profile, guId) and GuService.GetCooldownRemaining(profile, guId) <= 0 then
			return guId
		end
	end

	return nil
end

local function chooseKillerMove(profile)
	for moveName in pairs(profile.DiscoveredCombinations or {}) do
		return moveName
	end

	return nil
end

function CombatEventService.Start(profile, combatData, openingText, appendLog)
	profile.PendingCombat = {
		EnemyName = combatData.EnemyName or "Road Beast",
		EnemyHealth = combatData.MaxHealth or 30,
		MaxEnemyHealth = combatData.MaxHealth or 30,
		Attack = combatData.Attack or 6,
		Reward = combatData.Reward or {},
		Round = 1,
		PreviousUiState = profile.UiState,
	}
	profile.UiState = Constants.UiStates.Combat

	appendLog(profile, openingText or `{profile.PendingCombat.EnemyName} blocks your path.`, Constants.MessageCategories.Combat)
end

local function enemyAttack(profile, combat, guarded, appendLog)
	local guardReduction = guarded and 0.55 or 1
	local vitalityReduction = math.floor((profile.Stats.Vitality or 0) / 4)
	local damage = math.max(1, math.floor((combat.Attack + math.random(0, 4) - vitalityReduction) * guardReduction))
	profile.Health = clamp(profile.Health - damage, 1, profile.MaxHealth)

	if profile.Health <= 1 then
		local previousUiState = combat.PreviousUiState
		profile.PendingCombat = nil
		profile.UiState = previousUiState or Constants.UiStates.Main
		profile.Fatigue = clamp(profile.Fatigue + 24, 0, profile.MaxFatigue)
		profile.Morale = clamp(profile.Morale - 8, 0, 100)
		appendLog(profile, "You are driven back before the killing blow lands. The road remembers your weakness.", Constants.MessageCategories.Danger)
		return
	end

	appendLog(profile, `{combat.EnemyName} strikes back for {damage} damage.`, Constants.MessageCategories.Combat)
end

local function finishVictory(profile, combat, appendLog)
	for itemName, amount in pairs(combat.Reward or {}) do
		if type(itemName) == "string" and type(amount) == "number" and amount > 0 then
			InventoryService.AddItem(profile, itemName, amount)
		end
	end

	profile.Morale = clamp(profile.Morale + 5, 0, 100)
	local previousUiState = combat.PreviousUiState
	profile.PendingCombat = nil
	profile.UiState = previousUiState or Constants.UiStates.Main
	appendLog(profile, `{combat.EnemyName} collapses. You claim what the road leaves behind.`, Constants.MessageCategories.Reward)
end

function CombatEventService.Resolve(profile, actionType, payload, appendLog)
	local combat = profile.PendingCombat
	if type(combat) ~= "table" then
		appendLog(profile, "No combat is unfolding.", Constants.MessageCategories.System)
		return
	end

	local damage = 0
	local guarded = false
	local skipEnemy = false

	if actionType == "Strike" then
		damage = math.max(1, (profile.Stats.Strength or 0) + math.random(3, 8))
		appendLog(profile, `You strike with mortal force for {damage} damage.`, Constants.MessageCategories.Combat)
	elseif actionType == "Defend" then
		guarded = true
		profile.Morale = clamp(profile.Morale + 1, 0, 100)
		appendLog(profile, "You settle your stance and guard your vitals.", Constants.MessageCategories.Combat)
	elseif actionType == "Flee" then
		local chance = clamp(0.38 + (profile.Stats.Agility or 0) * 0.025, 0.25, 0.82)
		if math.random() <= chance then
			local previousUiState = combat.PreviousUiState
			profile.PendingCombat = nil
			profile.UiState = previousUiState or Constants.UiStates.Main
			profile.Fatigue = clamp(profile.Fatigue + 8, 0, profile.MaxFatigue)
			appendLog(profile, "You break away and vanish down a bad path before the beast follows.", Constants.MessageCategories.Exploration)
			return
		end

		guarded = true
		appendLog(profile, "You try to flee, but the enemy cuts off your path.", Constants.MessageCategories.Danger)
	elseif actionType == "UseGu" then
		local guId = payload and payload.GuId or chooseOwnedGu(profile)
		if not guId or not GuService.UseGu(profile, guId, appendLog) then
			appendLog(profile, "No ready Gu answers the combat pressure.", Constants.MessageCategories.System)
			return
		else
			local definition = GuService.GetDefinition(guId)
			if definition.HealthRestore then
				skipEnemy = false
			else
				damage = (definition.Rank or 1) * 5 + math.random(1, 5)
			end
		end
	elseif actionType == "UseKillerMove" then
		local moveName = payload and payload.MoveName or chooseKillerMove(profile)
		local move = moveName and Constants.KillerMoveDefinitions[moveName]
		if not move or not profile.DiscoveredCombinations or not profile.DiscoveredCombinations[moveName] then
			appendLog(profile, "No discovered killer move holds under combat pressure.", Constants.MessageCategories.System)
			return
		elseif (profile.PrimevalEssence or 0) < (move.EssenceCost or 0) then
			appendLog(profile, "Primeval Essence is too thin for that killer move.", Constants.MessageCategories.Cultivation)
			return
		else
			profile.PrimevalEssence -= (move.EssenceCost or 0)
			profile.Fatigue = clamp(profile.Fatigue + (move.Fatigue or 0), 0, profile.MaxFatigue)
			local combatEffect = move.Combat or {}
			if combatEffect.Damage then
				damage = combatEffect.Damage + math.floor((profile.Stats.Spirit or 0) / 2)
			end
			if combatEffect.Heal then
				profile.Health = clamp(profile.Health + combatEffect.Heal, 0, profile.MaxHealth)
			end
			if combatEffect.Guard then
				guarded = true
			end
			if combatEffect.Control then
				combat.Attack = math.max(1, math.floor(combat.Attack * (1 - combatEffect.Control)))
			end
			if combatEffect.Flee then
				local chance = clamp(0.34 + (profile.Stats.Agility or 0) * 0.018 + combatEffect.Flee, 0.18, 0.86)
				if math.random() <= chance then
					local previousUiState = combat.PreviousUiState
					profile.PendingCombat = nil
					profile.UiState = previousUiState or Constants.UiStates.Main
					profile.Fatigue = clamp(profile.Fatigue + 5, 0, profile.MaxFatigue)
					appendLog(profile, `{moveName} opens a narrow retreat. You escape before the enemy can follow.`, Constants.MessageCategories.Exploration)
					return
				end

				guarded = true
				appendLog(profile, `{moveName} blurs your retreat, but the enemy keeps pace.`, Constants.MessageCategories.Danger)
			end
			appendLog(profile, `{moveName} manifests crudely. {move.Text}`, Constants.MessageCategories.Cultivation)
		end
	else
		appendLog(profile, "That combat response is no longer available.", Constants.MessageCategories.System)
		return
	end

	if damage > 0 then
		combat.EnemyHealth = math.max(0, combat.EnemyHealth - damage)
	end

	if combat.EnemyHealth <= 0 then
		finishVictory(profile, combat, appendLog)
		return
	end

	if not skipEnemy then
		enemyAttack(profile, combat, guarded, appendLog)
	end

	if profile.PendingCombat then
		profile.PendingCombat.Round += 1
	end
end

return CombatEventService
