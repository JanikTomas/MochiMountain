# Mochi Mountain — Game Design Document

A floating-island idle collector / hatcher in the Pet Simulator / Bubble Gum Simulator genre,
with a new coat of paint. The game is a number-go-up treadmill with a slot-machine reward step in
the middle; every monetization hook attaches to one of three things: income speed, hatch luck, or
collection completion.

---

## 1. Core loop (30 seconds)

1. Click or hold to harvest **dough** from nodes (stud-based currency pickup).
2. Spend dough on **eggs** in the current zone.
3. The egg hatches into a **Mochi** of random rarity.
4. Equipped Mochis (3 slots at start) multiply click income and passive income.
5. Higher income buys better eggs, unlocks the next zone, and eventually you **Rebirth** for a
   permanent multiplier.

## 2. Currencies

| Currency | Earned by | Purpose |
|---|---|---|
| Dough | Clicking, passive, offline | Buy eggs, upgrades |
| Gems | Drops, quests, shop | Premium eggs, boosts, slot unlocks |
| Rebirth Tokens | Rebirthing | Permanent upgrade tree |
| Robux | Real money | Everything above, faster |

Dough is soft currency; Gems are the mid-tier and the main Robux funnel ("bundle" feel with a
`+14% BEST VALUE` anchor).

## 3. Progression

- **Zones (8):** Meadow, Candy Cliffs, Frost Peak, Lava Lagoon, Cloud Garden, Crystal Caverns,
  Starlight Summit, Mochi Nebula. Each gates a dough-cost wall roughly 2x the previous.
- **Rebirth:** reset dough/zones for a multiplier of `1 + 0.5 * rebirths`.
- **Rarities:** Common (60%), Uncommon (25%), Rare (10%), Epic (4%), Legendary (0.9%),
  Mythic (0.099%), **Secret (0.001%)** — the whale bait with a server-wide announcement.
- **Variants:** every Mochi can roll **Shiny (1/100)** or **Golden (1/1000)**.
- **Evolve/Fuse:** combine 5 identical Mochis into a stronger one (eats duplicates → sustained hatch demand).
- **Index:** completion-% screen with milestone rewards.

## 4. Monetization catalog

### Game passes (one-time)
| Pass | R$ | Effect |
|---|---|---|
| 2x Dough | 399 | Permanent income multiplier |
| 2x Luck | 499 | Doubles rare-tier weights |
| Triple Hatch | 599 | Open 3 eggs at once |
| Auto-Hatch | 349 | Hatch without clicking |
| Auto-Click | 249 | Hands-free harvesting |
| +3 Equip Slots | 799 | Stronger team |
| VIP | 699 | Chat tag, exclusive Mochi, 1.25x everything |
| Fast Hatch | 199 | Skip egg animation |
| Teleporter | 149 | Instant zone travel |

### Developer products (repeatable)
- **Gem packs:** 100 / 550 / 1200 / 2600 / 6000 gems, with progressively larger bonus tiers.
- **Luck Potions:** 15 min of 5x luck, stackable — the biggest repeat spender (consumable, lottery-tied).
- **Mythic Egg / Secret Egg:** guaranteed-rarity-floor eggs sold at a premium.
- **Instant Rebirth skip**, **Revive/Restock** for limited shop items.

### Time-limited / FOMO
- **Weekly rotating Limited Mochi** — only via a special egg for 7 days, never returns.
- **Seasonal events** with event-only currency and a battle pass.
- **Battle Pass:** 399 R$ premium track, 50 tiers, sparse free track.
- **Daily login streak:** Day 7 gives a good reward; missing a day resets it.
- **Flash sales:** countdown popup triggered after a player hits a wall.

### Social pressure hooks
- Server-wide chat announcement on any Mythic/Secret hatch.
- Leaderboard with pets displayed on character.
- Trading system (rarity = perceived value).
- Friend boost (+10% per friend in server), group-join reward.

## 5. UX patterns

- Huge, bright, always-on-screen shop button.
- First-purchase "Starter Pack" popup (~99 R$, 5x value) after ~10 minutes.
- Short tutorial guaranteeing a Rare hatch in the first minute.
- Progress bars almost full ("92% to next zone").
- Egg UI showing the top-tier silhouette next to its odds.
- Escalating chimes + screen shake on rare hatches.

## 6. Compliance (built in from day one)

- **Paid random items require odds disclosure** — the egg shop renders real drop rates from the
  same config the server rolls with.
- Real-money trading and off-platform sales are prohibited by Roblox policy.
- The core audience is young: no fake countdowns, fabricated social proof, hidden costs, or
  no-escape popups. Pity timers on paid eggs and a fair free path convert without the patterns
  that draw moderation/refund risk.

## 7. Implementation status

- **Implemented:** all currencies, zones, rarities + variants, rebirth, pity timers, all 9 game
  passes (wiring), gem packs, luck potions, starter pack, offline 2x, battle pass, trading,
  tutorial rare hatch, login streak, offline earnings, hatch reveal theater, analytics funnels,
  procedural 8-zone map.
- **Not yet implemented:** evolve/fuse (schema + service stub ready), auto-click/auto-hatch pass
  *behavior* (passes defined, income-loop wiring TODO), instant-rebirth skip, friend boost,
  group-join reward, index/completion screen UI, leaderboard UI.
