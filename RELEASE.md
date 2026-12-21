# Mochi Mountain — Release Runbook

The game code is complete and server-authoritative. What remains is work that only a
human can do in Roblox Studio and the Creator Dashboard (I can't publish places or create
asset IDs from here). This runbook is the exact path to a live release.

---

## 1. What's already done (code)

- **Server-authoritative services** — `DataService` (session-locked profiles), `EconomyService`,
  `HatchService` (weighted rolls + pity + variants), `BoostService`, `PurchaseService`
  (idempotent `ProcessReceipt`), `TradeService`, `BattlePassService`, `EventService`, `Analytics`.
- **Monetization** — game passes, gem bundles (anchored "best value" tiering), luck potions,
  one-time Starter Pack, offline 2x boost, battle pass (50 tiers), weekly limited Mochi.
- **Retention loop** — hatch reveal theater, server-wide Mythic/Secret announcements, login streak,
  offline earnings, tutorial guaranteed-Rare hatch, battle-pass XP from play.
- **Client UIs** — HUD, egg shop with odds disclosure, inventory (equip/rebirth), shop, daily/offline
  claims, trade scaffold, starter pack, battle pass, tutorial.
- **Playable sandbox** — `MapBuilder.server.lua` generates a test island + harvest nodes.

---

## 2. Only one file needs real IDs

`src/ReplicatedStorage/Shared/Config/AssetIds.lua` — every Robux asset id lives here.
Fill in the real ids (Section 4) and `AssetIds.IsConfigured()` becomes true. No other file changes.

---

## 3. Roblox Studio setup (first time)

1. Install [Rojo](https://rojo.space/) and the **Rojo Studio plugin**.
2. Open Roblox Studio → create a new **Baseplate** place (or open your existing place).
3. `rojo serve` in this directory, then **Rojo > Connect** in Studio to sync `src/` into the place.
4. Confirm the tree looks right: `ServerScriptService/{Main,MapBuilder,Services/...}`,
   `ReplicatedStorage/{Remotes,Shared/...}`, `StarterPlayerScripts/main.client.lua`.

---

## 4. Creator Dashboard (needs a real person + real R$ assets)

For each item below: **Create →** *(Game Pass or Developer Product)*, set the price, then copy the
numeric ID into `AssetIds.lua`.

**Game passes** (prices are R$):
| Key | Price |
|---|---|
| 2xDough | 399 |
| 2xLuck | 499 |
| TripleHatch | 599 |
| AutoHatch | 349 |
| AutoClick | 249 |
| EquipSlots | 799 |
| VIP | 699 |
| FastHatch | 199 |
| Teleporter | 149 |

**Developer products:**
| AssetIds key | Contents |
|---|---|
| GemPack1..5 | 100 / 550 / 1200 / 2600 / 6000 gems (with bonus) |
| LuckPotion | 5x luck, 15 min |
| StarterPack | 400 gems + 5000 dough + 3 luck potions |
| OfflineBoost | doubles next offline claim |
| BattlePass | premium season track |

---

## 5. The map

A full procedural map ships in `MapBuilder.server.lua`: 8 zone islands (Meadow → Mochi Nebula)
with harvest nodes, bridges, decorations, zone signs, and a spawn. It builds automatically on
server start, so the game is playable with zero Studio work.

- Every harvest node carries the `HarvestNode` attribute (server + client both key off it).
- Zone themes/colors are in the `ZONE_THEMES` table at the top of `MapBuilder.server.lua`.
- To upgrade to authored art: build Studio geometry in the same positions, or replace
  `MapBuilder` entirely — just keep `HarvestNode = true` on any harvest part.

---

## 6. Test before going live

1. **Studio > Test > Play** (and **Team Test**) — verify harvest → dough → hatch → equip → rebirth.
2. In **Studio settings**, enable **Studio Access to API Services** so DataStores work in test.
3. Buy a game pass and a dev product in test (Roblox test purchases don't charge real money).
4. Verify idempotency: purchase the same dev product twice, confirm you're only granted once.
5. Verify odds disclosure shows in the egg shop for every egg.

---

## 7. Configure & publish the place

1. **Home → Game Settings:**
   - **Basic Info:** name, description, genre, icon + thumbnails.
   - **Permissions:** set to **Public**.
   - **Monetization:** enable **Game Passes** and **Developer Products**.
   - **Security:** enable **HTTP requests** only if you later add remote config; **Disable** for now.
2. Confirm **DataStores** and **MessagingService** are enabled (they are by default).
3. **File → Publish to Roblox** (creates the live place). Then **Create > Game** to make it a
   public experience if it isn't already.
4. Set up the **Age rating / content guidance** questionnaire honestly (gacha = disclose odds).

---

## 8. Post-launch

- Watch `AnalyticsService` events in the dashboard: `Funnel_First_Hatch`, `Funnel_First_Purchase`,
  `Funnel_First_Rebirth`, `Funnel_Tutorial_Complete`. These tell you where players drop off.
- Tune egg costs, odds, and zone walls (all in `Shared/Config/*.lua`) without touching logic.
- Flip seasonal/limited events via `Shared/Config/Events.lua` (or wire it to a remote config later).
- Add a Sound asset id to `HatchReveal.ChimeSoundId` for the escalating chime.

---

## Pre-launch checklist

- [ ] `AssetIds.lua` fully filled, `IsConfigured()` returns true
- [ ] All game passes + dev products created with correct prices
- [ ] Real map built; harvest nodes carry `HarvestNode` attribute
- [ ] Odds disclosure visible in egg shop
- [ ] Team Test: harvest/hatch/equip/rebirth/claim all work
- [ ] Test purchase grants exactly once (idempotency)
- [ ] Place published, Public, monetization enabled
- [ ] Icon + thumbnails + description set
