local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)

local PhysiqueService = {}

local function cloneModifiers()
	return {
		Capacity = 1,
		Recovery = 1,
		Cultivation = 1,
		Breakthrough = 0,
		Instability = 0,
		Fatigue = 1,
		HealthRecovery = 1,
		MoraleRecovery = 1,
		Strength = 0,
		Agility = 0,
		Vitality = 0,
		Spirit = 0,
		Perception = 0,
		Luck = 0,
	}
end

local function chooseWeightedGrade()
	local total = 0
	for _, entry in ipairs(Constants.ApertureGradeOrder) do
		total += entry.Weight
	end

	local roll = math.random() * total
	local cursor = 0
	for _, entry in ipairs(Constants.ApertureGradeOrder) do
		cursor += entry.Weight
		if roll <= cursor then
			return entry.Grade
		end
	end

	return "C Grade"
end

local function getExtreme(name)
	for _, physique in ipairs(Constants.ExtremePhysiques) do
		if physique.Name == name then
			return physique
		end
	end

	return nil
end

function PhysiqueService.AssignStarting(profile)
	profile.ApertureGrade = chooseWeightedGrade()
	profile.PhysiqueRolled = true

	if math.random(1, 1000) <= 24 then
		local physique = Constants.ExtremePhysiques[math.random(1, #Constants.ExtremePhysiques)]
		profile.Physique = physique.Name
		profile.PhysiqueDescription = physique.Description
		profile.PhysiqueDanger = physique.Danger
		profile.ApertureGrade = "Extreme Physique"
	else
		profile.Physique = "Normal Physique"
		profile.PhysiqueDescription = "No extreme physique has revealed itself."
		profile.PhysiqueDanger = ""
	end
end

function PhysiqueService.Ensure(profile)
	if not profile.PhysiqueRolled then
		PhysiqueService.AssignStarting(profile)
	end

	if profile.Physique ~= "Normal Physique" and getExtreme(profile.Physique) then
		profile.ApertureGrade = "Extreme Physique"
		return
	end

	if not Constants.ApertureGrades[profile.ApertureGrade] then
		profile.ApertureGrade = "C Grade"
	end

	profile.Physique = profile.Physique or "Normal Physique"
	profile.PhysiqueDescription = profile.PhysiqueDescription or "No extreme physique has revealed itself."
	profile.PhysiqueDanger = profile.PhysiqueDanger or ""
end

function PhysiqueService.GetModifiers(profile)
	PhysiqueService.Ensure(profile)

	local modifiers = cloneModifiers()
	local grade = Constants.ApertureGrades[profile.ApertureGrade]

	if grade then
		modifiers.Capacity *= grade.Capacity or 1
		modifiers.Recovery *= grade.Recovery or 1
		modifiers.Cultivation *= grade.Cultivation or 1
		modifiers.Breakthrough += grade.Breakthrough or 0
		modifiers.Instability += grade.Instability or 0
	end

	local physique = getExtreme(profile.Physique)
	if physique then
		modifiers.Capacity *= physique.Capacity or 1
		modifiers.Recovery *= physique.EssenceRecovery or 1
		modifiers.Cultivation *= physique.Cultivation or 1
		modifiers.Breakthrough += physique.Breakthrough or 0
		modifiers.Instability += physique.Instability or 0
		modifiers.Fatigue *= physique.Fatigue or 1
		modifiers.HealthRecovery *= physique.HealthRecovery or 1
		modifiers.MoraleRecovery *= physique.MoraleRecovery or 1
		modifiers.Strength += physique.Strength or 0
		modifiers.Agility += physique.Agility or 0
		modifiers.Vitality += physique.Vitality or 0
		modifiers.Spirit += physique.Spirit or 0
		modifiers.Perception += physique.Perception or 0
		modifiers.Luck += physique.Luck or 0
	end

	return modifiers
end

function PhysiqueService.CreateClientState(profile)
	PhysiqueService.Ensure(profile)

	return {
		Name = profile.Physique,
		Description = profile.PhysiqueDescription,
		Danger = profile.PhysiqueDanger,
		Grade = profile.ApertureGrade,
		GradeDescription = Constants.ApertureGrades[profile.ApertureGrade] and Constants.ApertureGrades[profile.ApertureGrade].Description or "An extreme physique exceeds ordinary aperture grades.",
		Modifiers = PhysiqueService.GetModifiers(profile),
	}
end

return PhysiqueService
