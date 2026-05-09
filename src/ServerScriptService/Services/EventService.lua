local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local GuService = require(script.Parent.GuService)

local EventService = {}

local function getRegionWeight(event, region)
	if type(event.Regions) ~= "table" then
		return 1
	end

	return event.Regions[region] or 1
end

local function getStageWeight(event, stage)
	if type(event.Stages) ~= "table" then
		return 1
	end

	return event.Stages[stage] or 1
end

local function chooseWeighted(entries, profile, memoryKey)
	local candidates = {}
	local lastKey = profile.LastNarrativeKeys and profile.LastNarrativeKeys[memoryKey]

	for _, entry in ipairs(entries) do
		if entry.Key ~= lastKey then
			table.insert(candidates, entry)
		end
	end

	if #candidates == 0 then
		candidates = entries
	end

	local totalWeight = 0

	for _, entry in ipairs(candidates) do
		totalWeight += entry.Weight * getRegionWeight(entry, profile.Region) * getStageWeight(entry, profile.CultivationStage)
	end

	local roll = math.random() * totalWeight
	local cursor = 0

	for _, entry in ipairs(candidates) do
		cursor += entry.Weight * getRegionWeight(entry, profile.Region) * getStageWeight(entry, profile.CultivationStage)
		if roll <= cursor then
			profile.LastNarrativeKeys = type(profile.LastNarrativeKeys) == "table" and profile.LastNarrativeKeys or {}
			profile.LastNarrativeKeys[memoryKey] = entry.Key
			return entry
		end
	end

	return candidates[#candidates]
end

local function deepCopy(value)
	if type(value) ~= "table" then
		return value
	end

	local copy = {}
	for key, child in pairs(value) do
		copy[key] = deepCopy(child)
	end

	return copy
end

local function chooseRegionalPower(profile)
	local identity = Constants.RegionalPowers[profile.Region] or Constants.RegionalPowers[Constants.Regions.Central]
	local names = identity.Names or {}

	if #names == 0 then
		return "a forgotten power", identity.Structure or "powers"
	end

	return names[math.random(1, #names)], identity.Structure or "powers"
end

local function personalizeText(text, profile)
	if type(text) ~= "string" then
		return text
	end

	local powerName, structure = chooseRegionalPower(profile)
	local result = text:gsub("{power}", powerName)
	result = result:gsub("{structure}", structure)
	result = result:gsub("{region}", profile.Region or Constants.Regions.Central)

	return result
end

local function personalizeEvent(event, profile)
	local result = deepCopy(event)
	result.Text = personalizeText(result.Text, profile)
	result.Clue = personalizeText(result.Clue, profile)

	if result.ChoiceHint then
		result.Text = `{result.Text} {personalizeText(result.ChoiceHint, profile)}`
	end

	for _, choice in ipairs(result.Choices or {}) do
		choice.Label = personalizeText(choice.Label, profile)
		choice.Text = personalizeText(choice.Text, profile)
		choice.Clue = personalizeText(choice.Clue, profile)
	end

	return result
end

local actionFeedback = {
	Train = {
		{
			Key = "train_ache",
			Weight = 46,
			Outcome = "Normal",
			Category = Constants.MessageCategories.Cultivation,
			Text = "Your muscles ache slightly less than before.",
		},
		{
			Key = "train_breath",
			Weight = 34,
			Outcome = "Normal",
			Category = Constants.MessageCategories.Cultivation,
			Text = "Your breathing stabilizes more quickly.",
		},
		{
			Key = "train_clean_rhythm",
			Weight = 10,
			Outcome = "Critical",
			Category = Constants.MessageCategories.Cultivation,
			Text = "A clean rhythm carries you through the whole set.",
		},
		{
			Key = "train_strain",
			Weight = 8,
			Outcome = "Setback",
			Category = Constants.MessageCategories.Danger,
			Text = "A careless step strains your ankle.",
		},
		{
			Key = "train_remember",
			Weight = 2,
			Outcome = "Rare",
			Category = Constants.MessageCategories.Cultivation,
			Text = "For one breath, your body moves like it remembers a better version of itself.",
		},
	},
	Work = {
		{
			Key = "work_steady",
			Weight = 55,
			Outcome = "Normal",
			Category = Constants.MessageCategories.System,
			Text = "The day passes in steady labor.",
		},
		{
			Key = "work_overpay",
			Weight = 20,
			Outcome = "Critical",
			Category = Constants.MessageCategories.Reward,
			Text = "A merchant overpays for quick help.",
			Regions = {
				["Central Region"] = 1.25,
				["Eastern Seas"] = 1.2,
			},
		},
		{
			Key = "work_tool",
			Weight = 12,
			Outcome = "Setback",
			Category = Constants.MessageCategories.System,
			Text = "A broken tool slows the work.",
		},
		{
			Key = "work_route",
			Weight = 3,
			Outcome = "Rare",
			Category = Constants.MessageCategories.Exploration,
			Text = "An old clerk mentions a forgotten supply route.",
		},
	},
}

local explorationPools = {
	["Central Region"] = {
		{
			Key = "central_moss_altar",
			Weight = 28,
			Category = Constants.EventCategories.Neutral,
			MessageCategory = Constants.MessageCategories.Exploration,
			Text = "You follow faint tracks to a moss-covered stone altar.",
			Cultivation = 3,
		},
		{
			Key = "central_cart",
			Weight = 18,
			Category = Constants.EventCategories.Beneficial,
			MessageCategory = Constants.MessageCategories.Reward,
			Text = "An abandoned cart still has a hidden pouch under torn canvas.",
			Rewards = {
				Copper = 7,
				Rice = 1,
			},
		},
		{
			Key = "central_cold_road",
			Weight = 10,
			Category = Constants.EventCategories.Mysterious,
			MessageCategory = Constants.MessageCategories.Exploration,
			Text = "The road bends strangely, then returns you to the same old marker.",
			Cultivation = 5,
		},
	},
	["Northern Plains"] = {
		{
			Key = "north_claw_marks",
			Weight = 26,
			Category = Constants.EventCategories.Dangerous,
			MessageCategory = Constants.MessageCategories.Danger,
			Text = "Fresh claw marks score the frozen bark beside the path.",
			Damage = 11,
			Cultivation = 5,
		},
		{
			Key = "north_wounded_cry",
			Weight = 18,
			Category = Constants.EventCategories.Mysterious,
			MessageCategory = Constants.MessageCategories.Exploration,
			Text = "A cold wind carries the distant cry of something wounded.",
			Cultivation = 4,
		},
		{
			Key = "north_bone_cache",
			Weight = 14,
			Category = Constants.EventCategories.Rare,
			MessageCategory = Constants.MessageCategories.Reward,
			Text = "You find a hunter's old cache wedged beneath pale stones.",
			Rewards = {
				Ore = 2,
				SpiritStones = 1,
			},
		},
	},
	["Eastern Seas"] = {
		{
			Key = "east_tide_tracks",
			Weight = 28,
			Category = Constants.EventCategories.Neutral,
			MessageCategory = Constants.MessageCategories.Exploration,
			Text = "Tide-smoothed tracks vanish near a shrine of salt-white stone.",
			Cultivation = 3,
		},
		{
			Key = "east_trader",
			Weight = 20,
			Category = Constants.EventCategories.Beneficial,
			MessageCategory = Constants.MessageCategories.Reward,
			Text = "A lost trader pays you for directions back to the road.",
			Rewards = {
				Copper = 9,
				Rice = 1,
			},
		},
		{
			Key = "east_cave_wind",
			Weight = 9,
			Category = Constants.EventCategories.Mysterious,
			MessageCategory = Constants.MessageCategories.Exploration,
			Text = "Sea wind leaks from a cave wall that should be solid.",
			Cultivation = 5,
		},
	},
	["Western Desert"] = {
		{
			Key = "west_black_soil",
			Weight = 25,
			Category = Constants.EventCategories.Mysterious,
			MessageCategory = Constants.MessageCategories.Exploration,
			Text = "The sand gives way to black soil warm enough to sting.",
			Cultivation = 5,
		},
		{
			Key = "west_buried_cache",
			Weight = 16,
			Category = Constants.EventCategories.Beneficial,
			MessageCategory = Constants.MessageCategories.Reward,
			Text = "Your boot strikes a buried jar packed with trade scraps.",
			Rewards = {
				Copper = 6,
				Ore = 2,
			},
		},
		{
			Key = "west_dry_bite",
			Weight = 18,
			Category = Constants.EventCategories.Dangerous,
			MessageCategory = Constants.MessageCategories.Danger,
			Text = "A dry pit crumbles beneath you before you catch the edge.",
			Damage = 9,
			Cultivation = 4,
		},
	},
	["Southern Border"] = {
		{
			Key = "south_refusing_path",
			Weight = 26,
			Category = Constants.EventCategories.Mysterious,
			MessageCategory = Constants.MessageCategories.Exploration,
			Text = "The path bends as if the forest refuses to let you leave.",
			Cultivation = 5,
		},
		{
			Key = "south_twisting_roots",
			Weight = 18,
			Category = Constants.EventCategories.Beneficial,
			MessageCategory = Constants.MessageCategories.Reward,
			Text = "Twisted roots hide damp herbs and a strip of ironwood.",
			Rewards = {
				Herbs = 3,
				Ironwood = 1,
			},
		},
		{
			Key = "south_thorn_shadow",
			Weight = 16,
			Category = Constants.EventCategories.Dangerous,
			MessageCategory = Constants.MessageCategories.Danger,
			Text = "Thorns move after your sleeve. You pull free with shallow cuts.",
			Damage = 8,
			Cultivation = 4,
		},
	},
}

local gatheringPools = {
	["Central Region"] = {
		{ Key = "g_central_pale_herb", Weight = 28, Outcome = "Normal", Category = Constants.MessageCategories.Gathering, Text = "Pale herbs grow neatly beneath a rotting log." },
		{ Key = "g_central_hard_soil", Weight = 14, Outcome = "Rare", Category = Constants.MessageCategories.Reward, Text = "The soil hides something hard beneath the roots.", ExtraOre = true },
		{ Key = "g_central_bitter_stem", Weight = 10, Outcome = "Setback", Category = Constants.MessageCategories.Danger, Text = "A bitter stem stains your fingers and numbs the skin." },
	},
	["Northern Plains"] = {
		{ Key = "g_north_frost_root", Weight = 24, Outcome = "Normal", Category = Constants.MessageCategories.Gathering, Text = "Frost clings to a stubborn root with medicinal bite." },
		{ Key = "g_north_bone_grass", Weight = 14, Outcome = "Rare", Category = Constants.MessageCategories.Reward, Text = "Bone-white grass marks a healthier patch than usual." },
		{ Key = "g_north_hidden_thorn", Weight = 12, Outcome = "Setback", Category = Constants.MessageCategories.Danger, Text = "A hidden thorn tears your palm before snapping off." },
	},
	["Eastern Seas"] = {
		{ Key = "g_east_tide_leaf", Weight = 28, Outcome = "Normal", Category = Constants.MessageCategories.Gathering, Text = "Salt-damp leaves curl around a useful green stem." },
		{ Key = "g_east_bending_stem", Weight = 13, Outcome = "Rare", Category = Constants.MessageCategories.Reward, Text = "One stem bends toward you as if sensing your presence." },
		{ Key = "g_east_slippery_bank", Weight = 10, Outcome = "Setback", Category = Constants.MessageCategories.Danger, Text = "The riverbank slips, scattering half your gathered stems." },
	},
	["Western Desert"] = {
		{ Key = "g_west_dark_soil", Weight = 25, Outcome = "Normal", Category = Constants.MessageCategories.Gathering, Text = "Dark soil gathers beneath a stone where the heat breaks." },
		{ Key = "g_west_glass_root", Weight = 12, Outcome = "Rare", Category = Constants.MessageCategories.Reward, Text = "A glassy root reflects sunlight from under the sand." },
		{ Key = "g_west_dust_cough", Weight = 12, Outcome = "Setback", Category = Constants.MessageCategories.Danger, Text = "Dust fills your throat before you can cover your face." },
	},
	["Southern Border"] = {
		{ Key = "g_south_pulsing_root", Weight = 26, Outcome = "Normal", Category = Constants.MessageCategories.Gathering, Text = "Pale roots pulse faintly beneath a rotting log." },
		{ Key = "g_south_warm_pebble", Weight = 14, Outcome = "Rare", Category = Constants.MessageCategories.Reward, Text = "A pale root curls around a warm pebble." },
		{ Key = "g_south_watching_vines", Weight = 12, Outcome = "Setback", Category = Constants.MessageCategories.Danger, Text = "The vines feel almost watchful as you cut herbs free." },
	},
}

local inheritanceEvents = {
	{
		Key = "inheritance_tablet",
		Weight = 34,
		MessageCategory = Constants.MessageCategories.Reward,
		Text = "You notice a cracked stone tablet half-buried beneath twisted roots. The markings are ancient, but something about them draws your attention.",
		Rewards = {
			SpiritStones = 1,
		},
		Cultivation = 8,
	},
	{
		Key = "inheritance_false_wall",
		Weight = 24,
		MessageCategory = Constants.MessageCategories.Reward,
		Text = "The cave should have ended here, yet the wall gives way beneath your hand. A stale wind escapes from the darkness beyond.",
		Rewards = {
			["Sense Trace Gu"] = 1,
		},
	},
	{
		Key = "inheritance_sprout",
		Weight = 22,
		MessageCategory = Constants.MessageCategories.Reward,
		Text = "A green sprout grows from bare stone, untouched by weather or season.",
		Rewards = {
			["Green Sprout Gu"] = 1,
			Herbs = 4,
		},
	},
	{
		Key = "inheritance_swiftstep",
		Weight = 14,
		MessageCategory = Constants.MessageCategories.Reward,
		Text = "A strip of old cloth flutters without wind, wrapped around a tiny silver Gu shell.",
		Rewards = {
			["Swiftstep Gu"] = 1,
		},
	},
	{
		Key = "inheritance_strength",
		Weight = 12,
		MessageCategory = Constants.MessageCategories.Reward,
		Text = "Under a cracked training stone, you find a dormant Gu curled like a bronze seed.",
		Rewards = {
			["Strength Enhancement Gu"] = 1,
		},
	},
	{
		Key = "inheritance_blood",
		Weight = 7,
		MessageCategory = Constants.MessageCategories.Reward,
		Text = "A rust-red vial hums inside a sealed niche. The Gu within barely stirs.",
		Rewards = {
			["Blood Coagulation Gu"] = 1,
		},
	},
	{
		Key = "inheritance_clue",
		Weight = 30,
		MessageCategory = Constants.MessageCategories.Exploration,
		Text = "You copy a broken diagram before the old wall crumbles into dust.",
		Clue = "Broken diagram of a sealed beginner inheritance.",
		Cultivation = 5,
	},
}

local function addExploration(region, event)
	table.insert(explorationPools[region], event)
end

local function addGathering(region, event)
	table.insert(gatheringPools[region], event)
end

addExploration(Constants.Regions.Central, {
	Key = "central_silent_cart",
	Name = "Silent Cart",
	Weight = 14,
	Category = Constants.EventCategories.Neutral,
	MessageCategory = Constants.MessageCategories.Exploration,
	Text = "A silent cart waits beside the road, its wheels half-sunk in mud. A faded {power} seal hangs from the axle.",
	Choices = {
		{
			Id = "search",
			Label = "Search the cart",
			Text = "You search beneath the cracked boards and find old travel goods wrapped in wax cloth.",
			Rewards = {
				Copper = 8,
				[Constants.InventoryItems.GhostReed] = 1,
			},
			Category = Constants.MessageCategories.Reward,
		},
		{
			Id = "mark",
			Label = "Inspect surroundings",
			Text = "You copy the damaged seal and notice fresh prints circling back toward the cart.",
			Clue = "A damaged cart seal connected to {power}.",
			Combat = {
				EnemyName = "Cart Ambusher",
				MaxHealth = 32,
				Attack = 7,
				Reward = {
					Copper = 12,
					[Constants.InventoryItems.SpiritStoneDust] = 1,
				},
			},
			Category = Constants.MessageCategories.Danger,
		},
		{
			Id = "leave",
			Label = "Leave",
			Text = "You leave the cart untouched. The road behind you grows quiet again.",
			Morale = 1,
			Category = Constants.MessageCategories.Exploration,
		},
	},
})

addExploration(Constants.Regions.Central, {
	Key = "central_stone_beneath_moss",
	Name = "Stone Beneath Moss",
	Weight = 12,
	Category = Constants.EventCategories.Mysterious,
	MessageCategory = Constants.MessageCategories.Exploration,
	Text = "Moss peels away from a buried stone. The carved lines resemble an old {structure} route mark.",
	Rewards = {
		[Constants.InventoryItems.Veinstone] = 1,
	},
	Cultivation = 5,
})

addExploration(Constants.Regions.Central, {
	Key = "central_sealed_well",
	Name = "Sealed Well",
	Weight = 8,
	Category = Constants.EventCategories.Rare,
	MessageCategory = Constants.MessageCategories.Exploration,
	Text = "A sealed well hums faintly behind a collapsed village shrine.",
	Choices = {
		{
			Id = "listen",
			Label = "Listen below",
			Text = "The well answers with a hollow drip. You bottle a little echoing dew.",
			Rewards = {
				[Constants.InventoryItems.CaveEchoDew] = 1,
			},
			Category = Constants.MessageCategories.Reward,
		},
		{
			Id = "leave",
			Label = "Leave a talisman",
			Text = "You leave a crude warning mark. The air grows lighter as you step away.",
			Morale = 4,
			Cultivation = 4,
			Category = Constants.MessageCategories.Cultivation,
		},
	},
})

addExploration(Constants.Regions.NorthernPlains, {
	Key = "north_faint_cry_fog",
	Name = "Faint Cry Beneath Fog",
	Weight = 17,
	Category = Constants.EventCategories.Dangerous,
	MessageCategory = Constants.MessageCategories.Danger,
	Text = "A faint cry trembles beneath low fog. Tufts of frozen fur mark the snow.",
	Choices = {
		{
			Id = "approach",
			Label = "Approach carefully",
			Text = "The fog hides a wounded beast. You escape with a cold fang shard.",
			Rewards = {
				[Constants.InventoryItems.Frostfang] = 1,
			},
			Damage = 9,
			Category = Constants.MessageCategories.Danger,
		},
		{
			Id = "circle",
			Label = "Circle wide",
			Text = "You circle the fog and learn where the ground gives way.",
			Cultivation = 6,
			Category = Constants.MessageCategories.Exploration,
		},
	},
})

addExploration(Constants.Regions.NorthernPlains, {
	Key = "north_warm_snow",
	Name = "Warm Snow",
	Weight = 9,
	Category = Constants.EventCategories.Rare,
	MessageCategory = Constants.MessageCategories.Exploration,
	Text = "Warm snow falls upward for three breaths near an abandoned tribal marker.",
	Rewards = {
		[Constants.InventoryItems.Frostfang] = 1,
		[Constants.InventoryItems.MarshMist] = 1,
	},
	Cultivation = 7,
})

addExploration(Constants.Regions.EasternSeas, {
	Key = "east_breathing_cave",
	Name = "Breathing Cave",
	Weight = 13,
	Category = Constants.EventCategories.Mysterious,
	MessageCategory = Constants.MessageCategories.Exploration,
	Text = "A coastal cave breathes in slow intervals, each exhale tasting of old salt and sealed wood.",
	Choices = {
		{
			Id = "enter",
			Label = "Enter between breaths",
			Text = "You move with the cave's rhythm and collect dew from a listening stone.",
			Rewards = {
				[Constants.InventoryItems.CaveEchoDew] = 1,
			},
			Cultivation = 5,
			Category = Constants.MessageCategories.Reward,
		},
		{
			Id = "wait",
			Label = "Wait outside",
			Text = "A trader from {power} passes by and pays for your warning.",
			Rewards = {
				Copper = 10,
			},
			Category = Constants.MessageCategories.Reward,
		},
	},
})

addExploration(Constants.Regions.EasternSeas, {
	Key = "east_sealed_well",
	Name = "Sealed Well",
	Weight = 8,
	Category = Constants.EventCategories.Rare,
	MessageCategory = Constants.MessageCategories.Exploration,
	Text = "A stone well stands above the tide line, sealed with bronze rings green from salt.",
	Rewards = {
		[Constants.InventoryItems.MarshMist] = 1,
		[Constants.InventoryItems.CaveEchoDew] = 1,
	},
	Cultivation = 4,
})

addExploration(Constants.Regions.WesternDesert, {
	Key = "west_empty_campfire",
	Name = "Empty Campfire",
	Weight = 18,
	Category = Constants.EventCategories.Neutral,
	MessageCategory = Constants.MessageCategories.Exploration,
	Text = "An empty campfire still gives off heat. Boot marks show a survivalist clan left in haste.",
	Rewards = {
		[Constants.InventoryItems.EmberSand] = 1,
		Rice = 1,
	},
})

addExploration(Constants.Regions.WesternDesert, {
	Key = "west_warm_snow",
	Name = "Warm Snow",
	Weight = 7,
	Category = Constants.EventCategories.Rare,
	MessageCategory = Constants.MessageCategories.Exploration,
	Text = "White ash falls like warm snow over a dune where no fire burns.",
	Rewards = {
		[Constants.InventoryItems.EmberSand] = 2,
		[Constants.InventoryItems.HollowIron] = 1,
	},
	Cultivation = 6,
})

addExploration(Constants.Regions.SouthernBorder, {
	Key = "south_crooked_tree",
	Name = "Crooked Tree",
	Weight = 16,
	Category = Constants.EventCategories.Mysterious,
	MessageCategory = Constants.MessageCategories.Exploration,
	Text = "A crooked tree leans over the trail. Its bark has been cut with mountain clan warning marks.",
	Choices = {
		{
			Id = "cut_root",
			Label = "Cut a root",
			Text = "The root bleeds bitter sap, but the vine beneath it is useful.",
			Rewards = {
				[Constants.InventoryItems.BitterrootVine] = 1,
			},
			Damage = 5,
			Category = Constants.MessageCategories.Danger,
		},
		{
			Id = "study_marks",
			Label = "Study the marks",
			Text = "You recognize a repeated symbol used by {power} scouts.",
			Clue = "A crooked-tree warning linked to {power}.",
			Cultivation = 5,
			Category = Constants.MessageCategories.Exploration,
		},
	},
})

addExploration(Constants.Regions.SouthernBorder, {
	Key = "south_breathing_cave",
	Name = "Breathing Cave",
	Weight = 10,
	Category = Constants.EventCategories.Mysterious,
	MessageCategory = Constants.MessageCategories.Exploration,
	Text = "The cave mouth breathes warm mist. Roots around it tighten when you step close.",
	Rewards = {
		[Constants.InventoryItems.CaveEchoDew] = 1,
		[Constants.InventoryItems.SleepingResin] = 1,
	},
	Damage = 5,
	Cultivation = 5,
})

addGathering(Constants.Regions.Central, { Key = "g_central_veinstone", Weight = 9, Outcome = "Rare", Category = Constants.MessageCategories.Reward, Text = "A mossy ridge hides a red-lined stone chip.", Rewards = { [Constants.InventoryItems.Veinstone] = 1 } })
addGathering(Constants.Regions.NorthernPlains, { Key = "g_north_frostfang", Weight = 8, Outcome = "Rare", Category = Constants.MessageCategories.Reward, Text = "Frozen grass circles a broken fang half-buried in snow.", Rewards = { [Constants.InventoryItems.Frostfang] = 1 } })
addGathering(Constants.Regions.EasternSeas, { Key = "g_east_marsh_mist", Weight = 10, Outcome = "Rare", Category = Constants.MessageCategories.Reward, Text = "Mist gathers under a reed basket and refuses to scatter.", Rewards = { [Constants.InventoryItems.MarshMist] = 1 } })
addGathering(Constants.Regions.WesternDesert, { Key = "g_west_ember_sand", Weight = 10, Outcome = "Rare", Category = Constants.MessageCategories.Reward, Text = "Red sand clings to your palm with a faint inner heat.", Rewards = { [Constants.InventoryItems.EmberSand] = 1 } })
addGathering(Constants.Regions.SouthernBorder, { Key = "g_south_sleeping_resin", Weight = 7, Outcome = "Rare", Category = Constants.MessageCategories.Reward, Text = "Amber resin sleeps inside a split branch, heavy and still.", Rewards = { [Constants.InventoryItems.SleepingResin] = 1 } })

table.insert(inheritanceEvents, {
	Key = "inheritance_refinement_notes",
	Weight = 22,
	MessageCategory = Constants.MessageCategories.Reward,
	Text = "Cracked refinement notes lie pressed under a stone seal. The author wrote as if someone was chasing them.",
	Clue = "Cracked Refinement Notes",
	Rewards = {
		[Constants.InventoryItems.CaveEchoDew] = 1,
	},
	Cultivation = 7,
})

table.insert(inheritanceEvents, {
	Key = "inheritance_killer_fragment",
	Weight = 18,
	MessageCategory = Constants.MessageCategories.Reward,
	Text = "An incomplete killer move fragment describes Gu breathing together like mismatched instruments.",
	Clue = "Incomplete Killer Move Fragment",
	Rewards = {
		[Constants.InventoryItems.LanternMothGu] = 1,
	},
})

table.insert(inheritanceEvents, {
	Key = "inheritance_strange_materials",
	Weight = 20,
	MessageCategory = Constants.MessageCategories.Reward,
	Text = "A rotten chest opens to reveal strange materials wrapped in brittle black paper.",
	Clue = "Strange Materials",
	Rewards = {
		[Constants.InventoryItems.Gravewater] = 1,
		[Constants.InventoryItems.HollowIron] = 1,
	},
})

table.insert(inheritanceEvents, {
	Key = "inheritance_residual_will",
	Weight = 12,
	MessageCategory = Constants.MessageCategories.Danger,
	Text = "A residual will wakes inside a clay mask and asks your cultivation name before cracking apart.",
	Clue = "Residual Will Encounter",
	Cultivation = 10,
	Damage = 6,
})

table.insert(inheritanceEvents, {
	Key = "inheritance_aperture_tempering",
	Weight = 14,
	MessageCategory = Constants.MessageCategories.Cultivation,
	Text = "A thin bone slip records an aperture tempering method, incomplete but strangely gentle.",
	Clue = "Aperture Tempering Method",
	Rewards = {
		SpiritStones = 2,
	},
	Cultivation = 9,
})

table.insert(inheritanceEvents, {
	Key = "inheritance_damaged_gu",
	Weight = 13,
	MessageCategory = Constants.MessageCategories.Reward,
	Text = "A damaged Gu sleeps in a cracked jade cup. It twitches when your shadow passes over it.",
	Clue = "Damaged Gu",
	Rewards = {
		[Constants.InventoryItems.HollowReedGu] = 1,
	},
})

table.insert(inheritanceEvents, {
	Key = "inheritance_hidden_route",
	Weight = 16,
	MessageCategory = Constants.MessageCategories.Exploration,
	Text = "A hidden route fragment names a valley omitted from every common map.",
	Clue = "Hidden Route Fragment tied to {power}.",
	Cultivation = 6,
})

table.insert(inheritanceEvents, {
	Key = "inheritance_observation_notes",
	Weight = 11,
	MessageCategory = Constants.MessageCategories.Reward,
	Text = "Forbidden observation notes describe staring at shadows until the shadows stare back.",
	Clue = "Forbidden Observation Notes",
	Rewards = {
		[Constants.InventoryItems.SplitPupilGu] = 1,
	},
})

table.insert(inheritanceEvents, {
	Key = "inheritance_beast_contract",
	Weight = 10,
	MessageCategory = Constants.MessageCategories.Exploration,
	Text = "A beast contract fragment is scratched onto cured hide. Most names have been cut away.",
	Clue = "Beast Contract Fragment",
	Rewards = {
		[Constants.InventoryItems.Frostfang] = 1,
	},
})

table.insert(inheritanceEvents, {
	Key = "inheritance_essence_vessel",
	Weight = 9,
	MessageCategory = Constants.MessageCategories.Reward,
	Text = "An essence vessel rests in a niche lined with old ash. Its surface is warm despite the dust.",
	Clue = "Essence Vessel",
	Rewards = {
		SpiritStones = 3,
		[Constants.InventoryItems.EmberSand] = 1,
	},
})

function EventService.RollActionFeedback(actionName, profile)
	local entries = actionFeedback[actionName]
	if not entries then
		return nil
	end

	return chooseWeighted(entries, profile, actionName)
end

function EventService.RollGatherEvent(profile)
	local pool = gatheringPools[profile.Region] or gatheringPools[Constants.Regions.Central]
	return personalizeEvent(chooseWeighted(pool, profile, "Gather"), profile)
end

function EventService.TryRollInheritance(profile, bonusChance)
	local modifiers = GuService.GetCombinedModifiers(profile)
	local baseChance = 0.025
	local statBonus = ((profile.Stats.Perception or 0) + (profile.Stats.Luck or 0)) * 0.002
	local chance = math.min(0.22, (baseChance + statBonus) * modifiers.InheritanceBonus + (bonusChance or 0))

	if math.random() > chance then
		return nil
	end

	local event = personalizeEvent(chooseWeighted(inheritanceEvents, profile, "Inheritance"), profile)
	event.Category = Constants.EventCategories.Inheritance
	return event
end

function EventService.RollExplorationEvent(profile)
	local inheritance = EventService.TryRollInheritance(profile)
	if inheritance then
		return inheritance
	end

	local pool = explorationPools[profile.Region] or explorationPools[Constants.Regions.Central]
	local modifiers = GuService.GetCombinedModifiers(profile)
	local event = chooseWeighted(pool, profile, "Explore")

	if modifiers.ExplorationLuck > 1 and event.Category == Constants.EventCategories.Dangerous and math.random() < 0.25 then
		local fallback = {
			Key = "trace_warning",
			Weight = 1,
			Category = Constants.EventCategories.Mysterious,
			MessageCategory = Constants.MessageCategories.Exploration,
			Text = "A faint trace warns you away from a bad path before it closes behind you.",
			Cultivation = 4,
		}
		profile.LastNarrativeKeys.Explore = fallback.Key
		return fallback
	end

	return personalizeEvent(event, profile)
end

return EventService
