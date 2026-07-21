# Card Design Template & Implementation Guide

## Using Slay The Robot's JSON Card System

Cards in Slay The Robot are defined via JSON files, enabling rapid iteration without code changes.

---

## Basic Card Structure

```json
{
  "id": "strike",
  "name": "Strike",
  "description": "Deal {damage} damage.",
  "cost": 1,
  "type": "attack",
  "rarity": "common",
  "target": "single_enemy",
  "effects": [
    {
      "type": "damage",
      "amount": 6
    }
  ]
}
```

---

## Card Properties Reference

### Required Fields
- **id** (string): Unique identifier (lowercase, underscores)
- **name** (string): Display name
- **description** (string): Card text (use {keywords} for dynamic values)
- **cost** (integer): Energy cost (0-3 typical)
- **type** (string): "attack" | "skill" | "power" | "curse" | "status"
- **rarity** (string): "common" | "uncommon" | "rare" | "special"
- **target** (string): "single_enemy" | "all_enemies" | "self" | "random_enemy"
- **effects** (array): List of effect objects

### Optional Fields
- **upgraded** (boolean): Whether this is the upgraded version
- **exhaust** (boolean): Remove from deck after playing
- **ethereal** (boolean): Exile if not played this turn
- **innate** (boolean): Starts in opening hand
- **retain** (boolean): Don't discard at end of turn
- **unplayable** (boolean): Can't be played (for curses)

---

## Effect Types

### Damage Effects
```json
{
  "type": "damage",
  "amount": 6,
  "multiplier": 1.0,
  "pierce": false
}
```

### Block Effects
```json
{
  "type": "block",
  "amount": 5
}
```

### Draw Cards
```json
{
  "type": "draw",
  "amount": 2
}
```

### Gain Energy
```json
{
  "type": "energy",
  "amount": 1
}
```

### Apply Status
```json
{
  "type": "apply_status",
  "status": "vulnerable",
  "amount": 2,
  "target": "enemy"
}
```

### Multi-Effect Cards
```json
{
  "id": "bash",
  "name": "Bash",
  "description": "Deal {damage} damage. Apply {vulnerable} Vulnerable.",
  "cost": 2,
  "type": "attack",
  "rarity": "common",
  "target": "single_enemy",
  "effects": [
    {
      "type": "damage",
      "amount": 8
    },
    {
      "type": "apply_status",
      "status": "vulnerable",
      "amount": 2,
      "target": "enemy"
    }
  ]
}
```

---

## Status Effects Reference

### Debuffs (Applied to Enemies or Player)
- **vulnerable**: Takes +50% damage
- **weak**: Deals -25% damage
- **frail**: Gains -25% block
- **poison**: Loses HP at start of turn
- **burn**: Takes damage when played

### Buffs (Applied to Player or Enemies)
- **strength**: +X damage per attack
- **dexterity**: +X block per defense
- **vigor**: Next attack deals +X damage (consumed)
- **plated_armor**: Loses X before HP

---

## Card Design Examples

### Starter Attack (Common)
```json
{
  "id": "strike",
  "name": "Strike",
  "description": "Deal {damage} damage.",
  "cost": 1,
  "type": "attack",
  "rarity": "common",
  "target": "single_enemy",
  "effects": [
    {
      "type": "damage",
      "amount": 6
    }
  ]
}
```

**Upgraded Version:**
```json
{
  "id": "strike_plus",
  "name": "Strike+",
  "description": "Deal {damage} damage.",
  "cost": 1,
  "type": "attack",
  "rarity": "common",
  "target": "single_enemy",
  "upgraded": true,
  "effects": [
    {
      "type": "damage",
      "amount": 9
    }
  ]
}
```

---

### Starter Defend (Common)
```json
{
  "id": "defend",
  "name": "Defend",
  "description": "Gain {block} Block.",
  "cost": 1,
  "type": "skill",
  "rarity": "common",
  "target": "self",
  "effects": [
    {
      "type": "block",
      "amount": 5
    }
  ]
}
```

---

### AOE Attack (Uncommon)
```json
{
  "id": "cleave",
  "name": "Cleave",
  "description": "Deal {damage} damage to ALL enemies.",
  "cost": 1,
  "type": "attack",
  "rarity": "uncommon",
  "target": "all_enemies",
  "effects": [
    {
      "type": "damage",
      "amount": 8
    }
  ]
}
```

---

### Draw Engine (Uncommon)
```json
{
  "id": "battle_trance",
  "name": "Battle Trance",
  "description": "Draw {draw} cards. You cannot draw additional cards this turn.",
  "cost": 0,
  "type": "skill",
  "rarity": "uncommon",
  "target": "self",
  "effects": [
    {
      "type": "draw",
      "amount": 3
    },
    {
      "type": "apply_status",
      "status": "no_draw",
      "amount": 1,
      "target": "self"
    }
  ]
}
```

---

### Power Card (Rare)
```json
{
  "id": "demon_form",
  "name": "Demon Form",
  "description": "At the start of your turn, gain {strength} Strength.",
  "cost": 3,
  "type": "power",
  "rarity": "rare",
  "target": "self",
  "effects": [
    {
      "type": "apply_power",
      "power": "demon_form",
      "amount": 2
    }
  ]
}
```

---

### Exhaust Card (Uncommon)
```json
{
  "id": "offering",
  "name": "Offering",
  "description": "Lose {hp_loss} HP. Gain {energy} Energy. Draw {draw} cards. Exhaust.",
  "cost": 0,
  "type": "skill",
  "rarity": "uncommon",
  "target": "self",
  "exhaust": true,
  "effects": [
    {
      "type": "lose_hp",
      "amount": 6
    },
    {
      "type": "energy",
      "amount": 2
    },
    {
      "type": "draw",
      "amount": 3
    }
  ]
}
```

---

### Curse Card (Special)
```json
{
  "id": "curse_pain",
  "name": "Pain",
  "description": "Unplayable. When drawn, lose {hp_loss} HP.",
  "cost": 999,
  "type": "curse",
  "rarity": "special",
  "target": "self",
  "unplayable": true,
  "effects": [
    {
      "type": "on_draw",
      "effect": {
        "type": "lose_hp",
        "amount": 1
      }
    }
  ]
}
```

---

## Character-Specific Card Pools

### Character 1: Balanced Fighter
**File:** `game/cards/character1_cards.json`

**Starting Deck (10 cards):**
- 5x Strike (deal 6 damage, 1 energy)
- 4x Defend (gain 5 block, 1 energy)
- 1x Bash (deal 8 damage + 2 vulnerable, 2 energy)

**Card Pool (40-60 cards total):**

**Common (20 cards):**
- Attacks: Strike variants, heavy strike, twin strike
- Skills: Defend variants, shrug it off, flex
- Powers: Basic damage/block bonuses

**Uncommon (15 cards):**
- Synergy attacks: Pummel, cleave, whirlwind
- Utility: Battle trance, double tap, seeing red
- Powers: Inflame, metallicize

**Rare (10 cards):**
- Build-defining: Demon form, bludgeon, barricade
- High-impact: Feed, reaper, limit break

---

## Starter Card Set Template (Use This to Begin)

Create `game/cards/starter_cards.json`:

```json
{
  "cards": [
    {
      "id": "strike",
      "name": "Strike",
      "description": "Deal 6 damage.",
      "cost": 1,
      "type": "attack",
      "rarity": "common",
      "target": "single_enemy",
      "effects": [{"type": "damage", "amount": 6}]
    },
    {
      "id": "defend",
      "name": "Defend",
      "description": "Gain 5 Block.",
      "cost": 1,
      "type": "skill",
      "rarity": "common",
      "target": "self",
      "effects": [{"type": "block", "amount": 5}]
    },
    {
      "id": "bash",
      "name": "Bash",
      "description": "Deal 8 damage. Apply 2 Vulnerable.",
      "cost": 2,
      "type": "attack",
      "rarity": "common",
      "target": "single_enemy",
      "effects": [
        {"type": "damage", "amount": 8},
        {"type": "apply_status", "status": "vulnerable", "amount": 2, "target": "enemy"}
      ]
    },
    {
      "id": "heavy_strike",
      "name": "Heavy Strike",
      "description": "Deal 14 damage.",
      "cost": 2,
      "type": "attack",
      "rarity": "common",
      "target": "single_enemy",
      "effects": [{"type": "damage", "amount": 14}]
    },
    {
      "id": "shrug_it_off",
      "name": "Shrug It Off",
      "description": "Gain 8 Block. Draw 1 card.",
      "cost": 1,
      "type": "skill",
      "rarity": "common",
      "target": "self",
      "effects": [
        {"type": "block", "amount": 8},
        {"type": "draw", "amount": 1}
      ]
    },
    {
      "id": "cleave",
      "name": "Cleave",
      "description": "Deal 8 damage to ALL enemies.",
      "cost": 1,
      "type": "attack",
      "rarity": "uncommon",
      "target": "all_enemies",
      "effects": [{"type": "damage", "amount": 8}]
    },
    {
      "id": "twin_strike",
      "name": "Twin Strike",
      "description": "Deal 5 damage twice.",
      "cost": 1,
      "type": "attack",
      "rarity": "common",
      "target": "single_enemy",
      "effects": [
        {"type": "damage", "amount": 5},
        {"type": "damage", "amount": 5}
      ]
    },
    {
      "id": "battle_trance",
      "name": "Battle Trance",
      "description": "Draw 3 cards.",
      "cost": 0,
      "type": "skill",
      "rarity": "uncommon",
      "target": "self",
      "effects": [{"type": "draw", "amount": 3}]
    },
    {
      "id": "power_through",
      "name": "Power Through",
      "description": "Add 2 Wounds to hand. Gain 15 Block.",
      "cost": 1,
      "type": "skill",
      "rarity": "uncommon",
      "target": "self",
      "effects": [
        {"type": "add_to_hand", "card": "wound", "amount": 2},
        {"type": "block", "amount": 15}
      ]
    },
    {
      "id": "offering",
      "name": "Offering",
      "description": "Lose 6 HP. Gain 2 Energy. Draw 3 cards. Exhaust.",
      "cost": 0,
      "type": "skill",
      "rarity": "rare",
      "target": "self",
      "exhaust": true,
      "effects": [
        {"type": "lose_hp", "amount": 6},
        {"type": "energy", "amount": 2},
        {"type": "draw", "amount": 3}
      ]
    }
  ]
}
```

---

## Card Balance Guidelines

### Energy Cost vs Effect Power
- **0 Energy:** Very weak effect OR strong drawback
- **1 Energy:** Standard effect (6 damage, 5 block)
- **2 Energy:** Strong effect (14+ damage, 12+ block, or multi-effect)
- **3 Energy:** Game-changing effect (powers, massive damage/block)

### Damage Scaling
- **Common attacks:** 6-8 damage per energy
- **Uncommon attacks:** 10-14 damage per energy (with conditions)
- **Rare attacks:** 20+ damage per energy (with significant drawback or setup)

### Block Scaling
- **Common skills:** 5-6 block per energy
- **Uncommon skills:** 8-12 block per energy (with bonus effect)
- **Rare skills:** 15+ block per energy (or block-scaling mechanics)

### Card Draw Value
- **Draw 1 card:** Worth ~0.5 energy
- **Draw 2 cards:** Worth ~1 energy
- **Draw 3+ cards:** Needs significant drawback or high cost

---

## Upgrade Philosophy

### Option 1: Increase Numbers
- Strike: 6 → 9 damage
- Defend: 5 → 8 block

### Option 2: Reduce Cost
- Heavy Strike: 2 energy → 1 energy (keep damage same)

### Option 3: Add Effect
- Bash: Add +1 vulnerable on upgrade
- Shrug It Off: Add "draw 1 card" on upgrade

### Option 4: Remove Drawback
- Clash+: Remove "only playable if hand has only attacks"

---

## Implementation Checklist

### For Each Card You Design:

- [ ] **Does it fit your theme?**
- [ ] **Is the effect clear from description?**
- [ ] **Does it synergize with at least 5 other cards?**
- [ ] **Is the energy cost balanced?**
- [ ] **Does the upgraded version feel meaningful?**
- [ ] **Can I explain this card in one sentence?**
- [ ] **Would I be excited to pick this card in a run?**

---

## Next Steps

1. **Create your first 10 cards** using the starter template above
2. **Load them into Slay The Robot framework** (follow framework docs)
3. **Playtest in combat scene**
4. **Iterate based on feel** - Does playing this card feel good?
5. **Expand to 20 cards** once core 10 feel balanced

**Remember:** Slay the Spire's first playable build had only 75 cards total. You don't need 500 cards to start. Focus on making 20 cards that feel amazing to play.
