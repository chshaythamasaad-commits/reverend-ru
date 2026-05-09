local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local UIController = require(script.Parent.UIController)

local remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
assert(remotes, "Rojo Remotes folder was not found in ReplicatedStorage.")
local actionRequest = remotes:WaitForChild(Constants.RemoteNames.ActionRequest, 10)
assert(actionRequest and actionRequest:IsA("RemoteEvent"), "ActionRequest RemoteEvent was not found. Check default.project.json.")
local stateUpdate = remotes:WaitForChild(Constants.RemoteNames.StateUpdate, 10)
assert(stateUpdate and stateUpdate:IsA("RemoteEvent"), "StateUpdate RemoteEvent was not found. Check default.project.json.")

UIController.Init(actionRequest)

stateUpdate.OnClientEvent:Connect(function(state)
	UIController.Render(state)
end)

task.defer(function()
	actionRequest:FireServer(Constants.Actions.CheckStatus)
end)
