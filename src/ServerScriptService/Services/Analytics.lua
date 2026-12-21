-- Analytics: thin wrapper over AnalyticsService for economy and funnel events.
-- This genre is tuned entirely by retention/conversion data — log the funnel
-- steps (tutorial, first hatch, first purchase, first rebirth) from day one.

local AnalyticsService = game:GetService("AnalyticsService")

local Analytics = {}

local function safe(fn)
	pcall(fn)
end

function Analytics.LogEconomy(player, resourceName, amount)
	safe(function()
		AnalyticsService:LogEconomyEvent(player, Enum.AnalyticsEconomyAction.Default, resourceName, amount, "Dough", os.clock())
	end)
end

-- Funnel events: pass a short step slug, e.g. "First_Hatch".
function Analytics.LogFunnel(player, step)
	safe(function()
		AnalyticsService:LogCustomEvent(player, "Funnel_" .. step, 1, 1)
	end)
end

function Analytics.LogCustom(player, name, value)
	safe(function()
		AnalyticsService:LogCustomEvent(player, name, value, 1)
	end)
end

return Analytics
