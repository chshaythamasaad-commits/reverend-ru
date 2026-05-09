local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local GuService = require(script.Parent.GuService)

local CombinationService = {}

local function addTags(tagSet, tags)
	for _, tag in ipairs(tags or {}) do
		tagSet[tag] = true
	end
end

local function hasAllTags(tagSet, tags)
	for _, tag in ipairs(tags or {}) do
		if not tagSet[tag] then
			return false
		end
	end

	return true
end

function CombinationService.TryDiscover(profile, guIds, appendLog)
	if type(guIds) ~= "table" or #guIds < 2 or #guIds > 3 then
		appendLog(profile, "A crude killer move needs two or three Gu at most.", Constants.MessageCategories.System)
		return false
	end

	local tagSet = {}
	local names = {}

	for _, guId in ipairs(guIds) do
		local definition = GuService.GetDefinition(guId)
		if not definition or not GuService.OwnsGu(profile, guId) then
			appendLog(profile, "The attempted Gu combination collapses before it begins.", Constants.MessageCategories.Cultivation)
			return false
		end

		addTags(tagSet, definition.Tags)
		table.insert(names, definition.DisplayName)
	end

	profile.DiscoveredCombinations = type(profile.DiscoveredCombinations) == "table" and profile.DiscoveredCombinations or {}

	for moveName, move in pairs(Constants.KillerMoveDefinitions) do
		if hasAllTags(tagSet, move.Tags) then
			if profile.DiscoveredCombinations[moveName] then
				appendLog(profile, `{moveName} stirs again, but reveals nothing new.`, Constants.MessageCategories.Cultivation)
				return false
			end

			profile.DiscoveredCombinations[moveName] = {
				Name = moveName,
				Text = move.Text,
				Gu = names,
				Time = os.time(),
			}
			appendLog(profile, `Primitive killer move discovered: {moveName}. {move.Text}`, Constants.MessageCategories.Reward)
			return true
		end
	end

	appendLog(profile, "The Gu resonate for a breath, then fall out of rhythm.", Constants.MessageCategories.Cultivation)
	return false
end

function CombinationService.CreateClientState(profile)
	return {
		Definitions = Constants.KillerMoveDefinitions,
		Discovered = profile.DiscoveredCombinations or {},
	}
end

return CombinationService
