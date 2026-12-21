# Contributing to Mochi Mountain

Thanks for contributing. Pull requests and issues are welcome — code, balance tuning, docs, or
bug reports.

> Note: this is a **source-available** project under a limited license (see [LICENSE](LICENSE)).
> Only the named licensees may *use* the code; anyone may still *contribute*, and contributions
> are governed by the same license.

## Prerequisites

- [Roblox Studio](https://create.roblox.com/) (Windows or macOS)
- [Rojo](https://rojo.space/) CLI + the Rojo Studio plugin
- A GitHub account

## Getting set up

1. Fork and clone the repo:
   ```bash
   git clone https://github.com/<you>/MochiMountain.git
   cd MochiMountain
   ```
2. Create a Baseplate place in Studio.
3. `rojo serve`, then **Rojo > Connect** in Studio.
4. Enable **Studio Access to API Services** (Studio → File → Settings) so DataStores work in test.

## The one rule that matters

**The server is authoritative for all currency and RNG.** Clients only send intents.
Never trust a client-reported number; never roll loot on the client. If a change lets the client
decide dough, gems, or a hatch outcome, it is wrong.

## Where to make changes

| Want to change… | Edit… |
|---|---|
| Egg costs, odds, floors | `src/ReplicatedStorage/Shared/Config/Eggs.lua` |
| Mochis (new pets, rarity, power) | `src/ReplicatedStorage/Shared/Config/Mochis.lua` |
| Zone names, walls | `src/ReplicatedStorage/Shared/Config/Zones.lua` |
| Gem packs, prices, bundles | `src/ReplicatedStorage/Shared/Config/Bundles.lua` |
| Battle pass tiers/rewards | `src/ReplicatedStorage/Shared/Config/BattlePass.lua` |
| Event toggles | `src/ReplicatedStorage/Shared/Config/Events.lua` |
| Shared constants | `src/ReplicatedStorage/Shared/Constants.lua` |
| Server logic | `src/ServerScriptService/` |
| Client UI | `src/StarterPlayer/StarterPlayerScripts/Client/` |

## Conventions

- Plain Luau, no external type tooling. Keep modules `--!strict`-free unless you add full type coverage.
- Comments only where the *why* is non-obvious — never narrate what the code does.
- Keep the server/client split clean: `*.server.lua` = Script, `*.client.lua` = LocalScript,
  `*.lua` = ModuleScript (this is Rojo's mapping — don't fight it).
- Config lives in data tables, not logic. Balance by editing numbers, not code.

## Before you open a PR

1. Test the change in Studio (Play + Team Test).
2. For any monetization or economy change, state the intent in the PR description and verify
   odds disclosure still renders in the egg shop.
3. Don't commit real asset IDs — `AssetIds.lua` must stay on placeholder `0`s so forks don't
   accidentally wire someone else's products.
4. Don't commit `.rbxl`/`.rbxlx` binaries; the source of truth is `src/` via Rojo.

## Code of conduct

See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
