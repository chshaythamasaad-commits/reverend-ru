local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Constants = require(ReplicatedStorage.Shared.Constants)
local PhysiqueService = require(script.Parent.PhysiqueService)

local ProfileManager = {}

local activeProfiles = {}
local fallbackProfiles = {}
local loadingProfiles = {}
local profileStore = nil

local storeOk, storeOrError = pcall(function()
	return DataStoreService:GetDataStore(Constants.DataStoreName)
end)

if storeOk then
	profileStore = storeOrError
else
	warn(`[ProfileManager] DataStore unavailable, using memory fallback: {storeOrError}`)
end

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

local function reconcile(defaultValue, savedValue)
	local result = deepCopy(defaultValue)

	if type(savedValue) ~= "table" then
		return result
	end

	for key, value in pairs(savedValue) do
		if type(value) == "table" and type(result[key]) == "table" then
			result[key] = reconcile(result[key], value)
		else
			result[key] = value
		end
	end

	return result
end

local function clamp(value, minimum, maximum)
	return math.max(minimum, math.min(maximum, value))
end

local function numberOr(value, fallback)
	return tonumber(value) or fallback
end

local function normalizeLog(profile)
	if type(profile.Log) ~= "table" then
		profile.Log = deepCopy(Constants.StartingProfile.Log)
		return
	end

	for index, entry in ipairs(profile.Log) do
		if type(entry) == "table" then
			profile.Log[index] = {
				Text = tostring(entry.Text or entry.text or entry.message or entry.Message or "Recorded event."),
				Category = tostring(entry.Category or entry.category or Constants.MessageCategories.System),
				Time = tonumber(entry.Time or entry.time) or os.time(),
			}
		else
			profile.Log[index] = {
				Text = tostring(entry),
				Category = Constants.MessageCategories.System,
				Time = os.time(),
			}
		end
	end
end

local function regionExists(region)
	for _, knownRegion in ipairs(Constants.RegionOrder) do
		if knownRegion == region then
			return true
		end
	end

	return false
end

local function chooseStartingRegion()
	return Constants.RegionOrder[math.random(1, #Constants.RegionOrder)]
end

local function chooseCultivationName(region)
	local surnames = Constants.NamePools.Surnames[region] or Constants.NamePools.Surnames[Constants.Regions.Central]
	local surname = surnames[math.random(1, #surnames)]
	local given = Constants.NamePools.Given[math.random(1, #Constants.NamePools.Given)]

	return `{surname} {given}`
end

local function normalizeProfile(profile)
	local normalized = reconcile(Constants.StartingProfile, profile)

	normalized.Stats = type(normalized.Stats) == "table" and normalized.Stats or deepCopy(Constants.StartingProfile.Stats)
	for statName, defaultValue in pairs(Constants.StartingProfile.Stats) do
		normalized.Stats[statName] = math.max(0, math.floor(numberOr(normalized.Stats[statName], defaultValue)))
	end

	normalized.Inventory = type(normalized.Inventory) == "table" and normalized.Inventory or deepCopy(Constants.StartingProfile.Inventory)
	normalized.MaxHealth = math.max(1, math.floor(numberOr(normalized.MaxHealth, Constants.StartingProfile.MaxHealth)))
	normalized.Health = math.floor(numberOr(normalized.Health, Constants.StartingProfile.Health))
	normalized.MaxEnergy = math.max(1, math.floor(numberOr(normalized.MaxEnergy, Constants.StartingProfile.MaxEnergy)))
	normalized.Energy = math.floor(numberOr(normalized.Energy, Constants.StartingProfile.Energy))
	normalized.MaxPrimevalEssence = math.max(0, math.floor(numberOr(normalized.MaxPrimevalEssence, Constants.StartingProfile.MaxPrimevalEssence)))
	normalized.PrimevalEssence = math.floor(numberOr(normalized.PrimevalEssence, Constants.StartingProfile.PrimevalEssence))
	normalized.MaxFatigue = math.max(1, math.floor(numberOr(normalized.MaxFatigue, Constants.StartingProfile.MaxFatigue)))
	normalized.Fatigue = math.floor(numberOr(normalized.Fatigue, Constants.StartingProfile.Fatigue))
	normalized.Morale = math.floor(numberOr(normalized.Morale, Constants.StartingProfile.Morale))
	normalized.CultivationProgress = math.floor(numberOr(normalized.CultivationProgress, Constants.StartingProfile.CultivationProgress))

	normalized.Health = clamp(normalized.Health, 0, normalized.MaxHealth)
	normalized.Energy = clamp(normalized.Energy, 0, normalized.MaxEnergy)
	normalized.PrimevalEssence = clamp(normalized.PrimevalEssence or 0, 0, normalized.MaxPrimevalEssence or 0)
	normalized.Fatigue = clamp(normalized.Fatigue, 0, normalized.MaxFatigue)
	normalized.Morale = clamp(normalized.Morale, 0, 100)
	normalized.CultivationProgress = math.max(0, normalized.CultivationProgress)
	normalized.GuCooldowns = type(normalized.GuCooldowns) == "table" and normalized.GuCooldowns or {}
	normalized.ActiveEffects = type(normalized.ActiveEffects) == "table" and normalized.ActiveEffects or {}
	normalized.InheritanceClues = type(normalized.InheritanceClues) == "table" and normalized.InheritanceClues or {}
	normalized.DiscoveredCombinations = type(normalized.DiscoveredCombinations) == "table" and normalized.DiscoveredCombinations or {}
	normalized.PendingEvent = type(normalized.PendingEvent) == "table" and normalized.PendingEvent or nil
	normalized.PendingCombat = type(normalized.PendingCombat) == "table" and normalized.PendingCombat or nil
	normalized.SelectedEnhancement = type(normalized.SelectedEnhancement) == "table" and normalized.SelectedEnhancement or nil
	normalized.UiState = Constants.UiStates[normalized.UiState] and normalized.UiState or Constants.UiStates.Main
	normalized.ApertureStability = tonumber(normalized.ApertureStability) or 0.42
	normalized.ApertureInstability = tonumber(normalized.ApertureInstability) or 0.08
	normalized.EssenceRecovery = tonumber(normalized.EssenceRecovery) or 0
	normalized.WellRestedUntil = tonumber(normalized.WellRestedUntil) or 0
	normalized.LastNarrativeKeys = type(normalized.LastNarrativeKeys) == "table" and normalized.LastNarrativeKeys or {}
	normalized.MaxCarryWeight = math.max(1, math.floor(numberOr(normalized.MaxCarryWeight, Constants.MaxCarryWeight)))
	normalized.CultivationPathIndex = math.max(1, math.floor(numberOr(normalized.CultivationPathIndex, 1)))
	normalized.CultivationStageName = normalized.CultivationStageName or "Mortal"

	for _, itemName in pairs(Constants.InventoryItems) do
		if normalized.Inventory[itemName] == nil then
			normalized.Inventory[itemName] = 0
		else
			normalized.Inventory[itemName] = math.max(0, math.floor(numberOr(normalized.Inventory[itemName], 0)))
		end
	end

	if not regionExists(normalized.Region) then
		normalized.Region = chooseStartingRegion()
	end

	if normalized.CultivationName == "" or not normalized.CultivationName then
		normalized.CultivationName = chooseCultivationName(normalized.Region)
	end

	normalized.CultivationStage = normalized.CultivationStage or Constants.MortalStages.Early
	PhysiqueService.Ensure(normalized)

	normalizeLog(normalized)

	return normalized
end

local function getKey(player)
	return `{Constants.DataStoreKeyPrefix}{player.UserId}`
end

local function loadFromDataStore(player)
	if not profileStore then
		return nil
	end

	local ok, result = pcall(function()
		return profileStore:GetAsync(getKey(player))
	end)

	if ok then
		return result
	end

	-- In Studio this commonly fails until API Services are enabled. The
	-- fallback keeps Play Solo testing safe and fast.
	warn(`[ProfileManager] Load failed for {player.Name}; using fallback profile: {result}`)
	return nil
end

function ProfileManager.Load(player)
	if activeProfiles[player] then
		return activeProfiles[player]
	end

	if loadingProfiles[player] then
		while loadingProfiles[player] and player.Parent do
			task.wait()
		end

		return activeProfiles[player]
	end

	loadingProfiles[player] = true
	local savedProfile = loadFromDataStore(player)
	if not player.Parent then
		loadingProfiles[player] = nil
		return nil
	end

	if Constants.DEV_RESET_DATA and RunService:IsStudio() then
		-- Studio-only fresh start for UI/balance playtests. This ignores saved
		-- data without deleting production DataStore records.
		savedProfile = nil
		fallbackProfiles[player.UserId] = nil
	end

	if not savedProfile and fallbackProfiles[player.UserId] then
		savedProfile = fallbackProfiles[player.UserId]
	end

	local profile = normalizeProfile(savedProfile)
	activeProfiles[player] = profile

	if not savedProfile then
		profile.Region = chooseStartingRegion()
		profile.CultivationName = chooseCultivationName(profile.Region)
		table.insert(profile.Log, 1, {
			Text = `{profile.CultivationName}'s first road begins in the {profile.Region}.`,
			Category = Constants.MessageCategories.Exploration,
			Time = os.time(),
		})
	end

	loadingProfiles[player] = nil
	return profile
end

function ProfileManager.Get(player)
	return activeProfiles[player]
end

function ProfileManager.GetOrLoad(player)
	return activeProfiles[player] or ProfileManager.Load(player)
end

function ProfileManager.GetSnapshot(player)
	local profile = activeProfiles[player]
	if not profile then
		return nil
	end

	return deepCopy(profile)
end

function ProfileManager.Save(player)
	local profile = activeProfiles[player]
	if not profile then
		return false
	end

	if Constants.DEV_RESET_DATA and RunService:IsStudio() then
		fallbackProfiles[player.UserId] = nil
		return true
	end

	-- Always retain an in-memory copy. If DataStores fail in Studio, the same
	-- server session can still test load/save flow without losing the profile.
	fallbackProfiles[player.UserId] = deepCopy(profile)

	if not profileStore then
		return RunService:IsStudio()
	end

	local ok, result = pcall(function()
		profileStore:SetAsync(getKey(player), deepCopy(profile))
	end)

	if not ok then
		warn(`[ProfileManager] Save failed for {player.Name}; fallback retained: {result}`)
	end

	return ok
end

function ProfileManager.Release(player)
	ProfileManager.Save(player)
	activeProfiles[player] = nil
	loadingProfiles[player] = nil
end

function ProfileManager.GetActivePlayers()
	local players = {}

	for player in pairs(activeProfiles) do
		table.insert(players, player)
	end

	return players
end

function ProfileManager.DeepCopy(value)
	return deepCopy(value)
end

return ProfileManager
