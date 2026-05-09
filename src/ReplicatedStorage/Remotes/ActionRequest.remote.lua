-- Source marker for the ActionRequest RemoteEvent.
-- The actual RemoteEvent is created by default.project.json so Studio receives
-- a real RemoteEvent instance instead of a ModuleScript.
return {
	Name = "ActionRequest",
	ClassName = "RemoteEvent",
	Direction = "ClientToServer",
}
