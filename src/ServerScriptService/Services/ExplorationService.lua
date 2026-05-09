local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local EventService = require(script.Parent.EventService)

local ExplorationService = {}

local function getDirectionData(direction)
	return Constants.ExploreDirections[direction] or Constants.ExploreDirections.North
end

local function getCombatChance(profile, directionData, enhancement)
	local base = 0.11 * (directionData.Danger or 1)
	base -= enhancement.AmbushReduction or 0
	base -= (enhancement.DangerReduction or 0) * 0.3
	base += math.max(0, 6 - (profile.Stats.Perception or 0)) * 0.006

	return math.clamp(base, 0.03, 0.24)
end

local function getTreasureEvent(directionData, enhancement)
	local reward = {
		Copper = math.random(5, 12),
	}

	if math.random() < 0.45 then
		reward[Constants.InventoryItems.SpiritStoneDust] = 1
	end

	return {
		Key = "direction_treasure",
		Name = "Hidden Pouch",
		Category = Constants.EventCategories.Beneficial,
		MessageCategory = Constants.MessageCategories.Reward,
		Text = `{directionData.Flavor} A torn pouch waits beneath loose stones, hidden just well enough to feel intentional.`,
		Rewards = reward,
		Cultivation = 3 + math.floor((enhancement.Hidden or 0) * 10),
	}
end

local function getResourceNode(direction, directionData, enhancement)
	if direction == "South" or math.random() < 0.5 then
		return {
			Key = "direction_herb_node",
			Name = "Damp Herb Node",
			Category = Constants.EventCategories.Beneficial,
			MessageCategory = Constants.MessageCategories.Gathering,
			Text = `{directionData.Flavor} You find pale stems growing where the soil darkens around your shadow.`,
			Rewards = {
				Herbs = 2 + math.floor((enhancement.Herb or 0) * 3),
			},
			Cultivation = 2,
		}
	end

	return {
		Key = "direction_ore_node",
		Name = "Shallow Stone Vein",
		Category = Constants.EventCategories.Beneficial,
		MessageCategory = Constants.MessageCategories.Gathering,
		Text = `{directionData.Flavor} A brittle ridge answers your footstep with a hollow mineral note.`,
		Rewards = {
			Ore = 1,
			[Constants.InventoryItems.DeepRockShard] = math.random() < 0.18 + (enhancement.Ore or 0) and 1 or nil,
		},
		Cultivation = 2,
	}
end

local function getCombatEvent(directionData)
	return {
		Key = "direction_starving_beast",
		Name = "Starving Beast",
		Category = Constants.EventCategories.Dangerous,
		MessageCategory = Constants.MessageCategories.Combat,
		Text = `{directionData.Flavor} A starving wolf blocks your path, ribs sharp beneath gray fur.`,
		Combat = {
			EnemyName = "Starving Wolf",
			MaxHealth = 34,
			Attack = 7,
			Reward = {
				Copper = 6,
				[Constants.InventoryItems.Frostfang] = 1,
			},
		},
	}
end

function ExplorationService.Roll(profile, direction, enhancement)
	local directionData = getDirectionData(direction)
	local helper = enhancement or {}
	local combatChance = getCombatChance(profile, directionData, helper)

	if math.random() < combatChance then
		return getCombatEvent(directionData)
	end

	local directionInheritanceBonus = math.max(0, (directionData.Inheritance or 1) - 1) * 0.04
	local inheritanceBonus = (helper.Inheritance or 0) + directionInheritanceBonus
	if inheritanceBonus > 0 then
		local inheritance = EventService.TryRollInheritance(profile, inheritanceBonus)
		if inheritance then
			inheritance.Text = `{directionData.Flavor} {inheritance.Text}`
			return inheritance
		end
	end

	local treasureChance = 0.11 * (directionData.Reward or 1) + (helper.Rare or 0)
	if math.random() < treasureChance then
		return getTreasureEvent(directionData, helper)
	end

	local nodeChance = 0.18 * (directionData.Herb or directionData.Ore or 1) + math.max(helper.Herb or 0, helper.Ore or 0)
	if math.random() < nodeChance then
		return getResourceNode(direction, directionData, helper)
	end

	local event = EventService.RollExplorationEvent(profile)
	event.Text = `{directionData.Flavor} {event.Text}`

	if (helper.Hidden or 0) > 0 and event.Category == Constants.EventCategories.Neutral then
		event.Cultivation = (event.Cultivation or 0) + 3
		event.Text = `{event.Text} A prepared sense catches one extra trace before it fades.`
	end

	return event
end

return ExplorationService
