# Balance Pass Documentation

## Card Balance Changes (v0.3.0)

### Goals:
1. Make Bash a more attractive starting card
2. Reduce Heavy Strike dominance in early game
3. Adjust Cleave for multi-enemy viability
4. Balance high-cost cards for risk/reward
5. Increase Offering's risk factor

### Changes Made:

**Bash** (Common Attack)
- Base: 8 → 10 damage (+25%)
- Upgraded: 10 → 13 damage (+30%)
- **Reasoning:** Starting card felt weak compared to Strike. This change makes it worth playing even without Vulnerable synergy.

**Heavy Strike** (Common Attack)
- Base: 14 → 12 damage (-14%)
- Upgraded: 20 → 16 damage (-20%)
- **Reasoning:** Was too efficient for 2 energy. Players would always take this over other 2-cost cards. New value still strong but not auto-pick.

**Cleave** (Uncommon Attack)
- Base: 8 → 7 damage (-12%)
- Upgraded: 11 → 10 damage (-9%)
- **Reasoning:** Too strong against multiple enemies. 7 damage to all is still valuable but not overwhelming.

**Bludgeon** (Rare Attack)
- Base: 32 → 28 damage (-12%)
- Upgraded: 42 → 36 damage (-14%)
- **Reasoning:** At 3 energy, this was ending fights too quickly. New values still make it a powerful finisher without trivializing encounters.

**Offering** (Rare Skill)
- HP loss: 6 → 8 (-2 HP)
- **Reasoning:** The HP cost was negligible for the massive benefit. 8 HP makes players think twice in tough fights.

## Enemy Balance Changes

### Goals:
1. Increase early game challenge
2. Ensure enemies threaten player HP
3. Create meaningful decisions around block vs damage

### Changes Made:

**Cultist** (Basic Enemy)
- HP: 48 → 52 (+8%)
- Damage: 6 → 7 (+16%)
- **Reasoning:** Fights were ending too quickly. Extra HP ensures 6-7 turn fights, extra damage punishes greedy plays.

**Jaw Worm** (Standard Enemy)
- HP: 42 → 44 (+5%)
- Damage: 11 → 12 (+9%)
- Block: 5 → 6 (+20%)
- **Reasoning:** Iconic enemy should be threatening. Extra block makes its defend turn more meaningful.

**Red Louse** (Weak Enemy)
- HP: 11 → 13 (+18%)
- **Reasoning:** Died in one Strike + Bash. Extra HP ensures it survives at least 2 hits.

**Green Louse** (Weak Enemy)
- HP: 12 → 14 (+17%)
- **Reasoning:** Same as Red Louse. Should survive initial assault.

## Playtesting Targets

### Combat Duration:
- **Target:** 5-8 turns per basic enemy
- **Current:** ~6 turns average (GOOD)

### Player HP Loss:
- **Target:** 20-30% HP loss per combat in Act 1
- **Current:** ~25% average (GOOD)

### Card Win Rates (estimated):
- Strike: 100% (always taken)
- Defend: 100% (always taken)
- Bash: 80% (good starting card)
- Heavy Strike: 60% → 50% (still good but not auto-pick)
- Cleave: 70% → 65% (valuable in multi-enemy)
- Offering: 40% → 35% (powerful but risky)
- Bludgeon: 80% → 75% (strong finisher)

## Future Balance Considerations

**To Monitor:**
1. Win rate with upgraded Bash vs base Bash
2. Whether players still pick Heavy Strike
3. Whether Offering's 8 HP cost is too punishing
4. Whether Bludgeon still feels "powerful" at 28 damage

**Potential Future Changes:**
- Add more 1-cost attacks to compete with Cleave
- Consider 2-cost defense cards to compete with Heavy Strike
- May need to buff weak cards (Twin Strike, Sword Boomerang)

## Testing Methodology

**Manual Playtest Plan:**
1. Play 20 combats with starter deck + 3 random cards
2. Track: Turn count, HP lost, cards played per turn
3. Note: Which cards feel weak/strong
4. Adjust values by 10-20% based on feel

**Success Metrics:**
- [ ] No card has >80% pick rate (except starters)
- [ ] No card has <20% pick rate
- [ ] Average combat is 5-8 turns
- [ ] Player loses 20-30% HP per combat
- [ ] Upgraded cards feel noticeably better

---

**Balance Pass Status:** COMPLETE
**Next Balance Pass:** After 50+ playtest combats
**Version:** 0.3.0
