# Mochi Mountain

An idle collector / hatcher for Roblox. Harvest mochi dough, spend it on eggs, hatch
Mochis of random rarity, and equip them to multiply your income. Rebirth for a permanent
multiplier and repeat. Built with a **server-authoritative** architecture — the server owns
every currency and RNG decision; clients only send intents.

## Features

- **Core loop** — click/hold to harvest, hatch eggs, equip Mochis (3+ slots), rebirth.
- **Rarities & variants** — Common → Secret, plus Shiny (1/100) and Golden (1/1000) rolls.
- **Monetization** — 9 game passes, gem bundles (anchored "best value" tiering), luck potions,
  one-time Starter Pack, offline-earnings 2x boost, 50-tier battle pass.
- **Retention** — hatch reveal theater, server-wide Mythic/Secret announcements, login streak,
  offline earnings, tutorial guaranteed-Rare hatch, battle-pass XP from play.
- **Social** — two-sided confirmed trading, server-wide announcements, friend boosts (hook).
- **Live ops** — egg/zone/bundle config in plain Luau modules; event flags toggleable without republishing.
- **Analytics** — funnel events (tutorial, first hatch, first purchase, first rebirth).

## Architecture

The server is authoritative for currency and RNG. All services live in
`src/ServerScriptService/Services/` and are wired together in `Main.server.lua`.

| Service | Responsibility |
|---|---|
| `DataService` | Session-locked profile store (no raw DataStore calls elsewhere) |
| `EconomyService` | Add/remove dough & gems with validation; all multiplier math |
| `HatchService` | Weighted RNG rolls, variants, pity timer, guaranteed floors |
| `BoostService` | Timed boosts (luck potions, etc.) |
| `PurchaseService` | `ProcessReceipt` (idempotent) + game-pass verification |
| `TradeService` | Two-sided confirmed atomic trades |
| `BattlePassService` | Season XP, tiers, reward claims |
| `EventService` | Toggles events from config without republishing |
| `Analytics` | Economy + funnel events via `AnalyticsService` |

## Project structure

```
src/
  ReplicatedStorage/
    Remotes.lua                  # lazily-created RemoteEvents/Functions
    Shared/
      Constants.lua              # shared tuning numbers
      Config/                    # data tables (eggs, mochis, zones, bundles, battle pass, events, asset ids)
  ServerScriptService/
    Main.server.lua              # entry point, remote handlers
    MapBuilder.server.lua        # procedural 8-island world
    Services/                    # the services above
  StarterPlayer/StarterPlayerScripts/
    main.client.lua              # client controller
    Client/                      # UI modules (HUD, egg shop, inventory, shop, trade, etc.)
```

## Getting started

1. Install [Rojo](https://rojo.space/) and the **Rojo Studio plugin**.
2. Create a Baseplate place in Roblox Studio.
3. `rojo serve` in this directory, then **Rojo > Connect** in Studio.
4. Press **Play** (enable *Studio Access to API Services* so DataStores work in test).

`MapBuilder.server.lua` generates a playable 8-zone world automatically, so you can play
immediately without building anything.

## Configuration

- **`Shared/Config/AssetIds.lua`** — the *only* file you touch to wire monetization. Replace the
  placeholder `0` ids with real asset ids from the Creator Dashboard.
- **`Shared/Config/Eggs.lua` / `Mochis.lua` / `Zones.lua`** — balance the economy (costs, odds,
  multipliers, zone walls) without touching logic.
- **`Shared/Config/Events.lua`** — toggle seasonal events and the weekly limited Mochi.

## Documentation

- [DESIGN.md](docs/DESIGN.md) — full game design document (core loop, currencies, progression, monetization).
- [ARCHITECTURE.md](docs/ARCHITECTURE.md) — services, data schema, remote events, anti-exploit, performance.
- [ECONOMY.md](docs/ECONOMY.md) — balancing numbers (odds, eggs, zones, gem packs, battle pass).
- [RELEASE.md](RELEASE.md) — release runbook and pre-launch checklist.
- [CONTRIBUTING.md](CONTRIBUTING.md) — how to contribute.

## Releasing

See [RELEASE.md](RELEASE.md) for the full step-by-step runbook and pre-launch checklist.

## License

Source-available under a limited license — see [LICENSE](LICENSE). Only the named licensees may
use the code; anyone may contribute, and contributions are governed by the same license.
