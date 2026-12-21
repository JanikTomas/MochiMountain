-- EventService: reads event flags from a config module so live ops can toggle
-- events (seasonal, weekly limited) without republishing. The static config in
-- Shared/Config/Events.lua is the fallback; swap it for a remote config or a
-- DataStore flag in production.

local EventConfig = require(game.ReplicatedStorage.Shared.Config.Events)

local EventService = {}

function EventService:IsActive(eventId)
	return EventConfig.Active[eventId] == true
end

function EventService:GetActiveEvents()
	local active = {}
	for eventId, isOn in pairs(EventConfig.Active) do
		if isOn then
			table.insert(active, eventId)
		end
	end
	return active
end

function EventService:GetLimitedMochiId()
	if EventConfig.Active.WeeklyLimited then
		return EventConfig.LimitedMochiId
	end
	return nil
end

return EventService
