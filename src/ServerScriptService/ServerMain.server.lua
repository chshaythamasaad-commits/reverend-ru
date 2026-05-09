local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local ActionService = require(script.Parent.Services.ActionService)
local ProfileManager = require(script.Parent.Services.ProfileManager)

local remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
assert(remotes, "Rojo Remotes folder was not found in ReplicatedStorage.")
local actionRequest = remotes:WaitForChild(Constants.RemoteNames.ActionRequest, 10)
assert(actionRequest and actionRequest:IsA("RemoteEvent"), "ActionRequest RemoteEvent was not found. Check default.project.json.")
local stateUpdate = remotes:WaitForChild(Constants.RemoteNames.StateUpdate, 10)
assert(stateUpdate and stateUpdate:IsA("RemoteEvent"), "StateUpdate RemoteEvent was not found. Check default.project.json.")

local FREEZE_HEIGHT = 18
local FREEZE_SPACING = 8
local nextFreezeSlot = 0
local freezeSlots = {}

local function getFrozenPosition(player)
	if not freezeSlots[player] then
		freezeSlots[player] = nextFreezeSlot
		nextFreezeSlot += 1
	end

	return Vector3.new(freezeSlots[player] * FREEZE_SPACING, FREEZE_HEIGHT, 0)
end

local function freezeCharacter(player, character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	local rootPart = character:WaitForChild("HumanoidRootPart", 10)

	if not humanoid or not rootPart then
		return
	end

	character:PivotTo(CFrame.new(getFrozenPosition(player)))

	local forceField = character:FindFirstChildOfClass("ForceField") or Instance.new("ForceField")
	forceField.Visible = false
	forceField.Parent = character

	rootPart.AssemblyLinearVelocity = Vector3.zero
	rootPart.AssemblyAngularVelocity = Vector3.zero
	rootPart.Anchored = true

	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0
	humanoid.AutoRotate = false
	humanoid.Health = humanoid.MaxHealth

	humanoid.HealthChanged:Connect(function()
		if humanoid.Health < humanoid.MaxHealth then
			humanoid.Health = humanoid.MaxHealth
		end
	end)
end

local function sendState(player)
	local profile = ProfileManager.Get(player)
	if not profile then
		return
	end

	stateUpdate:FireClient(player, ActionService.CreateState(profile, player))
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		freezeCharacter(player, character)
	end)

	if player.Character then
		task.defer(freezeCharacter, player, player.Character)
	end

	ProfileManager.Load(player)
	sendState(player)
end)

Players.PlayerRemoving:Connect(function(player)
	ActionService.Release(player)
	ProfileManager.Release(player)
	freezeSlots[player] = nil
end)

actionRequest.OnServerEvent:Connect(function(player, actionName)
	local profile = ProfileManager.GetOrLoad(player)
	if not profile then
		return
	end

	local state = ActionService.HandleAction(player, profile, actionName)
	stateUpdate:FireClient(player, state)
end)

game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		ProfileManager.Save(player)
	end
end)
