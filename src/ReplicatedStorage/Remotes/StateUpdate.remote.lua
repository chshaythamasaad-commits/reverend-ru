-- Source marker for the StateUpdate RemoteEvent.
-- The actual RemoteEvent is created by default.project.json so Studio receives
-- a real RemoteEvent instance instead of a ModuleScript.
return {
	Name = "StateUpdate",
	ClassName = "RemoteEvent",
	Direction = "ServerToClient",
}
