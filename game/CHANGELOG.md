# Changelog - Deck Forge

All notable changes to this project will be documented in this file.

## [Unreleased]

### Future Updates - Planned
- [ ] Act 4 content
- [ ] Additional characters
- [ ] Mod support
- [ ] Multiplayer features

---

## [1.0.0] - Phase 5 Complete - Launch Ready - 2026-07-21

### Added - Launch Preparation Systems ✨

**Steam Integration**
- Steam Manager - Steamworks SDK integration
- Steam achievements (50 achievements synced)
- Steam cloud saves
- Steam leaderboards (Daily Challenge)
- Steam overlay support
- Achievement mapping system

**Beta Testing Infrastructure**
- Feedback Manager - bug reports and feedback collection
- Crash report system
- System info collection
- Local feedback storage
- Server submission ready

**Analytics & Telemetry**
- Analytics Manager - gameplay metrics tracking
- Event tracking (runs, combats, cards, relics)
- Shop purchase tracking
- Event choice tracking
- Screen view tracking
- Session management

**Performance Monitoring**
- Performance Monitor - FPS and memory tracking
- Performance warnings system
- Statistics calculation (avg/min/max FPS)
- Memory usage monitoring
- Performance optimization tools
- Performance summary reports

### Technical
- **steam_manager.gd** - Steam SDK integration
- **feedback_manager.gd** - Feedback collection
- **analytics_manager.gd** - Gameplay analytics
- **performance_monitor.gd** - Performance tracking

### Changed
- Total LOC: 5,548 → 6,195 (+647, +12%)
- Total Scripts: 31 → 35 (+4)
- Systems: 20 → 24 (+4)

---

---

## [1.0.0] - Phase 4 Complete - Polish & Systems - 2026-07-21

### Added - Phase 4 Polish & Advanced Systems ✨

#### Week 5-8: UI/UX Polish & Final Systems

**Animation Manager**
- Complete tween-based animation system
- Fade in/out, slide, scale, bounce animations
- Card hover/play animations
- Screen transitions
- Button press feedback

**Visual Effects Manager**
- Particle effect system with 10+ presets
- Damage hit, block gain, heal effects
- Buff/debuff visual feedback
- Gold, relic, energy effects
- Intensity-based scaling

**Damage Numbers Manager**
- Floating damage numbers with animations
- Block/heal number display
- Color-coded feedback (red/blue/green)
- Smooth fade and movement animations

**Settings Menu**
- Master, music, SFX volume controls
- Fullscreen toggle
- VSync toggle
- Tutorial enable/disable
- Screen shake toggle
- Damage numbers toggle
- FPS display
- All settings persist

**Tutorial Manager**
- 15 progressive tutorial steps
- Trigger-based system
- Save/load tutorial progress
- Step completion tracking
- Tutorial enable/disable
- Reset functionality

**Balance Manager**
- Centralized balance values
- Player, enemy, card stats
- Gold economy
- Shop prices
- Status effect multipliers
- Ascension scaling reference
- Easy tuning interface

### Changed
- Total LOC: 4,284 → 5,548 (+1,264, +30%)
- Total Scripts: 25 → 31 (+6)
- Total Systems: 14 → 20 (+6)

### Technical
- **animation_manager.gd** - UI animation system
- **visual_effects_manager.gd** - Particle effects
- **damage_numbers_manager.gd** - Floating numbers
- **settings_menu.gd** - Settings UI
- **tutorial_manager.gd** - Tutorial system
- **balance_manager.gd** - Balance centralization

---

## [0.8.0] - Phase 3 Complete - Act 2 Content - 2026-07-20

### Added - Act 2 Enemy Expansion ✨

#### Act 2 Normal Enemies (+10)
- **Spheric Guardian** - Defensive construct with Artifact
- **Book of Stabbing** - Animated tome with multi-stab
- **Chosen** - Dark cultist (98 HP)
- **Mugger** - Steals gold on attack
- **Snake Plant** - Applies Frail debuff
- **Centurion** - Disciplined soldier with Strength scaling
- **Mystic** - Healer with Ritual buff
- **Shelled Parasite** - Life-draining attacks
- **Exploder** - Suicide bomber (30 damage explosion)
- **Taskmaster** - Summons enslaved minions

#### Act 2 Elite Enemies (+3)
- **Gremlin Leader** (148 HP) - Buffs all enemies with +3 Strength
- **Slavers (Red & Blue)** (50 HP each) - Tag-team duo with debuffs
- **Book of Stabbing (Elite)** (160 HP) - Massive tome with Strength scaling

#### Act 2 Bosses (+3)
- **The Collector** (282 HP) - Summons Torch Head minions
- **Bronze Automaton** (300 HP) - Charges Hyper Beam (45 damage)
- **The Champ** (400 HP) - Enrages at 50% HP

#### New Enemy Mechanics
- **Artifact** - Prevents next debuff
- **Gold Stealing** - Reduces player gold
- **Frail** - Reduces block effectiveness
- **Life Drain** - Heal on damage dealt
- **Suicide Attacks** - Explode on death/low HP
- **Summoning** - Call reinforcements mid-fight
- **Enrage** - Gain Strength when below HP threshold
- **Charge Attacks** - Telegraph huge damage spike

### Technical
- **enemy_database.gd** - Enemy loading system with Act support
- **act2_enemies.json** - 10 Act 2 normal enemies
- **act2_elites.json** - 3 Act 2 elite encounters
- **act2_bosses.json** - 3 Act 2 boss fights

### Changed
- Total enemies: 18 → 34 (+16, +89%)
- Total elites: 3 → 6 (+3, +100%)
- Total bosses: 3 → 6 (+3, +100%)
- Acts available: 1 → 2 (+1, +100%)
- Average enemy HP: +50-60% in Act 2
- Average damage output: +50% in Act 2

---

## [0.7.0] - Phase 3 Week 3-4 - The Defect - 2026-07-20

### Added - The Defect Character ✨

#### New Playable Character
- **The Defect** - Sentient automaton
- **Starting HP:** 75
- **Starting Deck:** 5 Strike_b, 5 Defend_b, 1 Zap, 1 Dualcast
- **Starting Relic:** Cracked Core (Channel 1 Lightning at combat start)
- **Playstyle:** Orb channeling, focus scaling, passive automation

#### Orb System (4 Orb Types)
- **Lightning Orb** - Deal 3(8) damage to random enemy each turn
- **Frost Orb** - Gain 2(5) block each turn
- **Dark Orb** - Deal 6(20) damage, increases each turn
- **Plasma Orb** - Gain 1(2) energy next turn

#### Defect Cards (+38 cards)
**Total: 125 cards** (was 87)

**Starter Cards (4):**
- Strike_b, Defend_b, Zap, Dualcast

**Common Cards (11):**
- Ball Lightning, Cold Snap, Charge Battery, Coolheaded
- Leap, Streamline, Compile Driver, Barrage, Stack

**Uncommon Cards (17):**
- Capacitor, Defragment, Glacier, Heatsinks, Loop
- Rainbow, Recursion, Static Discharge, Storm, Tempest, Turbo

**Rare Cards (6):**
- Electrodynamics, Meteor Strike, Multi-cast, Thunder Strike

#### Defect Relics (+10 relics)
**Total: 42 relics** (was 32)

- Cracked Core (Starter) - Start with 1 Lightning
- Data Disk - Start with +1 Focus
- Emotion Chip - Damage triggers all orbs
- Frozen Core - Empty slots → Frost
- Gold-Plated Cables - Rightmost orb x2
- Inserter - Random orb every 2 turns
- Nuclear Battery - Start with 1 Plasma
- Runic Capacitor - Start with +3 Orb slots
- Symbiotic Virus - Start with 1 Dark
- Turbo Egg - Upgrade Strikes/Defends

#### New Mechanics
- **Channel** - Add orb to available slot
- **Evoke** - Trigger orb active effect
- **Focus** - Permanent stat scaling orb effects
- **Orb Slots** - Limited space (3 default, expandable)

### Technical
- **defect_cards.json** (11 cards)
- **defect_cards_expansion.json** (27 cards)
- **defect_relics.json** (10 relics)
- Updated CardDatabase to load Defect cards
- Updated RelicDatabase to load Defect relics
- Updated Character Select to enable Defect

### Changed
- Total cards: 87 → 125 (+38, +44%)
- Total relics: 32 → 42 (+10, +31%)
- Playable characters: 2 → 3 (+1, +50%)
- Defect button now enabled in character select

---

## [0.6.0] - Phase 3 Week 1-2 - The Silent - 2026-07-20

### Added - The Silent Character ✨

#### New Playable Character
- **The Silent** - Rogue-style character
- **Starting HP:** 70
- **Starting Deck:** 5 Strike_g, 5 Defend_g, 1 Survivor, 1 Neutralize
- **Starting Relic:** Ring of the Snake (+2 card draw at combat start)
- **Playstyle:** Poison, shivs, card draw, combos

#### Silent Cards (+44 cards)
**Total: 87 cards** (was 43)

**Starter Cards (4):**
- Strike_g, Defend_g, Survivor, Neutralize

**Common Cards (14):**
- Deadly Poison, Blade Dance, Poisoned Stab, Quick Slash
- Acrobatics, Dagger Spray, Dagger Throw, Cloak and Dagger
- Leg Sweep, Outmaneuver, Predator, Prepared, Sucker Punch

**Uncommon Cards (18):**
- Backstab, Bouncing Flask, Catalyst, Endless Agony
- Eviscerate, Footwork, Heel Hook, Malaise, Noxious Fumes
- Skewer, Terror, Well-Laid Plans

**Rare Cards (8):**
- Burst, Infinite Blades, Storm of Steel, Wraith Form

**Special Cards (1):**
- Shiv - Generated 0-cost attack

#### Silent Relics (+10 relics)
**Total: 32 relics** (was 22)

- Ring of the Snake (Starter), Ninja Scroll, Kunai, Shuriken
- Snecko Skull, Wrist Blade, Letter Opener, Tingsha
- Toxic Egg, Oddly Smooth Stone

#### New Mechanics (Design)
- **Poison:** Damage over time mechanic
- **Shiv Generation:** Create 0-cost attacks
- **Discard Synergies:** Cards that benefit from discarding
- **Weak Focus:** Multiple Weak-applying cards

### Technical
- **characters.json** (character definitions)
- **silent_cards.json** (11 cards)
- **silent_cards_expansion.json** (33 cards)
- **silent_relics.json** (10 relics)
- Updated CardDatabase, RelicDatabase, Character Select

### Changed
- Total cards: 43 → 87 (+44, +102%)
- Total relics: 22 → 32 (+10, +45%)
- Playable characters: 1 → 2 (+1, +100%)

---

## [0.5.0] - Phase 2 Complete - 2026-07-20
## [0.4.0] - Phase 2 Week 2 Complete - 2026-07-20
## [0.3.0] - Phase 1 Complete - 2026-07-20
## [0.2.0] - 2026-07-20
## [0.1.0] - 2026-07-20

---

## Project Milestones

### ✅ Phase 0: Foundation (Week 1) - COMPLETE
### ✅ Phase 1: Prototype (Weeks 2-4) - COMPLETE
### ✅ Phase 2: Core Content (Months 2-3) - COMPLETE
### ✅ Phase 3: Character Expansion & Act 2 (Months 4-6) - COMPLETE
- ✅ The Silent (44 cards, 10 relics)
- ✅ The Defect (38 cards, 10 relics)
- ✅ Act 2 content (10 enemies, 3 elites, 3 bosses)

### 📅 Phase 4: Polish & Systems (Months 7-10)
### 📅 Phase 5: Beta & Launch (Months 11-15)

---

*Phase 3: 100% Complete - Ready for Phase 4!*


### Added - The Silent Character ✨

#### New Playable Character
- **The Silent** - Rogue-style character
- **Starting HP:** 70
- **Starting Deck:** 5 Strike_g, 5 Defend_g, 1 Survivor, 1 Neutralize
- **Starting Relic:** Ring of the Snake (+2 card draw at combat start)
- **Playstyle:** Poison, shivs, card draw, combos

#### Silent Cards (+44 cards)
**Total: 87 cards** (was 43)

**Starter Cards (4):**
- Strike_g - 6 damage (9 upgraded)
- Defend_g - 5 block (8 upgraded)
- Survivor - 8 block, discard 1 (11 block upgraded)
- Neutralize - 0-cost, 3 damage + Weak (4 damage upgraded)

**Common Cards (14):**
- Deadly Poison, Blade Dance, Poisoned Stab
- Quick Slash, Acrobatics, Dagger Spray
- Dagger Throw, Cloak and Dagger, Leg Sweep
- Outmaneuver, Predator, Prepared
- Sucker Punch

**Uncommon Cards (18):**
- Backstab, Bouncing Flask, Catalyst
- Endless Agony, Eviscerate, Footwork
- Heel Hook, Malaise, Noxious Fumes
- Skewer, Terror, Well-Laid Plans

**Rare Cards (8):**
- Burst, Infinite Blades, Storm of Steel
- Wraith Form

**Special Cards (1):**
- Shiv - Generated 0-cost attack

#### Silent Relics (+10 relics)
**Total: 32 relics** (was 22)

- Ring of the Snake (Starter) - Draw 2 cards at combat start
- Ninja Scroll - Start with 3 Shivs
- Kunai - 3 attacks → +1 Dexterity
- Shuriken - 3 attacks → +1 Strength
- Snecko Skull - +1 Poison amplification
- Wrist Blade - 0-cost attacks +4 damage
- Letter Opener - 3 skills → 5 AOE damage
- Tingsha - Discard → 3 random damage
- Toxic Egg - Upgrade Strikes/Defends
- Oddly Smooth Stone - Start with +1 Dexterity

#### New Mechanics (Design)
- **Poison:** Damage over time mechanic
- **Shiv Generation:** Create 0-cost attacks
- **Discard Synergies:** Cards that benefit from discarding
- **Weak Focus:** Multiple Weak-applying cards
- **Card Draw:** Heavy draw-focused playstyle

### Technical
- **characters.json** (character definitions)
- **silent_cards.json** (11 cards)
- **silent_cards_expansion.json** (33 cards)
- **silent_relics.json** (10 relics)
- Updated CardDatabase to load Silent cards
- Updated RelicDatabase to load Silent relics
- Updated Character Select to enable Silent

### Changed
- Total cards: 43 → 87 (+44, +102%)
- Total relics: 22 → 32 (+10, +45%)
- Playable characters: 1 → 2 (+1, +100%)
- Silent button now enabled in character select

---

## [0.5.0] - Phase 2 Complete - 2026-07-20

### Added - Procedural Maps & Balance ✨
- Procedural map generation (MapGenerator)
- Comprehensive balance pass
- 3 balance adjustments applied
- Complete Phase 2 documentation

---

## [0.4.0] - Phase 2 Week 2 Complete - 2026-07-20

### Added - Events, Relics, Systems Integration ✨
- Event system (10 unique events)
- 10 new relics (12 → 22)
- EventDatabase singleton
- All systems integrated

---

## [0.3.0] - Phase 1 Complete - 2026-07-20

### Added - Rest Sites & Balance Pass ✨
- Rest site system (heal OR upgrade)
- Balance pass on cards and enemies
- BALANCE_LOG.md documentation

---

## [0.2.0] - 2026-07-20

### Added - Enemy Variety & Rewards ✨
- EnemyDatabase (110 LOC)
- 5 enemy types
- RewardsScreen (90 LOC)
- 12 relics

---

## [0.1.0] - 2026-07-20

### Added - Foundation Complete ✅
- Core systems architecture
- Combat system
- 23 cards
- Complete core loop

---

## Project Milestones

### ✅ Phase 0: Foundation (Week 1) - COMPLETE
### ✅ Phase 1: Prototype (Weeks 2-4) - COMPLETE
### ✅ Phase 2: Core Content (Months 2-3) - COMPLETE
### 🚧 Phase 3: Character Expansion (Months 4-6) - 40% COMPLETE
- ✅ The Silent (44 cards, 10 relics)
- ⏳ The Defect (In Progress)
- ⏳ Act 2 content (Pending)

### 📅 Phase 4: Polish & Systems (Months 7-10)
### 📅 Phase 5: Beta & Launch (Months 11-15)

---

## Version History

- **v0.6.0** (2026-07-20) - Phase 3 Week 1-2 - The Silent
- **v0.5.0** (2026-07-20) - Phase 2 Complete - Maps & Balance
- **v0.4.0** (2026-07-20) - Phase 2 Week 2 - Events & Relics
- **v0.3.0** (2026-07-20) - Phase 1 Complete - Rest & Balance
- **v0.2.0** (2026-07-20) - Enemy variety & rewards
- **v0.1.0** (2026-07-20) - Foundation Complete

---

*Phase 3: 40% Complete - The Silent is Playable!*
