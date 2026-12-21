# Mochi Mountain — Architecture

## Principle

**The server is authoritative for every currency and RNG decision.** Clients send intents only.
This is the single most important rule; every service is built around it.

## Services

All in `src/ServerScriptService/Services/`, wired in `Main.server.lua`.

| Service | Role |
|---|---|
| `DataService` | Session-locked profiles. Lock store + profile store; autosave; release on leave. No other module touches DataStores. |
| `EconomyService` | The only path for adding/removing dough & gems. Owns all multiplier math (equipped power, rebirth, passes, passive, offline). |
| `HatchService` | Weighted RNG, variants, pity, guaranteed floors, mochi granting. Rolls on server, result sent to client for theater. |
| `BoostService` | Timed boosts keyed by type; stack duration, keep max multiplier. |
| `PurchaseService` | `MarketplaceService.ProcessReceipt` with idempotency; game-pass verification; product handlers built from shared config. |
| `TradeService` | Two-sided confirmed atomic swaps. |
| `BattlePassService` | Season XP, tier math, validated reward claims. |
| `EventService` | Event flags from config (no republish to toggle). |
| `Analytics` | Economy + funnel events via `AnalyticsService`. |

## Player data schema

Stored per-user in a DataStore; the canonical shape lives in `DataService.defaultData()`:

```lua
{
	Dough = 0,
	Gems = 0,
	Rebirths = 0,
	Mochis = {},      -- [uuid] = { Id, Variant, Level, Locked }
	Equipped = {},    -- array of uuids
	Boosts = {},      -- [type] = { Multiplier, ExpiresAt }
	Index = {},       -- [mochiId] = true (collection book)
	Passes = {},      -- [passKey] = true (cache; re-verified via UserOwnsGamePassAsync)
	Receipts = {},    -- [purchaseId] = true (idempotency)
	LoginStreak = { Day = 0, LastClaim = 0 },
	Stats = { TotalHatched = 0, PlaytimeSeconds = 0, LastSeen = os.time() },
	PityCounters = { Legendary = 0 },
}
```

## Weighted hatch roll

Luck scales only the non-Common weights (Common shrinks; rarer tiers keep relative order), and the
total luck multiplier is capped:

```lua
local function rollRarity(weights, luckMultiplier)
	local adjusted, total = {}, 0
	for rarity, w in weights do
		local mult = (rarity ~= "Common") and luckMultiplier or 1
		adjusted[rarity] = w * mult
		total += adjusted[rarity]
	end
	local r = math.random() * total
	for rarity, w in adjusted do
		r -= w
		if r <= 0 then return rarity end
	end
end
```

Variant roll: Golden (1/1000) checked before Shiny (1/100). Pity forces Legendary after
`LEGENDARY_PITY_THRESHOLD` non-Legendary hatches. Premium eggs clamp to a `GuaranteedFloor`.

## Purchase handling (critical)

`ProcessReceipt` returns `PurchaseGranted` only after the data is safely written, and is idempotent:

```lua
if profile.Data.Receipts[info.PurchaseId] then
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
-- ...run handler, mark receipt, save...
return Enum.ProductPurchaseDecision.PurchaseGranted
```

## Remote events

Defined in `Remotes.lua` (created lazily in a `Remotes` folder). Client→server intents: `Harvest`,
`Hatch`, `Equip`, `Unequip`, `Rebirth`, `TradeOffer`, `TradeAccept`, `TradeDecline`, `BuyBoost`,
`ClaimLoginReward`, `ClaimOfflineEarnings`, `BattlePassClaim`. Server→client: `CurrencyUpdate`,
`HatchResult`, `Announcement`, `InventoryUpdate`, `TradeUpdate`. RemoteFunction: `GetProfileSnapshot`.

## Anti-exploit measures

- Rate limiting on harvest (20/s max).
- Harvest node validation: must be a real tagged `BasePart` and within `HARVEST_MAX_DISTANCE`.
- All currency changes go through `EconomyService` (no negative balances, floor to int).
- Hatch amount clamped (1–50); egg existence and affordability checked server-side.
- Pass ownership re-verified with `UserOwnsGamePassAsync`; receipts never double-grant.

## Performance notes

- Pets following players are the classic lag source: render other players' pets client-side from a
  replicated id list; use CFrame lerps, not physics/constraints.
- The procedural map builds once at server start; harvest nodes are plain anchored parts.

## Live ops & analytics

- Egg/bundle/battle-pass/zone tables are data modules — tune without redeploying.
- Event flags in `Events.lua` (swap for a remote config or DataStore flag to toggle without publish).
- Funnel events: `Funnel_Tutorial_Complete`, `Funnel_First_Hatch`, `Funnel_First_Purchase`,
  `Funnel_First_Rebirth` — this genre is tuned entirely on retention/conversion data.
