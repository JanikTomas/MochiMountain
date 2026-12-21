-- Remotes.lua creates and caches all RemoteEvents/RemoteFunctions in a single
-- "Remotes" folder under ReplicatedStorage. Requiring this module on either the
-- client or the server yields the same instances.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = {}

local folder = ReplicatedStorage:FindFirstChild("Remotes")
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "Remotes"
	folder.Parent = ReplicatedStorage
end

-- RemoteEvents (client <-> server intents and server -> client broadcasts).
local EVENT_NAMES = {
	-- client -> server
	"Harvest",
	"Hatch",
	"Equip",
	"Unequip",
	"Rebirth",
	"TradeOffer",
	"TradeAccept",
	"TradeDecline",
	"BuyBoost",
	"ClaimLoginReward",
	"ClaimOfflineEarnings",
	"BattlePassClaim",
	-- server -> client
	"CurrencyUpdate",
	"HatchResult",
	"Announcement",
	"InventoryUpdate",
	"TradeUpdate",
}

-- RemoteFunctions (server queried by client; keep minimal — server is authority).
local FUNCTION_NAMES = {
	"GetProfileSnapshot",
}

local function getRemote(name, isFunction)
	local existing = folder:FindFirstChild(name)
	if existing then
		return existing
	end
	local remote = Instance.new(isFunction and "RemoteFunction" or "RemoteEvent")
	remote.Name = name
	remote.Parent = folder
	return remote
end

setmetatable(Remotes, {
	__index = function(_, key)
		local isFunction = table.find(FUNCTION_NAMES, key) ~= nil
		return getRemote(key, isFunction)
	end,
})

return Remotes
