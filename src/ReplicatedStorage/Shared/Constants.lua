local Constants = {}

Constants.DataStoreName = "TextCultivationRPG_Profile_v1"
Constants.DataStoreKeyPrefix = "profile_"
Constants.MaxLogEntries = 28

-- Development only: keep true while playtesting from a fresh profile in Studio.
-- Disable this before any public release so saved player progress is respected.
Constants.DEV_RESET_DATA = true

Constants.Aperture = {
	Unawakened = "Unawakened",
	Awakened = "Awakened",
}

Constants.Realms = {
	MortalEarly = "Mortal (Early)",
	MortalMiddle = "Mortal (Middle)",
	MortalLate = "Mortal (Late)",
	RankOneInitial = "Gu Master (Rank 1 Initial)",
}

Constants.MortalStages = {
	Early = "Early",
	Middle = "Middle",
	Late = "Late",
}

Constants.StageOrder = {
	Constants.MortalStages.Early,
	Constants.MortalStages.Middle,
	Constants.MortalStages.Late,
}

Constants.StageThresholds = {
	Early = 0,
	Middle = 35,
	Late = 70,
	Awakening = 100,
}

Constants.StageModifiers = {
	Early = {
		Cultivation = 1,
		Resources = 1,
		Fatigue = 1,
		Flavor = "Your body still resists disciplined circulation.",
	},
	Middle = {
		Cultivation = 1.18,
		Resources = 1.08,
		Fatigue = 0.95,
		Flavor = "Training settles into your bones with less wasted motion.",
	},
	Late = {
		Cultivation = 1.35,
		Resources = 1.15,
		Fatigue = 0.9,
		Flavor = "A mortal peak sits within reach, close enough to haunt each breath.",
	},
}

Constants.Regions = {
	Central = "Central Region",
	NorthernPlains = "Northern Plains",
	EasternSeas = "Eastern Seas",
	WesternDesert = "Western Desert",
	SouthernBorder = "Southern Border",
}

Constants.RegionOrder = {
	Constants.Regions.Central,
	Constants.Regions.NorthernPlains,
	Constants.Regions.EasternSeas,
	Constants.Regions.WesternDesert,
	Constants.Regions.SouthernBorder,
}

Constants.RegionFlavor = {
	["Central Region"] = "Trade roads and old clans make every rumor feel half-priced and half-true.",
	["Northern Plains"] = "Cold wind favors hard bodies, sharp eyes, and harsher choices.",
	["Eastern Seas"] = "Salt air carries patient trade, drifting stories, and calmer roads.",
	["Western Desert"] = "Dry heat punishes waste. Useful finds matter more here.",
	["Southern Border"] = "Dense growth hides herbs, insects, and things best left unnamed.",
}

Constants.MessageCategories = {
	System = "system",
	Cultivation = "cultivation",
	Exploration = "exploration",
	Gathering = "gathering",
	Combat = "combat",
	Danger = "danger",
	Reward = "reward",
}

Constants.EventCategories = {
	Neutral = "Neutral",
	Beneficial = "Beneficial",
	Dangerous = "Dangerous",
	Rare = "Rare",
	Mysterious = "Mysterious",
	Inheritance = "Inheritance",
}

Constants.ItemRarity = {
	Common = "Common",
	Uncommon = "Uncommon",
	Rare = "Rare",
}

Constants.ItemCategories = {
	Currency = "Currency",
	Herbs = "Herbs",
	Ore = "Ore",
	Food = "Food",
	Materials = "Materials",
	Equipment = "Equipment",
	Gu = "Gu",
}

Constants.Actions = {
	Train = "Train",
	Work = "Work",
	Cultivate = "Cultivate",
	Explore = "Explore",
	ExploreNorth = "ExploreNorth",
	ExploreEast = "ExploreEast",
	ExploreSouth = "ExploreSouth",
	ExploreWest = "ExploreWest",
	Gather = "Gather",
	Rest = "Rest",
	CheckStatus = "CheckStatus",
	AttemptAwakening = "AttemptAwakening",
	Refinement = "Refinement",
	UseGu = "UseGu",
	CombineGu = "CombineGu",
	DropItem = "DropItem",
	ResolveEvent = "ResolveEvent",
	CombatAction = "CombatAction",
	SetEnhancement = "SetEnhancement",
	ShopPurchase = "ShopPurchase",
	InnRest = "InnRest",
	SetUiState = "SetUiState",
}

Constants.UiStates = {
	Main = "Main",
	Village = "Village",
	Shop = "Shop",
	Inn = "Inn",
	Exploring = "Exploring",
	Combat = "Combat",
	Gathering = "Gathering",
	Cultivation = "Cultivation",
}

Constants.ActionOrder = {
	Constants.Actions.Train,
	Constants.Actions.Work,
	Constants.Actions.Cultivate,
	Constants.Actions.ExploreNorth,
	Constants.Actions.ExploreEast,
	Constants.Actions.ExploreSouth,
	Constants.Actions.ExploreWest,
	Constants.Actions.Gather,
	Constants.Actions.Rest,
	Constants.Actions.InnRest,
	Constants.Actions.CheckStatus,
	Constants.Actions.AttemptAwakening,
	Constants.Actions.Refinement,
}

Constants.RemoteNames = {
	ActionRequest = "ActionRequest",
	StateUpdate = "StateUpdate",
}

Constants.InventoryItems = {
	Copper = "Copper",
	Rice = "Rice",
	Herbs = "Herbs",
	Ore = "Ore",
	Ironwood = "Ironwood",
	SpiritStones = "SpiritStones",
	HealingPellet = "Healing Pellet",
	RefinementVessel = "Refinement Vessel",
	RefinementToolkit = "Refinement Toolkit",
	DriedMeat = "Dried Meat",
	Tea = "Tea",
	TravelRations = "Travel Rations",
	TravelGear = "Travel Gear",
	BasicVitalityGu = "Basic Vitality Gu",
	StrengthEnhancementGu = "Strength Enhancement Gu",
	SwiftstepGu = "Swiftstep Gu",
	SenseTraceGu = "Sense Trace Gu",
	GreenSproutGu = "Green Sprout Gu",
	BloodCoagulationGu = "Blood Coagulation Gu",
	SingleUseHealingPelletGu = "Single-use Healing Pellet Gu",
	FoldedBeddingGu = "Folded Bedding Gu",
	FoldedSleeveGu = "Folded Sleeve Gu",
	PocketHutGu = "Pocket Hut Gu",
	TravelSatchelGu = "Travel Satchel Gu",
	CourtyardShellGu = "Courtyard Shell Gu",
	HiddenChamberGu = "Hidden Chamber Gu",
}

Constants.GuType = {
	Reusable = "Reusable",
	Consumable = "Consumable",
}

Constants.GuIds = {
	BasicVitalityGu = "BasicVitalityGu",
	StrengthEnhancementGu = "StrengthEnhancementGu",
	SwiftstepGu = "SwiftstepGu",
	SenseTraceGu = "SenseTraceGu",
	GreenSproutGu = "GreenSproutGu",
	BloodCoagulationGu = "BloodCoagulationGu",
	SingleUseHealingPelletGu = "SingleUseHealingPelletGu",
}

Constants.ItemDefinitions = {
	Copper = {
		DisplayName = "Copper",
		Rarity = Constants.ItemRarity.Common,
		Category = Constants.ItemCategories.Currency,
		Tooltip = "Village currency used for food, fees, and crude supplies.",
	},
	Rice = {
		DisplayName = "Rice",
		Rarity = Constants.ItemRarity.Common,
		Category = Constants.ItemCategories.Food,
		Tooltip = "Simple food. Useful for long testing loops later.",
	},
	Herbs = {
		DisplayName = "Herbs",
		Rarity = Constants.ItemRarity.Common,
		Category = Constants.ItemCategories.Herbs,
		Tooltip = "Stackable medicinal plants used in awakening and refinement.",
	},
	Ore = {
		DisplayName = "Ore",
		Rarity = Constants.ItemRarity.Common,
		Category = Constants.ItemCategories.Ore,
		Tooltip = "Rough mineral chunks. A placeholder for future crafting.",
	},
	Ironwood = {
		DisplayName = "Ironwood",
		Rarity = Constants.ItemRarity.Uncommon,
		Category = Constants.ItemCategories.Materials,
		Tooltip = "Dense material gathered from stubborn old roots.",
	},
	SpiritStones = {
		DisplayName = "Spirit Stones",
		Rarity = Constants.ItemRarity.Uncommon,
		Category = Constants.ItemCategories.Currency,
		Tooltip = "Cloudy stones traded for cultivation goods and refinement supplies.",
	},
	["Healing Pellet"] = {
		DisplayName = "Healing Pellet",
		Rarity = Constants.ItemRarity.Common,
		Category = Constants.ItemCategories.Food,
		Tooltip = "A simple medicine pellet sold by cautious traders.",
		Icon = "HP",
	},
	["Refinement Vessel"] = {
		DisplayName = "Refinement Vessel",
		Rarity = Constants.ItemRarity.Uncommon,
		Category = Constants.ItemCategories.Equipment,
		Tooltip = "A placeholder tool that steadies beginner refinement attempts.",
		Icon = "RV",
	},
	["Refinement Toolkit"] = {
		DisplayName = "Refinement Toolkit",
		Rarity = Constants.ItemRarity.Uncommon,
		Category = Constants.ItemCategories.Equipment,
		Tooltip = "Simple clamps, jars, and ash brushes for cleaner beginner refinement.",
		Icon = "RT",
	},
	["Dried Meat"] = {
		DisplayName = "Dried Meat",
		Rarity = Constants.ItemRarity.Common,
		Category = Constants.ItemCategories.Food,
		Tooltip = "Dense travel food that steadies morale better than plain rice.",
		Icon = "DM",
	},
	Tea = {
		DisplayName = "Tea",
		Rarity = Constants.ItemRarity.Common,
		Category = Constants.ItemCategories.Food,
		Tooltip = "Cheap tea that calms the mind before cultivation.",
		Icon = "TE",
	},
	["Travel Rations"] = {
		DisplayName = "Travel Rations",
		Rarity = Constants.ItemRarity.Common,
		Category = Constants.ItemCategories.Food,
		Tooltip = "Preserved food for longer roads.",
		Icon = "TR",
	},
	["Travel Gear"] = {
		DisplayName = "Travel Gear",
		Rarity = Constants.ItemRarity.Common,
		Category = Constants.ItemCategories.Equipment,
		Tooltip = "Rope, oilcloth, and small hooks. Useful for future travel checks.",
		Icon = "TG",
	},
	["Basic Vitality Gu"] = {
		DisplayName = "Basic Vitality Gu",
		Rarity = Constants.ItemRarity.Rare,
		Category = Constants.ItemCategories.Gu,
		Tooltip = "A crude vitality Gu created through beginner refinement.",
		Icon = "BV",
		GuId = Constants.GuIds.BasicVitalityGu,
	},
	["Strength Enhancement Gu"] = {
		DisplayName = "Strength Enhancement Gu",
		Rarity = Constants.ItemRarity.Rare,
		Category = Constants.ItemCategories.Gu,
		Tooltip = "A living tool that briefly reinforces mortal muscle.",
		Icon = "ST",
		GuId = Constants.GuIds.StrengthEnhancementGu,
	},
	["Swiftstep Gu"] = {
		DisplayName = "Swiftstep Gu",
		Rarity = Constants.ItemRarity.Rare,
		Category = Constants.ItemCategories.Gu,
		Tooltip = "Lightens the step and improves field actions while active.",
		Icon = "SW",
		GuId = Constants.GuIds.SwiftstepGu,
	},
	["Sense Trace Gu"] = {
		DisplayName = "Sense Trace Gu",
		Rarity = Constants.ItemRarity.Rare,
		Category = Constants.ItemCategories.Gu,
		Tooltip = "Helps notice traces, hidden paths, and inheritance clues.",
		Icon = "SE",
		GuId = Constants.GuIds.SenseTraceGu,
	},
	["Green Sprout Gu"] = {
		DisplayName = "Green Sprout Gu",
		Rarity = Constants.ItemRarity.Rare,
		Category = Constants.ItemCategories.Gu,
		Tooltip = "Coaxes better harvests from ordinary terrain.",
		Icon = "GS",
		GuId = Constants.GuIds.GreenSproutGu,
	},
	["Blood Coagulation Gu"] = {
		DisplayName = "Blood Coagulation Gu",
		Rarity = Constants.ItemRarity.Rare,
		Category = Constants.ItemCategories.Gu,
		Tooltip = "Emergency defensive Gu that dulls dangerous wounds.",
		Icon = "BC",
		GuId = Constants.GuIds.BloodCoagulationGu,
	},
	["Single-use Healing Pellet Gu"] = {
		DisplayName = "Single-use Healing Pellet Gu",
		Rarity = Constants.ItemRarity.Uncommon,
		Category = Constants.ItemCategories.Gu,
		Tooltip = "A consumable healing pellet Gu. Restores health once.",
		Icon = "HP",
		GuId = Constants.GuIds.SingleUseHealingPelletGu,
	},
}

Constants.GuDefinitions = {
	BasicVitalityGu = {
		Id = Constants.GuIds.BasicVitalityGu,
		DisplayName = "Basic Vitality Gu",
		InventoryItem = Constants.InventoryItems.BasicVitalityGu,
		GuType = Constants.GuType.Reusable,
		IsConsumable = false,
		Rank = 1,
		Tags = { "Recovery" },
		PrimevalEssenceCost = 14,
		Cooldown = 28,
		HealthRestore = 28,
		RequiresAwakenedAperture = true,
		Description = "Restores health by guiding vitality through the body.",
	},
	StrengthEnhancementGu = {
		Id = Constants.GuIds.StrengthEnhancementGu,
		DisplayName = "Strength Enhancement Gu",
		InventoryItem = Constants.InventoryItems.StrengthEnhancementGu,
		GuType = Constants.GuType.Reusable,
		IsConsumable = false,
		Rank = 1,
		Tags = { "Blood", "Earth" },
		PrimevalEssenceCost = 18,
		Cooldown = 55,
		Duration = 35,
		StrengthBonus = 4,
		FatigueAfter = 10,
		RequiresAwakenedAperture = true,
		Description = "Temporarily strengthens the body, then leaves fatigue behind.",
	},
	SwiftstepGu = {
		Id = Constants.GuIds.SwiftstepGu,
		DisplayName = "Swiftstep Gu",
		InventoryItem = Constants.InventoryItems.SwiftstepGu,
		GuType = Constants.GuType.Reusable,
		IsConsumable = false,
		Rank = 1,
		Tags = { "Movement", "Wind" },
		PrimevalEssenceCost = 16,
		Cooldown = 45,
		Duration = 40,
		AgilityBonus = 4,
		ExploreGatherEfficiency = 1.2,
		RequiresAwakenedAperture = true,
		Description = "Improves movement rhythm during exploration and gathering.",
	},
	SenseTraceGu = {
		Id = Constants.GuIds.SenseTraceGu,
		DisplayName = "Sense Trace Gu",
		InventoryItem = Constants.InventoryItems.SenseTraceGu,
		GuType = Constants.GuType.Reusable,
		IsConsumable = false,
		Rank = 1,
		Tags = { "Detection" },
		PrimevalEssenceCost = 12,
		Cooldown = 50,
		Duration = 45,
		ExplorationLuck = 1.18,
		InheritanceBonus = 1.35,
		RequiresAwakenedAperture = true,
		Description = "Reveals subtle traces and improves hidden discovery odds.",
	},
	GreenSproutGu = {
		Id = Constants.GuIds.GreenSproutGu,
		DisplayName = "Green Sprout Gu",
		InventoryItem = Constants.InventoryItems.GreenSproutGu,
		GuType = Constants.GuType.Reusable,
		IsConsumable = false,
		Rank = 1,
		Tags = { "Recovery", "Earth" },
		PrimevalEssenceCost = 10,
		Cooldown = 42,
		Duration = 45,
		GatheringEfficiency = 1.25,
		ExtraMaterialChance = 0.18,
		RequiresAwakenedAperture = true,
		Description = "Improves herb harvests and may reveal extra material.",
	},
	BloodCoagulationGu = {
		Id = Constants.GuIds.BloodCoagulationGu,
		DisplayName = "Blood Coagulation Gu",
		InventoryItem = Constants.InventoryItems.BloodCoagulationGu,
		GuType = Constants.GuType.Reusable,
		IsConsumable = false,
		Rank = 2,
		Tags = { "Blood", "Recovery" },
		PrimevalEssenceCost = 22,
		Cooldown = 120,
		Duration = 50,
		DamageReduction = 0.45,
		RequiresAwakenedAperture = true,
		Description = "Emergency defense that reduces dangerous exploration wounds.",
	},
	SingleUseHealingPelletGu = {
		Id = Constants.GuIds.SingleUseHealingPelletGu,
		DisplayName = "Single-use Healing Pellet Gu",
		InventoryItem = Constants.InventoryItems.SingleUseHealingPelletGu,
		GuType = Constants.GuType.Consumable,
		IsConsumable = true,
		Rank = 1,
		Tags = { "Recovery" },
		PrimevalEssenceCost = 0,
		Cooldown = 0,
		HealthRestore = 36,
		RequiresAwakenedAperture = false,
		Description = "Consumed on use to restore health once.",
	},
}

Constants.MaterialCategories = {
	Plant = "Plant",
	Mineral = "Mineral",
	Beast = "Beast",
	Environmental = "Environmental",
	StrangeRare = "Strange/Rare",
}

Constants.MaterialDefinitions = {}

local function defineMaterial(id, displayName, category, rarity, weight, value, tendency, tooltip)
	Constants.InventoryItems[id] = displayName
	Constants.MaterialDefinitions[id] = {
		Id = id,
		DisplayName = displayName,
		Category = category,
		Rarity = rarity,
		Weight = weight,
		Value = value,
		Tendency = tendency,
	}
	Constants.ItemDefinitions[displayName] = {
		DisplayName = displayName,
		Rarity = rarity,
		Category = Constants.ItemCategories.Materials,
		Tooltip = tooltip,
		Icon = string.sub(displayName:gsub("%s+", ""), 1, 2):upper(),
	}
end

defineMaterial("EmberSand", "Ember Sand", Constants.MaterialCategories.Environmental, Constants.ItemRarity.Uncommon, 2, 7, "Fire/Instability", "Hot red sand that makes refinement livelier and less stable.")
defineMaterial("GhostReed", "Ghost Reed", Constants.MaterialCategories.Plant, Constants.ItemRarity.Uncommon, 1, 6, "Wind/Stealth", "Pale reed that bends without sound.")
defineMaterial("Veinstone", "Veinstone", Constants.MaterialCategories.Mineral, Constants.ItemRarity.Uncommon, 3, 8, "Earth/Blood", "Mineral threaded with red stone lines.")
defineMaterial("CaveEchoDew", "Cave Echo Dew", Constants.MaterialCategories.Environmental, Constants.ItemRarity.Rare, 1, 10, "Detection/Resonance", "Condensed dew that remembers hollow sounds.")
defineMaterial("BitterrootVine", "Bitterroot Vine", Constants.MaterialCategories.Plant, Constants.ItemRarity.Common, 1, 5, "Recovery/Plant", "A harsh vine used in crude recovery refinement.")
defineMaterial("Frostfang", "Frostfang", Constants.MaterialCategories.Beast, Constants.ItemRarity.Rare, 2, 11, "Water/Danger", "Cold fang shard taken from old hunting grounds.")
defineMaterial("HollowIron", "Hollow Iron", Constants.MaterialCategories.Mineral, Constants.ItemRarity.Uncommon, 3, 9, "Earth/Control", "Iron that rings faintly when carried.")
defineMaterial("MarshMist", "Marsh Mist", Constants.MaterialCategories.Environmental, Constants.ItemRarity.Uncommon, 1, 7, "Water/Control", "Bottled wet mist from low marsh ground.")
defineMaterial("Gravewater", "Gravewater", Constants.MaterialCategories.StrangeRare, Constants.ItemRarity.Rare, 2, 13, "Water/Stealth", "Still water with an old, sealed chill.")
defineMaterial("SleepingResin", "Sleeping Resin", Constants.MaterialCategories.Plant, Constants.ItemRarity.Rare, 2, 12, "Control/Recovery", "Amber resin that slows even a trembling hand.")
defineMaterial("SpiritStoneDust", "Spirit Stone Dust", Constants.MaterialCategories.Mineral, Constants.ItemRarity.Common, 1, 5, "Detection/Resonance", "Powdered spirit stone grit used as a poor but useful resonance medium.")
defineMaterial("EarthrootResin", "Earthroot Resin", Constants.MaterialCategories.Plant, Constants.ItemRarity.Uncommon, 2, 8, "Earth/Recovery", "Heavy root resin that can stand in for sturdier earth materials.")
defineMaterial("DeepRockShard", "Deep Rock Shard", Constants.MaterialCategories.Mineral, Constants.ItemRarity.Uncommon, 3, 9, "Earth/Control", "A dark stone shard from deep veins, useful when Veinstone is unavailable.")

Constants.MaterialSubstituteGroups = {
	EarthResonance = {
		Constants.InventoryItems.Veinstone,
		Constants.InventoryItems.HollowIron,
		Constants.InventoryItems.EarthrootResin,
		Constants.InventoryItems.DeepRockShard,
	},
	PerceptionResonance = {
		Constants.InventoryItems.CaveEchoDew,
		Constants.InventoryItems.SpiritStoneDust,
		Constants.InventoryItems.GhostReed,
	},
	Stability = {
		Constants.InventoryItems.SleepingResin,
		Constants.InventoryItems.MarshMist,
		Constants.InventoryItems.EarthrootResin,
	},
}

local function defineRankedGu(id, displayName, rank, tags, rarity, description)
	Constants.InventoryItems[id] = displayName
	Constants.ItemDefinitions[displayName] = {
		DisplayName = displayName,
		Rarity = rarity,
		Category = Constants.ItemCategories.Gu,
		Tooltip = description,
		Icon = string.sub(displayName:gsub("%s+", ""), 1, 2):upper(),
		GuId = id,
	}
	Constants.GuDefinitions[id] = {
		Id = id,
		DisplayName = displayName,
		InventoryItem = displayName,
		Rank = rank,
		Tags = tags,
		GuType = Constants.GuType.Reusable,
		IsConsumable = false,
		PrimevalEssenceCost = 8 + rank * 7,
		Cooldown = 28 + rank * 14,
		RequiresAwakenedAperture = true,
		Description = description,
	}
end

defineRankedGu("LanternMothGu", "Lantern Moth Gu", 1, { "Fire", "Detection" }, Constants.ItemRarity.Uncommon, "A faint light used for crude perception and warmth.")
defineRankedGu("HollowReedGu", "Hollow Reed Gu", 1, { "Wind", "Stealth" }, Constants.ItemRarity.Uncommon, "A thin Gu that favors quiet passage.")
defineRankedGu("BitterRootGu", "Bitter Root Gu", 1, { "Recovery", "Earth" }, Constants.ItemRarity.Uncommon, "A stubborn Gu with harsh recovery tendencies.")
defineRankedGu("ReturningBreathGu", "Returning Breath Gu", 1, { "Recovery", "Wind" }, Constants.ItemRarity.Uncommon, "A breathing aid for exhausted Gu Masters.")
defineRankedGu("StonePulseGu", "Stone Pulse Gu", 1, { "Earth", "Detection" }, Constants.ItemRarity.Uncommon, "A pulse-feeling Gu suited to hidden stone paths.")
defineRankedGu("SplitPupilGu", "Split Pupil Gu", 1, { "Detection", "Control" }, Constants.ItemRarity.Uncommon, "A crude observation Gu with unsettling focus.")
defineRankedGu("HollowBoneGu", "Hollow Bone Gu", 1, { "Wind", "Recovery" }, Constants.ItemRarity.Uncommon, "A light-bone Gu useful in strange movement experiments.")
defineRankedGu("IronStomachGu", "Iron Stomach Gu", 1, { "Earth", "Recovery" }, Constants.ItemRarity.Uncommon, "A practical Gu with survivalist tendencies.")
defineRankedGu("VeinMapGu", "Vein Map Gu", 1, { "Blood", "Detection" }, Constants.ItemRarity.Uncommon, "A mapping Gu that follows pulsing traces.")
defineRankedGu("AshenSkinGu", "Ashen Skin Gu", 1, { "Earth", "Recovery" }, Constants.ItemRarity.Uncommon, "A skin-hardening Gu that smells faintly of ash.")
defineRankedGu("FoldedBeddingGu", "Folded Bedding Gu", 1, { "Earth", "Recovery" }, Constants.ItemRarity.Uncommon, "A humble bedding Gu that improves rough outdoor rest.")
defineRankedGu("FoldedSleeveGu", "Folded Sleeve Gu", 1, { "Earth", "Control" }, Constants.ItemRarity.Uncommon, "A small storage Gu that folds materials into sleeve-space.")

defineRankedGu("EmberVeinGu", "Ember Vein Gu", 2, { "Fire", "Blood" }, Constants.ItemRarity.Rare, "A Rank 2 Gu with hot bloodline pressure.")
defineRankedGu("WidowWebGu", "Widow Web Gu", 2, { "Control", "Stealth" }, Constants.ItemRarity.Rare, "A binding Gu that leaves silk-fine traces.")
defineRankedGu("FrostbiteFangGu", "Frostbite Fang Gu", 2, { "Water", "Control" }, Constants.ItemRarity.Rare, "A cold biting Gu used in crude restraint.")
defineRankedGu("DrownedBellGu", "Drowned Bell Gu", 2, { "Water", "Detection" }, Constants.ItemRarity.Rare, "A muffled bell Gu that senses through stillness.")
defineRankedGu("ThousandStepGu", "Thousand Step Gu", 2, { "Movement", "Wind" }, Constants.ItemRarity.Rare, "A movement Gu for long, careful travel.")
defineRankedGu("PulseFangGu", "Pulse Fang Gu", 2, { "Blood", "Detection" }, Constants.ItemRarity.Rare, "A fang Gu that follows pulse and fear.")
defineRankedGu("MirrorShellGu", "Mirror Shell Gu", 2, { "Water", "Control" }, Constants.ItemRarity.Rare, "A reflective defensive shell Gu.")
defineRankedGu("FlickeringShadowGu", "Flickering Shadow Gu", 2, { "Stealth", "Movement" }, Constants.ItemRarity.Rare, "A shadowy Gu that dislikes direct attention.")
defineRankedGu("CrackingJointGu", "Cracking Joint Gu", 2, { "Earth", "Movement" }, Constants.ItemRarity.Rare, "A harsh movement Gu with bodily strain.")
defineRankedGu("WhisperThreadGu", "Whisper Thread Gu", 2, { "Wind", "Detection" }, Constants.ItemRarity.Rare, "A thread Gu that catches faint messages.")
defineRankedGu("SinkingMarshGu", "Sinking Marsh Gu", 2, { "Water", "Earth", "Control" }, Constants.ItemRarity.Rare, "A slow binding Gu with marsh tendencies.")
defineRankedGu("IronBloodGu", "Iron Blood Gu", 2, { "Blood", "Earth", "Recovery" }, Constants.ItemRarity.Rare, "A tough Rank 2 blood-reinforcing Gu.")
defineRankedGu("PocketHutGu", "Pocket Hut Gu", 2, { "Earth", "Recovery", "Control" }, Constants.ItemRarity.Rare, "A crude shelter Gu that makes unsafe rest less punishing.")
defineRankedGu("TravelSatchelGu", "Travel Satchel Gu", 2, { "Earth", "Movement" }, Constants.ItemRarity.Rare, "A storage Gu suited to longer field loops.")

defineRankedGu("EchoChamberGu", "Echo Chamber Gu", 3, { "Detection", "Control" }, Constants.ItemRarity.Rare, "A Rank 3 Gu that stores and returns echoes.")
defineRankedGu("SmolderingLungGu", "Smoldering Lung Gu", 3, { "Fire", "Recovery" }, Constants.ItemRarity.Rare, "A dangerous Gu that heats breath from within.")
defineRankedGu("SilentBurialGu", "Silent Burial Gu", 3, { "Earth", "Stealth", "Control" }, Constants.ItemRarity.Rare, "A burial Gu wrapped in silence.")
defineRankedGu("GravewaterGu", "Gravewater Gu", 3, { "Water", "Stealth" }, Constants.ItemRarity.Rare, "A still-water Gu with ancient cold.")
defineRankedGu("LanternGraveGu", "Lantern Grave Gu", 3, { "Fire", "Detection" }, Constants.ItemRarity.Rare, "A deathly lantern Gu for forbidden ruins.")
defineRankedGu("HollowSkyGu", "Hollow Sky Gu", 3, { "Wind", "Movement" }, Constants.ItemRarity.Rare, "A sky-light Gu with hollow movement.")
defineRankedGu("VeinDevouringGu", "Vein Devouring Gu", 3, { "Blood", "Control" }, Constants.ItemRarity.Rare, "A predatory vein Gu best left restrained.")
defineRankedGu("BoneChoirGu", "Bone Choir Gu", 3, { "Earth", "Detection" }, Constants.ItemRarity.Rare, "A bone Gu that answers in many small knocks.")
defineRankedGu("SleepingResinGu", "Sleeping Resin Gu", 3, { "Control", "Recovery" }, Constants.ItemRarity.Rare, "A sealing Gu with heavy stillness.")
defineRankedGu("BlackMireGu", "Black Mire Gu", 3, { "Water", "Earth", "Control" }, Constants.ItemRarity.Rare, "A Rank 3 mire Gu that drags motion into silence.")
defineRankedGu("CourtyardShellGu", "Courtyard Shell Gu", 3, { "Earth", "Recovery", "Control" }, Constants.ItemRarity.Rare, "A protected residence Gu with strong recovery potential.")
defineRankedGu("HiddenChamberGu", "Hidden Chamber Gu", 3, { "Stealth", "Control", "Earth" }, Constants.ItemRarity.Rare, "A deep internal storage Gu that hides weight from the road.")

Constants.GuDefinitions.FoldedBeddingGu.PrimevalEssenceCost = 6
Constants.GuDefinitions.FoldedBeddingGu.Cooldown = 35
Constants.GuDefinitions.FoldedBeddingGu.Duration = 90
Constants.GuDefinitions.FoldedBeddingGu.OutdoorRestBonus = 0.35

Constants.GuDefinitions.FoldedSleeveGu.PrimevalEssenceCost = 4
Constants.GuDefinitions.FoldedSleeveGu.Cooldown = 60
Constants.GuDefinitions.FoldedSleeveGu.Duration = 120
Constants.GuDefinitions.FoldedSleeveGu.CarryBonus = 8

Constants.GuDefinitions.PocketHutGu.PrimevalEssenceCost = 18
Constants.GuDefinitions.PocketHutGu.Cooldown = 95
Constants.GuDefinitions.PocketHutGu.Duration = 120
Constants.GuDefinitions.PocketHutGu.OutdoorRestBonus = 0.6
Constants.GuDefinitions.PocketHutGu.CarryBonus = 12
Constants.GuDefinitions.PocketHutGu.TravelFatigueReduction = 0.1

Constants.GuDefinitions.TravelSatchelGu.PrimevalEssenceCost = 16
Constants.GuDefinitions.TravelSatchelGu.Cooldown = 80
Constants.GuDefinitions.TravelSatchelGu.Duration = 140
Constants.GuDefinitions.TravelSatchelGu.CarryBonus = 18
Constants.GuDefinitions.TravelSatchelGu.TravelFatigueReduction = 0.12

Constants.GuDefinitions.CourtyardShellGu.PrimevalEssenceCost = 34
Constants.GuDefinitions.CourtyardShellGu.Cooldown = 180
Constants.GuDefinitions.CourtyardShellGu.Duration = 150
Constants.GuDefinitions.CourtyardShellGu.OutdoorRestBonus = 0.9
Constants.GuDefinitions.CourtyardShellGu.CarryBonus = 24
Constants.GuDefinitions.CourtyardShellGu.TravelFatigueReduction = 0.18

Constants.GuDefinitions.HiddenChamberGu.PrimevalEssenceCost = 30
Constants.GuDefinitions.HiddenChamberGu.Cooldown = 160
Constants.GuDefinitions.HiddenChamberGu.Duration = 180
Constants.GuDefinitions.HiddenChamberGu.CarryBonus = 36

Constants.KillerMoveDefinitions = {
	["Ash-Breath Step"] = { Tags = { "Fire", "Wind", "Movement" }, EssenceCost = 12, Fatigue = 4, Explore = { Travel = 1.2, Rare = 0.04 }, Combat = { Damage = 9 }, Text = "Heat, breath, and step align into a crude ash-colored movement." },
	["Buried Echo"] = { Tags = { "Earth", "Detection" }, EssenceCost = 10, Fatigue = 3, Explore = { Hidden = 0.06, Ore = 0.1 }, Gather = { Ore = 0.18 }, Combat = { Damage = 6 }, Text = "A muffled pulse returns from beneath your feet." },
	["Pale Marsh Binding"] = { Tags = { "Water", "Earth", "Control" }, EssenceCost = 14, Fatigue = 5, Gather = { Stability = 0.22 }, Combat = { Damage = 7, Control = 0.18 }, Text = "A pale marsh image gathers around the target point." },
	["Smoldering Blood Pulse"] = { Tags = { "Fire", "Blood" }, EssenceCost = 14, Fatigue = 7, Combat = { Damage = 13 }, Text = "A hot pulse crawls through the blood and fades." },
	["Silent Crossing"] = { Tags = { "Stealth", "Movement" }, EssenceCost = 11, Fatigue = 4, Explore = { DangerReduction = 0.18, AmbushReduction = 0.18 }, Combat = { Flee = 0.18 }, Text = "Your steps briefly lose their place in the room." },
	["Frosted Bell Resonance"] = { Tags = { "Water", "Detection" }, EssenceCost = 12, Fatigue = 4, Gather = { BeastOrCold = 0.2 }, Combat = { Damage = 8 }, Text = "A cold bell-note trembles where no bell hangs." },
	["Wandering Root Cycle"] = { Tags = { "Recovery", "Earth" }, EssenceCost = 10, Fatigue = 3, Gather = { Herb = 0.25, RarePlant = 0.12 }, Combat = { Heal = 8 }, Text = "A stubborn root-like cycle steadies your breath." },
	["Fractured Vein Sprint"] = { Tags = { "Blood", "Movement" }, EssenceCost = 13, Fatigue = 8, Explore = { Travel = 1.15, DangerReduction = -0.08 }, Combat = { Damage = 11 }, Text = "A risky pulse pushes motion through strained veins." },
	["Hollow Lantern Perception"] = { Tags = { "Fire", "Detection" }, EssenceCost = 10, Fatigue = 3, Explore = { Hidden = 0.08, Inheritance = 0.04 }, Combat = { Damage = 5 }, Text = "A hollow light opens a narrow line of sight." },
	["Quiet Mountain Shell"] = { Tags = { "Earth", "Recovery", "Control" }, EssenceCost = 13, Fatigue = 4, Gather = { Stability = 0.18, DangerReduction = 0.2 }, Combat = { Guard = 0.3 }, Text = "A quiet shell settles over the body like mountain shade." },
}

Constants.CultivationPath = {
	{ Id = "Mortal", Name = "Mortal", Threshold = 100, Difficulty = 0.55, Rank = 0, Essence = 0 },
	{ Id = "Rank1Initial", Name = "Rank 1 Initial", Threshold = 120, Difficulty = 0.62, Rank = 1, Essence = 100 },
	{ Id = "Rank1Middle", Name = "Rank 1 Middle", Threshold = 150, Difficulty = 0.68, Rank = 1, Essence = 115 },
	{ Id = "Rank1Upper", Name = "Rank 1 Upper", Threshold = 185, Difficulty = 0.74, Rank = 1, Essence = 130 },
	{ Id = "Rank1Peak", Name = "Rank 1 Peak", Threshold = 230, Difficulty = 0.8, Rank = 1, Essence = 150 },
	{ Id = "Rank2Initial", Name = "Rank 2 Initial", Threshold = 280, Difficulty = 0.92, Rank = 2, Essence = 190 },
	{ Id = "Rank2Middle", Name = "Rank 2 Middle", Threshold = 340, Difficulty = 1.02, Rank = 2, Essence = 220 },
	{ Id = "Rank2Upper", Name = "Rank 2 Upper", Threshold = 410, Difficulty = 1.12, Rank = 2, Essence = 250 },
	{ Id = "Rank2Peak", Name = "Rank 2 Peak", Threshold = 500, Difficulty = 1.24, Rank = 2, Essence = 285 },
	{ Id = "Rank3Initial", Name = "Rank 3 Initial", Threshold = 610, Difficulty = 1.38, Rank = 3, Essence = 330 },
	{ Id = "Rank3Middle", Name = "Rank 3 Middle", Threshold = 740, Difficulty = 1.52, Rank = 3, Essence = 380 },
	{ Id = "Rank3Upper", Name = "Rank 3 Upper", Threshold = 900, Difficulty = 1.68, Rank = 3, Essence = 430 },
	{ Id = "Rank3Peak", Name = "Rank 3 Peak", Threshold = 1100, Difficulty = 1.86, Rank = 3, Essence = 500 },
	{ Id = "Rank4Initial", Name = "Rank 4 Initial", Threshold = 0, Difficulty = 2.1, Rank = 4, Essence = 600 },
}

Constants.RegionalPowers = {
	["Central Region"] = { Structure = "sects", Names = { "Heavenly River Sect", "Nine Vault Sect", "Jade Harmony Sect", "Thousand Scripture Sect", "White Flame Sect" } },
	["Northern Plains"] = { Structure = "tribes", Names = { "Tuoba Tribe", "Murong Tribe", "Helan Tribe", "Batu Tribe", "Chagan Tribe" } },
	["Eastern Seas"] = { Structure = "merchant and coastal clans", Names = { "Lan Clan", "Hai Clan", "Ning Clan", "Su Clan", "Yu Clan" } },
	["Western Desert"] = { Structure = "survivalist clans", Names = { "Mo Clan", "Yan Clan", "Qiu Clan", "Sa Clan", "Huo Clan" } },
	["Southern Border"] = { Structure = "mountain clans", Names = { "Fang Clan", "Meng Clan", "Tang Clan", "Lei Clan", "Chi Clan" } },
}

Constants.NamePools = {
	Surnames = {
		["Central Region"] = { "Shen", "Bai", "Jade", "He", "Wei" },
		["Northern Plains"] = { "Tuoba", "Murong", "Helan", "Batu", "Chagan" },
		["Eastern Seas"] = { "Lan", "Hai", "Ning", "Su", "Yu" },
		["Western Desert"] = { "Mo", "Yan", "Qiu", "Sa", "Huo" },
		["Southern Border"] = { "Fang", "Meng", "Tang", "Lei", "Chi" },
	},
	Given = { "Qing", "Ren", "Yan", "Yue", "Kai", "Shu", "Ming", "Ruo", "Han", "Ling" },
}

Constants.MaxCarryWeight = 42

Constants.Scaling = {
	BaseEnergy = 72,
	EnergyPerRank = 13,
	EnergyPerVitality = 2,
	EnergyPerSpirit = 1,
	BaseCarryWeight = 34,
	CarryPerRank = 7,
	CarryPerStrength = 0.9,
	CarryPerVitality = 0.65,
	EssencePerSpirit = 4,
	EssencePerStageIndex = 2,
}

Constants.ApertureGrades = {
	["D Grade"] = {
		Capacity = 0.72,
		Recovery = 0.75,
		Cultivation = 0.82,
		Breakthrough = 0.05,
		Instability = -0.04,
		Description = "Poor reserves and slow recovery, but the aperture pressure stays comparatively calm.",
	},
	["C Grade"] = {
		Capacity = 1,
		Recovery = 1,
		Cultivation = 1,
		Breakthrough = 0.08,
		Instability = 0,
		Description = "Average capacity and recovery. A plain but workable aperture.",
	},
	["B Grade"] = {
		Capacity = 1.23,
		Recovery = 1.18,
		Cultivation = 1.14,
		Breakthrough = 0.12,
		Instability = 0.025,
		Description = "Good reserves and clean recovery. Foundation builds with less wasted effort.",
	},
	["A Grade"] = {
		Capacity = 1.48,
		Recovery = 1.36,
		Cultivation = 1.28,
		Breakthrough = 0.16,
		Instability = 0.06,
		Description = "Excellent reserves and strong recovery, with pressure that must be watched.",
	},
}

Constants.ApertureGradeOrder = {
	{ Grade = "D Grade", Weight = 34 },
	{ Grade = "C Grade", Weight = 42 },
	{ Grade = "B Grade", Weight = 18 },
	{ Grade = "A Grade", Weight = 6 },
}

Constants.ExtremePhysiques = {
	{
		Name = "Desolate Moon Physique",
		Description = "Extreme essence regeneration with a constant overload risk.",
		Danger = "Aperture overload pressure rises easily.",
		EssenceRecovery = 1.65,
		Cultivation = 1.12,
		Instability = 0.16,
	},
	{
		Name = "Blazing Sun Physique",
		Description = "Fire and aggression tendency, with punishing fatigue buildup.",
		Danger = "Forced action burns stamina quickly.",
		Cultivation = 1.18,
		Fatigue = 1.18,
		Instability = 0.09,
	},
	{
		Name = "Deep Earth Physique",
		Description = "Strong stability and endurance, but slower movement and cultivation.",
		Danger = "Progress arrives heavily and slowly.",
		Capacity = 1.18,
		Cultivation = 0.92,
		Breakthrough = 0.12,
		Instability = -0.08,
	},
	{
		Name = "Endless Tide Physique",
		Description = "Massive essence reserves with slower recovery rhythm.",
		Danger = "Empty reserves take longer to refill.",
		Capacity = 1.45,
		EssenceRecovery = 0.82,
		Instability = 0.07,
	},
	{
		Name = "Hollow Sky Physique",
		Description = "Movement and perception advantages, but fragile body stability.",
		Danger = "Body and aperture strain more easily.",
		Cultivation = 1.08,
		Perception = 2,
		Agility = 2,
		Instability = 0.12,
	},
	{
		Name = "Thousand Beast Physique",
		Description = "Beast and transformation tendency with unstable instinct pressure.",
		Danger = "Morale swings and danger events bite harder later.",
		Strength = 2,
		Vitality = 2,
		Instability = 0.11,
	},
	{
		Name = "Vein Devouring Physique",
		Description = "Absorbs essence quickly while aperture strain rises over time.",
		Danger = "Repeated cultivation increases strain.",
		EssenceRecovery = 1.35,
		Cultivation = 1.1,
		Instability = 0.14,
	},
	{
		Name = "Frozen Heart Physique",
		Description = "Control and suppression advantage with poor emotional recovery.",
		Danger = "Morale recovers slowly.",
		Breakthrough = 0.13,
		MoraleRecovery = 0.75,
		Instability = -0.03,
	},
	{
		Name = "Boundless Wood Physique",
		Description = "Recovery and growth advantage with weaker burst output.",
		Danger = "Sudden forceful methods are less efficient.",
		EssenceRecovery = 1.22,
		Cultivation = 1.08,
		HealthRecovery = 1.2,
	},
	{
		Name = "Sovereign Immortal Physique",
		Description = "Exceptional compatibility wrapped around catastrophic pressure buildup.",
		Danger = "Every advantage carries severe instability pressure.",
		Capacity = 1.55,
		EssenceRecovery = 1.45,
		Cultivation = 1.28,
		Breakthrough = 0.18,
		Instability = 0.24,
	},
}

Constants.EssenceStates = {
	[1] = {
		Initial = { Name = "Jade Green Copper Essence", Color = Color3.fromRGB(53, 196, 113) },
		Middle = { Name = "Pale Green Copper Essence", Color = Color3.fromRGB(137, 221, 144) },
		Upper = { Name = "Dark Green Copper Essence", Color = Color3.fromRGB(31, 132, 82) },
		Peak = { Name = "Black Green Copper Essence", Color = Color3.fromRGB(19, 84, 55) },
	},
	[2] = {
		Initial = { Name = "Light Red Steel Essence", Color = Color3.fromRGB(232, 96, 84) },
		Middle = { Name = "Scarlet Red Steel Essence", Color = Color3.fromRGB(206, 42, 45) },
		Upper = { Name = "Crimson Red Steel Essence", Color = Color3.fromRGB(154, 27, 39) },
		Peak = { Name = "Dark Red Steel Essence", Color = Color3.fromRGB(92, 19, 28) },
	},
	[3] = {
		Initial = { Name = "Light Silver Essence", Color = Color3.fromRGB(201, 207, 217) },
		Middle = { Name = "Blossom Silver Essence", Color = Color3.fromRGB(225, 214, 228) },
		Upper = { Name = "Bright Silver Essence", Color = Color3.fromRGB(236, 241, 246) },
		Peak = { Name = "Snow Silver Essence", Color = Color3.fromRGB(245, 248, 252) },
	},
	[4] = {
		Initial = { Name = "Light Gold Essence", Color = Color3.fromRGB(246, 211, 100) },
		Middle = { Name = "Bright Gold Essence", Color = Color3.fromRGB(255, 220, 64) },
		Upper = { Name = "Essence Gold", Color = Color3.fromRGB(225, 174, 44) },
		Peak = { Name = "True Gold Essence", Color = Color3.fromRGB(191, 132, 28) },
	},
	[5] = {
		Initial = { Name = "Light Purple Crystal Essence", Color = Color3.fromRGB(185, 145, 255) },
		Middle = { Name = "Violet Purple Crystal Essence", Color = Color3.fromRGB(146, 91, 236) },
		Upper = { Name = "Deep Purple Crystal Essence", Color = Color3.fromRGB(98, 50, 176) },
		Peak = { Name = "Crystal Purple Essence", Color = Color3.fromRGB(128, 82, 226) },
	},
}

Constants.CultivationOptions = {
	Short = {
		Label = "Short Cultivation",
		Energy = 8,
		Essence = 8,
		Progress = 8,
		Fatigue = 5,
		Stability = 0.02,
		Instability = 0.02,
		Description = "A careful circulation that leaves the aperture steadier.",
	},
	Long = {
		Label = "Long Cultivation",
		Energy = 18,
		Essence = 18,
		Progress = 22,
		Fatigue = 14,
		Stability = 0.035,
		Instability = 0.08,
		Description = "A deeper session that feeds the walls but builds pressure.",
	},
	Forced = {
		Label = "Forced Cultivation",
		Energy = 28,
		Essence = 30,
		Progress = 42,
		Fatigue = 28,
		Stability = -0.04,
		Instability = 0.22,
		Description = "A rough push for progress. Useful, dangerous, and never gentle.",
	},
}

Constants.InnOptions = {
	StreetRest = {
		Label = "Rest Outside",
		Copper = 0,
		SpiritStones = 0,
		Energy = 14,
		Fatigue = -10,
		Health = -2,
		Morale = -2,
		DangerChance = 0.16,
		TheftChance = 0.12,
		Description = "Free, unsafe, and barely restful.",
	},
	CheapRoom = {
		Label = "Cheap Room",
		Copper = 8,
		SpiritStones = 0,
		Energy = 34,
		Fatigue = -28,
		Health = 6,
		Morale = 3,
		WellRestedChance = 0.12,
		Description = "A thin bed, a bolt on the door, and enough quiet to recover.",
	},
	StandardRoom = {
		Label = "Standard Room",
		Copper = 18,
		SpiritStones = 0,
		Energy = 52,
		Fatigue = -44,
		Health = 12,
		Morale = 7,
		WellRestedChance = 0.28,
		Description = "Clean bedding, hot water, and fewer dreams of the road.",
	},
	PrivateRoom = {
		Label = "Private Room",
		Copper = 36,
		SpiritStones = 1,
		Energy = 72,
		Fatigue = -65,
		Health = 22,
		Morale = 13,
		WellRestedChance = 0.55,
		Description = "A guarded private room suited to serious recovery.",
	},
}

Constants.ExploreDirections = {
	North = {
		Action = Constants.Actions.ExploreNorth,
		Label = "Explore North",
		Flavor = "You head north, where the air thins and old tracks harden underfoot.",
		Danger = 1.12,
		Ore = 1.1,
	},
	East = {
		Action = Constants.Actions.ExploreEast,
		Label = "Explore East",
		Flavor = "You turn east, following pale light along worn trade traces.",
		Reward = 1.1,
		Inheritance = 1.05,
	},
	South = {
		Action = Constants.Actions.ExploreSouth,
		Label = "Explore South",
		Flavor = "You move south, where damp growth hides roots, insects, and half-buried signs.",
		Herb = 1.15,
		Danger = 1.05,
	},
	West = {
		Action = Constants.Actions.ExploreWest,
		Label = "Explore West",
		Flavor = "You walk west into harsher ground, where useful things are rarely unguarded.",
		Rare = 1.12,
		Danger = 1.08,
	},
}

Constants.ShopCatalog = {
	MaterialShop = {
		Label = "Material Shop",
		Items = {
			{ Id = "Herbs", ItemName = Constants.InventoryItems.Herbs, Amount = 4, Copper = 10, Stock = 999, Description = "Common herbs for refinement and healing tests." },
			{ Id = "Ore", ItemName = Constants.InventoryItems.Ore, Amount = 2, Copper = 12, Stock = 999, Description = "Rough ore for crude material experiments." },
			{ Id = "BitterrootVine", ItemName = Constants.InventoryItems.BitterrootVine, Amount = 1, Copper = 14, Stock = 999, Description = "Harsh plant material with recovery tendency." },
			{ Id = "SpiritStoneDust", ItemName = Constants.InventoryItems.SpiritStoneDust, Amount = 2, Copper = 16, Stock = 999, Description = "Cheap resonance substitute for unlucky refinement runs." },
			{ Id = "EarthrootResin", ItemName = Constants.InventoryItems.EarthrootResin, Amount = 1, Copper = 22, Stock = 999, Description = "Earth/recovery substitute material." },
			{ Id = "DeepRockShard", ItemName = Constants.InventoryItems.DeepRockShard, Amount = 1, Copper = 24, Stock = 999, Description = "Earth/control substitute material." },
			{ Id = "HollowIron", ItemName = Constants.InventoryItems.HollowIron, Amount = 1, Copper = 30, Stock = 999, Description = "A stronger earth/control substitute for steadier vessels." },
		},
	},
	GuShop = {
		Label = "Gu Shop",
		Items = {
			{ Id = "SingleUseHealingPelletGu", ItemName = Constants.InventoryItems.SingleUseHealingPelletGu, Amount = 1, Copper = 45, SpiritStones = 1, Stock = 999, Description = "A low-rank emergency Gu for harsh exploration loops." },
			{ Id = "BitterRootGu", ItemName = Constants.InventoryItems.BitterRootGu, Amount = 1, Copper = 60, SpiritStones = 1, Stock = 999, Description = "A common Rank 1 recovery Gu with a bitter aura." },
			{ Id = "HollowReedGu", ItemName = Constants.InventoryItems.HollowReedGu, Amount = 1, Copper = 64, SpiritStones = 1, Stock = 999, Description = "A damaged but usable Rank 1 stealth/movement Gu." },
			{ Id = "LanternMothGu", ItemName = Constants.InventoryItems.LanternMothGu, Amount = 1, Copper = 68, SpiritStones = 1, Stock = 999, Description = "A common Rank 1 detection Gu sold in a warm clay jar." },
			{ Id = "FoldedBeddingGu", ItemName = Constants.InventoryItems.FoldedBeddingGu, Amount = 1, Copper = 74, SpiritStones = 1, Stock = 999, Description = "A humble rest Gu favored by poor wanderers." },
			{ Id = "FoldedSleeveGu", ItemName = Constants.InventoryItems.FoldedSleeveGu, Amount = 1, Copper = 84, SpiritStones = 1, Stock = 999, Description = "A basic storage Gu with limited sleeve-space." },
		},
	},
	EquipmentShop = {
		Label = "Equipment Shop",
		Items = {
			{ Id = "RefinementVessel", ItemName = Constants.InventoryItems.RefinementVessel, Amount = 1, Copper = 35, Stock = 999, Description = "Placeholder vessel that steadies beginner refinement." },
			{ Id = "RefinementToolkit", ItemName = Constants.InventoryItems.RefinementToolkit, Amount = 1, Copper = 28, Stock = 999, Description = "Small tools that will support future refinement checks." },
			{ Id = "TravelGear", ItemName = Constants.InventoryItems.TravelGear, Amount = 1, Copper = 18, Stock = 999, Description = "Basic rope, hooks, cloth, and oil for uncertain roads." },
		},
	},
	FoodShop = {
		Label = "Food Shop",
		Items = {
			{ Id = "Rice", ItemName = Constants.InventoryItems.Rice, Amount = 3, Copper = 6, Stock = 999, Description = "Simple food for long roads." },
			{ Id = "DriedMeat", ItemName = Constants.InventoryItems.DriedMeat, Amount = 2, Copper = 12, Stock = 999, Description = "Dense food that keeps morale from slipping too quickly." },
			{ Id = "Tea", ItemName = Constants.InventoryItems.Tea, Amount = 2, Copper = 9, Stock = 999, Description = "Cheap tea for calm cultivation sessions." },
			{ Id = "TravelRations", ItemName = Constants.InventoryItems.TravelRations, Amount = 2, Copper = 14, Stock = 999, Description = "Road rations for future travel checks." },
			{ Id = "HealingPellet", ItemName = Constants.InventoryItems.HealingPellet, Amount = 1, Copper = 14, Stock = 999, Description = "Restores health through simple medicine use later." },
		},
	},
}

Constants.ShopItems = Constants.ShopCatalog.MaterialShop.Items

Constants.ActionCosts = {
	Train = {
		Energy = 10,
		Fatigue = 8,
	},
	Work = {
		Energy = 8,
		Fatigue = 10,
	},
	Explore = {
		Energy = 12,
		Fatigue = 12,
	},
	ExploreNorth = {
		Energy = 12,
		Fatigue = 12,
	},
	ExploreEast = {
		Energy = 12,
		Fatigue = 12,
	},
	ExploreSouth = {
		Energy = 12,
		Fatigue = 12,
	},
	ExploreWest = {
		Energy = 12,
		Fatigue = 12,
	},
	Gather = {
		Energy = 7,
		Fatigue = 7,
	},
	Awakening = {
		Energy = 35,
		Copper = 10,
		Herbs = 5,
		SpiritStones = 1,
	},
	Refinement = {
		Energy = 20,
		Copper = 6,
		Herbs = 3,
	},
}

Constants.StartingProfile = {
	Realm = Constants.Realms.MortalEarly,
	Aperture = Constants.Aperture.Unawakened,
	CultivationPathIndex = 1,
	CultivationStageName = "Mortal",
	CultivationStage = Constants.MortalStages.Early,
	CultivationName = "",
	Race = "Human",
	Region = Constants.Regions.Central,
	Background = "Commoner",

	Stats = {
		Strength = 5,
		Agility = 5,
		Vitality = 5,
		Spirit = 3,
		Perception = 3,
		Luck = 4,
	},

	MaxHealth = 100,
	Health = 100,
	MaxEnergy = 80,
	Energy = 80,
	MaxPrimevalEssence = 0,
	PrimevalEssence = 0,
	Fatigue = 0,
	MaxFatigue = 100,
	Morale = 50,
	CultivationProgress = 0,
	GuCooldowns = {},
	ActiveEffects = {},
	InheritanceClues = {},
	DiscoveredCombinations = {},
	PendingEvent = nil,
	PendingCombat = nil,
	SelectedEnhancement = nil,
	UiState = Constants.UiStates.Main,
	ApertureGrade = "C Grade",
	ApertureWall = "Unawakened aperture walls",
	ApertureStability = 0.42,
	ApertureInstability = 0.08,
	EssenceRecovery = 0,
	Physique = "Normal Physique",
	PhysiqueDescription = "No extreme physique has revealed itself.",
	PhysiqueDanger = "",
	PhysiqueRolled = false,
	WellRestedUntil = 0,
	LastNarrativeKeys = {},
	MaxCarryWeight = Constants.MaxCarryWeight,

	Inventory = {
		Copper = 8,
		Rice = 3,
		Herbs = 0,
		Ore = 0,
		Ironwood = 0,
		SpiritStones = 0,
		["Healing Pellet"] = 0,
		["Refinement Vessel"] = 0,
		["Refinement Toolkit"] = 0,
		["Dried Meat"] = 0,
		Tea = 0,
		["Travel Rations"] = 0,
		["Travel Gear"] = 0,
		["Basic Vitality Gu"] = 0,
		["Strength Enhancement Gu"] = 0,
		["Swiftstep Gu"] = 0,
		["Sense Trace Gu"] = 0,
		["Green Sprout Gu"] = 0,
		["Blood Coagulation Gu"] = 0,
		["Single-use Healing Pellet Gu"] = 1,
		["Folded Bedding Gu"] = 0,
		["Folded Sleeve Gu"] = 0,
		["Pocket Hut Gu"] = 0,
		["Travel Satchel Gu"] = 0,
		["Courtyard Shell Gu"] = 0,
		["Hidden Chamber Gu"] = 0,
	},

	Log = {
		{
			Text = "You are a mortal commoner with an unawakened aperture.",
			Category = Constants.MessageCategories.System,
			Time = 0,
		},
		{
			Text = "For now, survival, work, and discipline are enough.",
			Category = Constants.MessageCategories.Cultivation,
			Time = 0,
		},
	},
}

return Constants
