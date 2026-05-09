local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local EventService = require(script.Parent.EventService)

local GatheringService = {}

local nodeTypes = {
	{
		Key = "herb_timing",
		Name = "Pale Herb Patch",
		Text = "A patch of pale herbs trembles whenever your fingers move too quickly.",
		Category = Constants.MessageCategories.Gathering,
		Choices = {
			{
				Id = "time_cut",
				Label = "Time the cut",
				Text = "You wait for the stem to relax, then cut cleanly at the root.",
				Rewards = {
					Herbs = 4,
					[Constants.InventoryItems.BitterrootVine] = 1,
				},
				Cultivation = 3,
				Category = Constants.MessageCategories.Reward,
			},
			{
				Id = "fast_pull",
				Label = "Pull quickly",
				Text = "You gather quickly, but some stems bruise in your hand.",
				Rewards = {
					Herbs = 2,
				},
				Category = Constants.MessageCategories.Gathering,
			},
		},
	},
	{
		Key = "ore_rhythm",
		Name = "Ringing Ore Seam",
		Text = "A shallow ore seam rings with a brittle rhythm under the stone.",
		Category = Constants.MessageCategories.Gathering,
		Choices = {
			{
				Id = "steady_strikes",
				Label = "Strike steady rhythm",
				Text = "Three measured strikes split the seam without scattering it.",
				Rewards = {
					Ore = 3,
					[Constants.InventoryItems.DeepRockShard] = 1,
				},
				Cultivation = 2,
				Category = Constants.MessageCategories.Reward,
			},
			{
				Id = "force_open",
				Label = "Force it open",
				Text = "The seam cracks loudly. You keep some ore, but stone dust fills your lungs.",
				Rewards = {
					Ore = 2,
				},
				Damage = 4,
				Category = Constants.MessageCategories.Danger,
			},
		},
	},
	{
		Key = "unstable_material",
		Name = "Unstable Material",
		Text = "A strange material pulses in and out of focus, unstable enough to spoil if rushed.",
		Category = Constants.MessageCategories.Gathering,
		Choices = {
			{
				Id = "stabilize",
				Label = "Stabilize it",
				Text = "You steady your breath until the material stops trembling.",
				Rewards = {
					[Constants.InventoryItems.MarshMist] = 1,
					[Constants.InventoryItems.SpiritStoneDust] = 1,
				},
				Cultivation = 4,
				Category = Constants.MessageCategories.Reward,
			},
			{
				Id = "grab",
				Label = "Grab it fast",
				Text = "You seize the material before it fades, but the pulse snaps against your palm.",
				Rewards = {
					[Constants.InventoryItems.SpiritStoneDust] = 1,
				},
				Damage = 5,
				Category = Constants.MessageCategories.Danger,
			},
		},
	},
	{
		Key = "rare_node",
		Name = "Rare Root Node",
		Text = "A rare root curls through dark soil like a sleeping vein.",
		Category = Constants.MessageCategories.Gathering,
		Choices = {
			{
				Id = "careful",
				Label = "Careful harvest",
				Text = "You loosen the root one finger-width at a time and preserve its strange sap.",
				Rewards = {
					[Constants.InventoryItems.EarthrootResin] = 1,
					Herbs = 2,
				},
				Cultivation = 5,
				Category = Constants.MessageCategories.Reward,
			},
			{
				Id = "forceful",
				Label = "Forceful harvest",
				Text = "The root tears free and the ground shudders. Something nearby hears it.",
				Rewards = {
					Herbs = 3,
				},
				Combat = {
					EnemyName = "Root-Maddened Beast",
					MaxHealth = 38,
					Attack = 8,
					Reward = {
						[Constants.InventoryItems.BitterrootVine] = 1,
					},
				},
				Category = Constants.MessageCategories.Danger,
			},
		},
	},
}

local function clone(value)
	if type(value) ~= "table" then
		return value
	end

	local result = {}
	for key, child in pairs(value) do
		result[key] = clone(child)
	end

	return result
end

local function getNodeByKey(key)
	for _, node in ipairs(nodeTypes) do
		if node.Key == key then
			return node
		end
	end

	return nil
end

function GatheringService.CreatePrompt(profile, enhancement)
	local index = math.random(1, #nodeTypes)
	local prompt = clone(nodeTypes[index])
	local helper = enhancement or {}

	if (helper.RarePlant or 0) > 0 and prompt.Key ~= "rare_node" and math.random() < helper.RarePlant then
		local rareNode = getNodeByKey("rare_node")
		if rareNode then
			prompt = clone(rareNode)
		end
	end

	if helper.Stability > 0 then
		prompt.Text = `{prompt.Text} Your prepared method steadies the air around it.`
		for _, choice in ipairs(prompt.Choices) do
			choice.Damage = math.max(0, (choice.Damage or 0) - math.floor(helper.Stability * 10))
		end
	end

	if helper.Herb > 0 and prompt.Key == "herb_timing" then
		prompt.Choices[1].Rewards.Herbs += math.max(1, math.floor(helper.Herb * 4))
	end

	if helper.Ore > 0 and prompt.Key == "ore_rhythm" then
		prompt.Choices[1].Rewards.Ore += math.max(1, math.floor(helper.Ore * 5))
	end

	if helper.BeastOrCold > 0 and profile.Region == Constants.Regions.NorthernPlains then
		prompt.Choices[1].Rewards[Constants.InventoryItems.Frostfang] = 1
	end

	local flavor = EventService.RollGatherEvent(profile)
	prompt.Text = `{flavor.Text} {prompt.Text}`
	return prompt
end

return GatheringService
