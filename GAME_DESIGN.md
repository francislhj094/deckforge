# Game Design Document

## Core Concept

A deck-builder roguelike with [CHOOSE YOUR THEME - see Theme Options below].

**Elevator Pitch:** _[Fill this in once you choose theme]_

**Target Audience:** Fans of Slay the Spire, Balatro, Monster Train who want [unique hook].

---

## Theme Options (Choose One)

### Option 1: Cyberpunk Hacker
- **Setting:** Corporate dystopia, digital infiltration
- **Characters:** Different hacker archetypes (Netrunner, Virus Specialist, Hardware Breaker)
- **Cards:** Programs, exploits, firewalls
- **Enemies:** ICE security, corporate agents, rogue AIs
- **Hook:** Multi-layered security systems, time pressure mechanics

### Option 2: Alchemist's Journey
- **Setting:** Medieval fantasy, substance transmutation
- **Characters:** Different alchemical schools (Transmutation, Vitality, Destruction)
- **Cards:** Potions, reagents, formulas
- **Enemies:** Mythical creatures, rival alchemists, corrupted experiments
- **Hook:** Combine cards to create new effects, risk/reward experimentation

### Option 3: Tactical Mech Combat
- **Setting:** Sci-fi battlefield, giant robot warfare
- **Characters:** Different mech chassis (Tank, Scout, Artillery)
- **Cards:** Weapons, systems, maneuvers
- **Enemies:** Enemy mechs, infantry, installations
- **Hook:** Heat management system, positional combat

### Option 4: Curse Breaker
- **Setting:** Dark fantasy, lifting ancient curses
- **Characters:** Different curse-breaker classes (Exorcist, Witch Hunter, Shaman)
- **Cards:** Rituals, artifacts, blessings
- **Enemies:** Cursed beings, demons, corrupted spirits
- **Hook:** Curse mechanics that affect both player and enemies

### Option 5: Time Traveler
- **Setting:** Paradox-fixing across eras
- **Characters:** Different temporal agents (Past Anchor, Future Scout, Present Manipulator)
- **Cards:** Timeline manipulation, paradoxes, historical events
- **Enemies:** Timeline anomalies, alternate selves, time police
- **Hook:** Cards from different eras interact, timeline branching

**Decision Point:** Choose theme before implementing any cards. Theme affects everything.

---

## Core Mechanics (Universal)

### Energy System
- **Starting Energy:** 3 per turn
- **Max Energy:** 10 (achievable through relics/cards)
- **Energy carries over:** No (resets each turn, like Slay the Spire)

### Block System
- **Block:** Prevents damage this turn
- **Resets:** Block = 0 at start of your turn (no permanent defense)
- **Frail Status:** -25% block gained
- **Vulnerable Status:** +50% damage taken

### Card Rarity
- **Common (70% of drops):** Basic effects, 0-1 energy cost
- **Uncommon (25% of drops):** Synergy cards, 1-2 energy cost
- **Rare (5% of drops):** Build-defining cards, 2-3 energy cost
- **Curse (special):** Negative effects, unplayable or harmful
- **Status (special):** Temporary effects added during combat

### Exhaust Mechanic
- **Exhaust:** Remove card from deck for rest of combat
- **Use Case:** Powerful one-time effects
- **Example:** "Deal 40 damage. Exhaust."

---

## Character Classes (3 for MVP)

### Character 1: [Name Based on Theme]
**Starting Deck (10 cards):**
- 5x Strike (deal 6 damage, 1 energy)
- 4x Defend (gain 5 block, 1 energy)
- 1x Starter Unique Card

**Starting Relic:** [Theme-appropriate]

**Playstyle:** Balanced, good for beginners

**Unique Mechanic:** [Define after theme chosen]

**40-60 Card Pool for this character**

---

### Character 2: [Name Based on Theme]
**Starting Deck (10 cards):**
- 5x Strike (deal 6 damage, 1 energy)
- 3x Defend (gain 5 block, 1 energy)
- 2x Starter Unique Cards

**Starting Relic:** [Theme-appropriate]

**Playstyle:** Aggressive, high risk/reward

**Unique Mechanic:** [Define after theme chosen]

**40-60 Card Pool for this character**

---

### Character 3: [Name Based on Theme]
**Starting Deck (10 cards):**
- 4x Strike (deal 6 damage, 1 energy)
- 5x Defend (gain 5 block, 1 energy)
- 1x Starter Unique Card

**Starting Relic:** [Theme-appropriate]

**Playstyle:** Defensive, control-oriented

**Unique Mechanic:** [Define after theme chosen]

**40-60 Card Pool for this character**

---

## Enemy Design

### Enemy Types (15 for MVP)

**Act 1: Early Game (Easy)**
1. **Basic Enemy 1:** Low HP, simple attack pattern
2. **Basic Enemy 2:** Medium HP, alternating attack/defend
3. **Basic Enemy 3:** Low HP, applies debuff
4. **Elite Enemy 1:** High HP, predictable but punishing
5. **Boss 1:** Multi-phase, teaches core mechanics

**Act 2: Mid Game (Medium)**
6. **Mid Enemy 1:** Summons minions
7. **Mid Enemy 2:** Buffs itself over time
8. **Mid Enemy 3:** Counterattacks when hit
9. **Elite Enemy 2:** High damage, vulnerable windows
10. **Boss 2:** Tests specific strategies

**Act 3: Late Game (Hard)**
11. **Late Enemy 1:** Multiple actions per turn
12. **Late Enemy 2:** Debuffs player heavily
13. **Late Enemy 3:** Adapts to player strategy
14. **Elite Enemy 3:** Complex multi-target fight
15. **Boss 3:** Final test of mastery

### Enemy Intent System
- **Attack (Red):** Shows damage number
- **Defend (Blue):** Gains block
- **Buff (Green):** Applies positive status
- **Debuff (Purple):** Applies negative status to player
- **Unknown (?):** Hidden intent (rare, late-game)

---

## Relics (30 for MVP)

### Starter Relics (1 per character)
1. **[Character 1 Starter]:** Bonus to starting energy or card draw
2. **[Character 2 Starter]:** Offensive bonus
3. **[Character 3 Starter]:** Defensive bonus

### Common Relics (15)
- Energy manipulation
- Basic stat boosts
- Card draw improvements
- Simple status immunities

### Uncommon Relics (10)
- Build-enabling effects
- Synergy amplifiers
- Risk/reward mechanics

### Rare Relics (4)
- Game-changing effects
- Boss relics with tradeoffs
- Run-defining power

**Design Rule:** Every relic should enable at least one viable strategy.

---

## Map Structure

### 3-Act Structure
- **Act 1:** 15 nodes (tutorial difficulty)
- **Act 2:** 20 nodes (ramps up challenge)
- **Act 3:** 15 nodes (final test)
- **Total:** 50 nodes per run

### Node Types
- **Combat (60%):** Fight enemies, get cards/gold/relics
- **Elite Combat (10%):** Harder fight, better rewards
- **Shop (10%):** Buy cards/relics, remove cards
- **Rest Site (10%):** Heal OR upgrade card
- **Event (10%):** Random events with choices
- **Boss (3 total):** End of each act

### Branching Paths
- Player chooses between 2-3 paths at each node
- Paths converge at boss
- Risk/reward: Elite paths have better rewards

---

## Progression Systems

### Run Progression (Within Single Run)
- Start with 10-card deck
- Add 1 card after most combats (player chooses from 3)
- Gain gold to spend in shops
- Find relics from elites and bosses
- Upgrade cards at rest sites (permanent +)
- Remove cards in shops (deck thinning)

### Meta-Progression (Between Runs)
- **Unlock Cards:** Win runs to unlock new cards for each character
- **Unlock Relics:** Achieve specific goals to unlock new relics
- **Unlock Characters:** Beat game with each character to unlock next
- **Ascension Levels:** 20 difficulty modifiers (Slay The Robot includes this)

### Ascension Modifiers (Examples)
- A1: Elites have +20% HP
- A5: Normal enemies have +50% HP
- A10: Bosses have +50% HP and new abilities
- A15: You start each combat with 1 Curse in hand
- A20: All of the above + enemies deal +20% damage

---

## Card Design Principles

### Balance Guidelines
- **0-cost cards:** Weak effects or conditions
- **1-cost cards:** Standard effects (6 damage, 5 block)
- **2-cost cards:** Strong effects (15+ damage, 12+ block)
- **3-cost cards:** Game-changing effects

### Synergy Types
- **Archetype Synergies:** Cards that work together (e.g., Poison deck)
- **Resource Synergies:** Cards that manipulate energy/draw
- **Status Synergies:** Cards that benefit from status effects
- **Multi-card Combos:** Specific 2-3 card combinations

### Design Tests
- **Does this card enable a strategy?**
- **Does it synergize with at least 5 other cards?**
- **Is it fun to play?**
- **Can I explain it in one sentence?**

---

## Combat Flow

### Turn Structure
1. **Enemy Intent Display:** Show what enemies will do
2. **Player Turn Starts:** Draw 5 cards, gain 3 energy
3. **Player Actions:** Play cards, end turn
4. **Enemy Turn:** Enemies execute their intents
5. **Turn Cleanup:** Block resets to 0, status effects tick
6. **Repeat**

### Win/Loss Conditions
- **Win:** Reduce all enemy HP to 0
- **Loss:** Player HP reaches 0 (permadeath)

### Combat Pacing
- Average combat: 3-5 turns
- Elite combat: 5-8 turns
- Boss combat: 8-15 turns

---

## Economy

### Gold Sources
- **Combat reward:** 10-20 gold
- **Elite reward:** 25-40 gold
- **Event reward:** Variable
- **Selling relics:** Shop-specific events

### Gold Sinks
- **Shop cards:** 50-150 gold
- **Shop relics:** 150-300 gold
- **Card removal:** 75 gold (increases per removal)
- **Card upgrade:** 50 gold (rare shop option)

### Reward Balance
- Players should visit shops 3-4 times per run
- Should afford 2-3 shop purchases per run
- Card removal should feel significant but achievable

---

## UI/UX Requirements

### Combat UI
- **Hand:** Display cards at bottom, hover to enlarge
- **Energy Counter:** Large, visible (top-left)
- **HP Bars:** Player (bottom-left), Enemies (above them)
- **Discard Pile:** Show count, click to view
- **Draw Pile:** Show count, click to view
- **Exhaust Pile:** Show count, click to view

### Map UI
- **Node visualization:** Clear paths, icons for node types
- **Current location:** Highlighted
- **Available paths:** Clickable, preview rewards

### Tooltips
- **Keywords:** Hover to see definition (Vulnerable, Weak, Strength, etc.)
- **Card preview:** Enlarge on hover
- **Enemy intent:** Hover to see detailed description

---

## Audio Requirements

### SFX Needed
- Card play
- Card draw
- Damage dealt
- Damage taken
- Block gained
- Energy gain
- UI clicks
- Victory fanfare
- Defeat sound

### Music Needed
- Main menu theme
- Combat theme (3 variations for Acts 1-3)
- Shop theme
- Boss theme
- Victory theme

**Initial Approach:** Use royalty-free assets from:
- OpenGameArt.org
- Freesound.org
- Incompetech.com

---

## Art Direction

### Visual Style Decision
**[Choose before creating any art assets]**

Options:
- **Pixel art:** Nostalgic, manageable scope (recommended for solo dev)
- **Vector minimalism:** Clean, scalable, modern
- **Hand-drawn:** Unique aesthetic, more time-intensive

### Color Palette (TBD based on theme)
- Primary colors: [3-4 colors]
- Accent colors: [2 colors]
- UI colors: Background, text, highlights

### Resolution
- **Native:** 1920x1080
- **UI Scale:** Support 1280x720 → 3840x2160
- **Steam Deck:** Optimize for 1280x800

---

## Playtesting Goals

### Week 1-2 (Core Combat)
- **Question:** Is playing 3 cards and defeating 1 enemy fun?
- **Metric:** Would I play this for 5 more minutes?

### Month 3 (Full Loop)
- **Question:** Is a 15-minute run compelling?
- **Metric:** Do I want to try "one more run"?

### Month 8 (Full Content)
- **Question:** Are 3 characters distinct and balanced?
- **Metric:** Do I want to play all 3 characters?

### Month 14 (Pre-Beta)
- **Question:** Is this worth $15-20?
- **Metric:** Would I recommend this to a friend?

---

## Risk Assessment

### High-Risk Areas
1. **Card balance:** Requires extensive playtesting
2. **Enemy AI:** Must be challenging but fair
3. **Replayability:** Needs sufficient content variety
4. **Performance:** Optimization for Steam Deck

### Mitigation Strategies
1. **Balance:** Start conservative, buff underused cards
2. **AI:** Use deterministic patterns, telegraph intents clearly
3. **Replayability:** Focus on synergies over raw card count
4. **Performance:** Profile early, optimize continuously

---

## Success Criteria (Phase 1)

### Must Have
- [ ] 1 character with 10 playable cards
- [ ] 2 enemy types with distinct behaviors
- [ ] Combat system: play cards, deal damage, take damage
- [ ] Energy system working
- [ ] Block system working
- [ ] 5-minute loop is fun

### Nice to Have
- [ ] Card animations
- [ ] SFX for card play
- [ ] UI polish

### Doesn't Matter Yet
- ❌ Steam integration
- ❌ Multiple characters
- ❌ Full art assets
- ❌ Music

---

## Next Actions

1. **Choose theme** from options above (or create your own)
2. **Name the game** based on chosen theme
3. **Design 10 starter cards** for Character 1
4. **Design 2 enemy types** with clear attack patterns
5. **Create mockup** of combat UI
6. **Install Godot** and clone Slay The Robot framework
7. **Start implementation** of core combat

**Decision Needed:** What theme resonates with you? This affects every design decision going forward.
