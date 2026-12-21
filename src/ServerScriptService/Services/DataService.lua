-- DataService: session-locked, ProfileService-style profile management.
-- All persistence goes through this module. No other module touches DataStores
-- directly, which keeps locking and autosave behavior in exactly one place.
--
-- Locking model: a separate lock store holds { Owner = JobId, Expiry }. A new
-- server refuses to load while another server's unexpired lock is held, then
-- retries with backoff. This prevents two servers from writing the same profile.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local DataService = {}

local PROFILE_STORE_NAME = "MochiMountain_Profiles_v1"
local LOCK_STORE_NAME = "MochiMountain_Locks_v1"
local LOCK_TIMEOUT = 30
local AUTOSAVE_INTERVAL = 60
local LOAD_RETRIES = 10
local LOAD_RETRY_DELAY = 3

local profileStore = DataStoreService:GetDataStore(PROFILE_STORE_NAME)
local lockStore = DataStoreService:GetDataStore(LOCK_STORE_NAME)

local profiles = {} -- [userId] -> Profile

local function defaultData()
	return {
		Dough = 0,
		Gems = 0,
		Rebirths = 0,
		Mochis = {},      -- [uuid] = { Id, Variant, Level, Locked }
		Equipped = {},    -- array of uuids
		Boosts = {},      -- [type] = { Multiplier, ExpiresAt }
		Index = {},       -- [mochiId] = true
		Passes = {},      -- [passKey] = true (cache; always re-verified with UserOwnsGamePassAsync)
		Receipts = {},    -- [purchaseId] = true (idempotency)
		LoginStreak = { Day = 0, LastClaim = 0 },
		Stats = { TotalHatched = 0, PlaytimeSeconds = 0, LastSeen = os.time() },
		PityCounters = { Legendary = 0 },
	}
end

local function acquireLock(userId)
	local key = "lock_" .. tostring(userId)
	for _ = 1, LOAD_RETRIES do
		local ok, current = pcall(function()
			return lockStore:GetAsync(key)
		end)

		-- Another live server owns the lock.
		if ok and current and current.Owner ~= game.JobId and current.Expiry > os.time() then
			task.wait(LOAD_RETRY_DELAY)
			continue
		end

		local lock = { Owner = game.JobId, Expiry = os.time() + LOCK_TIMEOUT }
		local setOk = pcall(function()
			lockStore:SetAsync(key, lock)
		end)
		if not setOk then
			task.wait(LOAD_RETRY_DELAY)
			continue
		end

		-- Verify ownership (SetAsync succeeded but another server could have won the race).
		local verifyOk, verify = pcall(function()
			return lockStore:GetAsync(key)
		end)
		if verifyOk and verify and verify.Owner == game.JobId then
			return key
		end
		task.wait(LOAD_RETRY_DELAY)
	end
	return nil
end

local function releaseLock(key)
	if not key then
		return
	end
	pcall(function()
		local current = lockStore:GetAsync(key)
		if current and current.Owner == game.JobId then
			lockStore:SetAsync(key, { Owner = "", Expiry = 0 })
		end
	end)
end

local Profile = {}
Profile.__index = Profile

function Profile.new(userId, data, lockKey)
	return setmetatable({
		UserId = userId,
		Data = data,
		LockKey = lockKey,
		Releasing = false,
	}, Profile)
end

function Profile:Save()
	if self.Releasing then
		return
	end
	self.Data.Stats.LastSeen = os.time()
	local ok, err = pcall(function()
		profileStore:SetAsync("profile_" .. tostring(self.UserId), self.Data)
	end)
	if not ok then
		warn("[DataService] Save failed for", self.UserId, err)
	end
end

function Profile:Release()
	if self.Releasing then
		return
	end
	self.Releasing = true
	self:Save()
	releaseLock(self.LockKey)
	profiles[self.UserId] = nil
end

function DataService.LoadProfile(player)
	local userId = player.UserId
	if profiles[userId] then
		return profiles[userId]
	end

	local lockKey = acquireLock(userId)
	if not lockKey then
		player:Kick("Your data is being saved on another server. Please rejoin.")
		return nil
	end

	local ok, loaded = pcall(function()
		return profileStore:GetAsync("profile_" .. tostring(userId))
	end)
	if not ok then
		releaseLock(lockKey)
		warn("[DataService] Load failed for", userId, loaded)
		return nil
	end

	local data = loaded or defaultData()
	-- Merge any fields added in later versions onto older saves.
	for key, value in defaultData() do
		if data[key] == nil then
			data[key] = value
		end
	end

	local profile = Profile.new(userId, data, lockKey)
	profiles[userId] = profile

	-- Autosave loop; also refreshes the session lock so it never expires mid-play.
	task.spawn(function()
		while profiles[userId] == profile do
			task.wait(AUTOSAVE_INTERVAL)
			profile:Save()
			pcall(function()
				lockStore:SetAsync(profile.LockKey, { Owner = game.JobId, Expiry = os.time() + LOCK_TIMEOUT })
			end)
		end
	end)

	return profile
end

function DataService.GetProfile(player)
	return profiles[player.UserId]
end

function DataService.ReleaseProfile(player)
	local profile = profiles[player.UserId]
	if profile then
		profile:Release()
	end
end

Players.PlayerRemoving:Connect(function(player)
	DataService.ReleaseProfile(player)
end)

game:BindToClose(function()
	for _, profile in pairs(profiles) do
		profile:Release()
	end
end)

return DataService
