export type Stats = {
	Strength: number,
	Agility: number,
	Vitality: number,
	Spirit: number,
	Perception: number,
	Luck: number,
}

export type Inventory = {
	[string]: number,
}

export type GuCooldowns = {
	[string]: number,
}

export type ActiveEffect = {
	ExpiresAt: number,
	StrengthBonus: number?,
	AgilityBonus: number?,
	ExploreGatherEfficiency: number?,
	ExplorationLuck: number?,
	InheritanceBonus: number?,
	GatheringEfficiency: number?,
	ExtraMaterialChance: number?,
	DamageReduction: number?,
	OutdoorRestBonus: number?,
	CarryBonus: number?,
	TravelFatigueReduction: number?,
	FatigueAfter: number?,
}

export type ActiveEffects = {
	[string]: ActiveEffect,
}

export type LogEntry = {
	Text: string,
	Category: string,
	Time: number,
}

export type EfficiencyModifiers = {
	Cultivation: number,
	Resources: number,
	Fatigue: number,
}

export type ItemDefinition = {
	DisplayName: string,
	Rarity: string,
	Category: string,
	Tooltip: string,
	Icon: string?,
	GuId: string?,
}

export type GuDefinition = {
	Id: string,
	DisplayName: string,
	InventoryItem: string,
	GuType: string,
	IsConsumable: boolean,
	Rank: number?,
	Tags: { string }?,
	PrimevalEssenceCost: number,
	Cooldown: number,
	Duration: number?,
	OutdoorRestBonus: number?,
	CarryBonus: number?,
	TravelFatigueReduction: number?,
	Description: string,
}

export type PendingEventChoice = {
	Id: string,
	Label: string,
	Text: string,
}

export type PendingEvent = {
	Key: string,
	Name: string,
	Text: string,
	Choices: { PendingEventChoice },
}

export type PendingCombat = {
	EnemyName: string,
	EnemyHealth: number,
	MaxEnemyHealth: number,
	Attack: number,
	Round: number,
	Reward: Inventory,
}

export type CultivationClientState = {
	Current: { [string]: any },
	Next: { [string]: any }?,
	Threshold: number,
	CanBreakthrough: boolean,
	BreakthroughReason: string?,
	BreakthroughCosts: { [string]: number },
	Preparation: number,
}

export type CombinationClientState = {
	Definitions: { [string]: { [string]: any } },
	Discovered: { [string]: { [string]: any } },
}

export type PlayerProfile = {
	Realm: string,
	Aperture: string,
	CultivationPathIndex: number,
	CultivationStageName: string,
	CultivationStage: string,
	CultivationName: string,
	Race: string,
	Region: string,
	Background: string,
	Stats: Stats,
	MaxHealth: number,
	Health: number,
	MaxEnergy: number,
	Energy: number,
	MaxPrimevalEssence: number,
	PrimevalEssence: number,
	Fatigue: number,
	MaxFatigue: number,
	Morale: number,
	CultivationProgress: number,
	Inventory: Inventory,
	GuCooldowns: GuCooldowns,
	ActiveEffects: ActiveEffects,
	InheritanceClues: { string },
	DiscoveredCombinations: { [string]: { [string]: any } },
	PendingEvent: PendingEvent?,
	PendingCombat: PendingCombat?,
	SelectedEnhancement: { [string]: any }?,
	ApertureGrade: string,
	ApertureWall: string,
	ApertureStability: number,
	ApertureInstability: number,
	EssenceRecovery: number,
	Physique: string,
	PhysiqueDescription: string,
	PhysiqueDanger: string,
	PhysiqueRolled: boolean,
	WellRestedUntil: number,
	LastNarrativeKeys: { [string]: string },
	MaxCarryWeight: number,
	Log: { LogEntry },
}

export type ActionLocks = {
	[string]: string,
}

export type ClientState = PlayerProfile & {
	AvailableActions: { string },
	ActionLocks: ActionLocks,
	Efficiency: EfficiencyModifiers,
	RegionFlavor: string,
	RegionalPower: { [string]: any }?,
	CultivationFlavor: string,
	ItemDefinitions: { [string]: ItemDefinition },
	GuDefinitions: { [string]: GuDefinition },
	GuCooldowns: GuCooldowns,
	GuEssenceCosts: { [string]: number },
	ActiveEffects: ActiveEffects,
	EffectiveStats: Stats,
	CultivationState: CultivationClientState,
	ApertureState: { [string]: any },
	PhysiqueState: { [string]: any },
	InventoryState: { [string]: any },
	ShopState: { [string]: any },
	InnState: { [string]: any },
	EnhancementState: { [string]: any },
	CarryWeight: number,
	MaxCarryWeight: number,
	CombinationState: CombinationClientState,
	PendingRefinement: {
		Active: boolean,
		Duration: number,
		TargetAlpha: number,
	}?,
}

return {}
