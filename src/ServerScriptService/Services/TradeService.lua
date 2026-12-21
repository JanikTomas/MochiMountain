-- TradeService: session-based, two-sided confirmed trading.
-- Both players must offer a Mochi, then both must confirm. Only then is the swap
-- executed atomically. Locked Mochis (e.g. currently equipped elsewhere) are refused.

local DataService = require(script.Parent.DataService)

local TradeService = {}

local sessions = {} -- [sessionId] -> session

function TradeService:Create(player1, player2)
	local sessionId = tostring(game.JobId) .. "_" .. tostring(os.clock())
	local session = {
		Id = sessionId,
		Players = { player1, player2 },
		Offers = { [player1.UserId] = nil, [player2.UserId] = nil },
		Confirmed = { [player1.UserId] = false, [player2.UserId] = false },
	}
	sessions[sessionId] = session
	return session
end

function TradeService:FindSession(player)
	for _, session in pairs(sessions) do
		if session.Players[1] == player or session.Players[2] == player then
			return session
		end
	end
	return nil
end

function TradeService:Offer(player, mochiUuid)
	local session = TradeService:FindSession(player)
	if not session then
		return false
	end
	local profile = DataService.GetProfile(player)
	if not profile then
		return false
	end
	local mochi = profile.Data.Mochis[mochiUuid]
	if not mochi or mochi.Locked then
		return false
	end
	session.Offers[player.UserId] = mochiUuid
	session.Confirmed[player.UserId] = false
	return true
end

function TradeService:Confirm(player)
	local session = TradeService:FindSession(player)
	if not session then
		return
	end
	session.Confirmed[player.UserId] = true

	local p1, p2 = session.Players[1], session.Players[2]
	if session.Confirmed[p1.UserId] and session.Confirmed[p2.UserId] then
		TradeService:Execute(session)
	end
end

function TradeService:Decline(player)
	local session = TradeService:FindSession(player)
	if session then
		sessions[session.Id] = nil
	end
end

function TradeService:Execute(session)
	local p1, p2 = session.Players[1], session.Players[2]
	local prof1 = DataService.GetProfile(p1)
	local prof2 = DataService.GetProfile(p2)
	if not prof1 or not prof2 then
		return
	end

	local offer1 = session.Offers[p1.UserId]
	local offer2 = session.Offers[p2.UserId]
	if not offer1 or not offer2 then
		return
	end

	local mochi1 = prof1.Data.Mochis[offer1]
	local mochi2 = prof2.Data.Mochis[offer2]
	if not mochi1 or not mochi2 or mochi1.Locked or mochi2.Locked then
		return
	end

	-- Atomic swap. Each uuid is globally unique, so there is no collision.
	prof1.Data.Mochis[offer1] = mochi2
	prof2.Data.Mochis[offer2] = mochi1

	sessions[session.Id] = nil
end

return TradeService
