--!strict

local EventManager = {}

-- Stores BindableEvents mapped by event name
local events: { [string]: BindableEvent } = {}

local function getOrCreateEvent(eventName: string): BindableEvent
	assert(type(eventName) == "string" and eventName ~= "", "Event name must be a non-empty string.")

	local bindable = events[eventName]
	if not bindable then
		bindable = Instance.new("BindableEvent")
		bindable.Name = eventName
		events[eventName] = bindable
	end

	return bindable
end

-- Listen to a local event. Returns a connection so you can :Disconnect() it later.
function EventManager.On(eventName: string, callback: (...any) -> ()): RBXScriptConnection
	local bindable = getOrCreateEvent(eventName)
	return bindable.Event:Connect(callback)
end

-- Listen to a local event once; automatically disconnects after firing.
function EventManager.Once(eventName: string, callback: (...any) -> ()): RBXScriptConnection
	local bindable = getOrCreateEvent(eventName)
	return bindable.Event:Once(callback)
end

-- Yield the current thread until the event is fired, returning any passed arguments.
function EventManager.Wait(eventName: string): ...any
	local bindable = getOrCreateEvent(eventName)
	return bindable.Event:Wait()
end

-- Fire a local event with any number of arguments.
function EventManager.Fire(eventName: string, ...: any)
	assert(type(eventName) == "string" and eventName ~= "", "Event name must be a non-empty string.")

	local bindable = events[eventName]
	if bindable then
		bindable:Fire(...)
	end
end

-- Destroy a specific event and disconnect all of its listeners.
function EventManager.Destroy(eventName: string)
	local bindable = events[eventName]
	if bindable then
		bindable:Destroy()
		events[eventName] = nil
	end
end

-- Destroy all events managed by this module.
function EventManager.Clear()
	for eventName, bindable in pairs(events) do
		bindable:Destroy()
		events[eventName] = nil
	end
end

return EventManager
