# Mochi Mountain — Economy & Balancing

All numbers live in `src/ReplicatedStorage/Shared/Config/` and `Shared/Constants.lua`. Edit the
tables, not the logic.

## Rarity odds & multipliers

| Rarity | Base weight | Odds | Click/passive multiplier |
|---|---|---|---|
| Common | 60 | 60% | 1x |
| Uncommon | 25 | 25% | 1.5x |
| Rare | 10 | 10% | 3x |
| Epic | 4 | 4% | 6x |
| Legendary | 0.9 | 0.9% | 15x |
| Mythic | 0.099 | 0.099% | 40x |
| Secret | 0.001 | 0.001% | 100x |

Higher-tier eggs shift weight off Common and toward Legendary+ (see `Eggs.lua` for exact per-egg
weights). Variants multiply on top: Shiny (1/100) = 2x, Golden (1/1000) = 5x.

## Eggs & zones

| Egg | Zone | Cost (dough) |
|---|---|---|
| Basic | Meadow | 10 |
| Candy | Candy Cliffs | 250 |
| Frost | Frost Peak | 2,500 |
| Lava | Lava Lagoon | 25,000 |
| Cloud | Cloud Garden | 250,000 |
| Crystal | Crystal Caverns | 2,500,000 |
| Starlight | Starlight Summit | 25,000,000 |
| Nebula | Mochi Nebula | 250,000,000 |

Premium (gem) eggs: Mythic Egg 1,200 gems (guaranteed Mythic+), Secret Egg 6,000 gems
(guaranteed Secret). Zone unlock walls run 1k → 1B dough, each ~2x the last.

## Income model

- Click value = `max(equipped power, 1) * rebirth * pass`, where equipped power sums each Mochi's
  `Power * variant * (1 + 0.1 * (level - 1))`.
- Passive = sum of equipped `Passive * variant`, times rebirth and pass multipliers.
- Rebirth multiplier = `1 + 0.5 * rebirths`.
- Offline earnings = `passive * elapsed * 0.5`, capped at 8 hours, claimable once.

## Pity & luck caps

- `MAX_LUCK_MULTIPLIER = 10` — luck cannot scale non-Common weights beyond 10x.
- `LEGENDARY_PITY_THRESHOLD = 200` — force Legendary after 200 non-Legendary hatches.
- Luck Potion: 5x for 15 minutes (gems or dev product).

## Gem packs (anchored tiers)

| Label | Gems | Bonus | Tag |
|---|---|---|---|
| Handful | 100 | 0 | — |
| Pouch | 550 | 0 | — |
| Chest | 1200 | +50 | +4% BONUS |
| Vault | 2600 | +220 | +8% BONUS |
| Trove | 6000 | +750 | +14% BEST VALUE |

## Battle pass

50 tiers. XP = `BaseXpPerTier * tier + XpGrowthPerTier * tier * (tier-1) / 2` cumulative
(100 base, +20/tier). XP sources: 5/hatch, 500/rebirth, 50/daily claim. Free track = dough only;
premium adds gems, luck potions, an equip slot (tier 25), and the exclusive Mochi (tier 50).

## Game pass prices

2x Dough 399 · 2x Luck 499 · Triple Hatch 599 · Auto-Hatch 349 · Auto-Click 249 ·
+3 Equip Slots 799 · VIP 699 · Fast Hatch 199 · Teleporter 149.

## Tuning philosophy

- Each zone should take ~2x longer than the last; watch `First_Rebirth` and zone-wall drop-off in
  Analytics to find where players stall.
- Secret stays at 0.001% — it's the collection-completion whale bait, not an income source.
- Pity timers raise paid spend (a whale who knows a Mythic is guaranteed will buy the full N rolls
  instead of rage-quitting a dry streak) and keep odds disclosure clean.
