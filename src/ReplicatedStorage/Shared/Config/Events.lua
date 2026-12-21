-- Event flags. EventService reads these so you can toggle seasonal events and
-- the weekly limited Mochi without republishing.
--
-- In production, replace this static table with a remote config module or a
-- DataStore flag the live-ops team can flip. This static version is the fallback.

local Events = {
	Active = {
		Halloween2026 = false,
		Christmas2026 = true,
		WeeklyLimited = true,
	},
	-- The limited Mochi available this week (never returns after the week ends).
	LimitedMochiId = "mochi_omni",
}

return Events
