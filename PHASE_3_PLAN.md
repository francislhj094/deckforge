# Phase 3 Development Plan - Character Expansion

## Overview
Expand the game with 2 new playable characters, each with unique mechanics and card sets.

## Goals (Months 4-6)

### Character 1: The Silent (Rogue)
- **Playstyle:** Poison, shivs, card draw, combo-oriented
- **Mechanics:** 
  - Poison damage over time
  - Shiv generation (0-cost attacks)
  - Combo multipliers
  - Discard synergies
- **Cards:** 40-50 unique cards
- **Starting Deck:** 5 Strike, 5 Defend, 1 Survivor (unique starter)

### Character 2: The Defect (Mage)
- **Playstyle:** Orb management, focus gain, passive damage
- **Mechanics:**
  - Lightning/Frost/Dark orbs
  - Orb slots and evocation
  - Focus scaling
  - Channeling system
- **Cards:** 40-50 unique cards
- **Starting Deck:** 5 Strike, 5 Defend, 1 Zap (unique starter)

### Character-Specific Content
- **Relics:** 10 per character (20 total)
- **Starting Relics:** 1 unique per character
- **Synergies:** Cards that work with character mechanics

### Act 2 Content
- **Enemies:** 10 new types
- **Elites:** 3 new elite encounters
- **Bosses:** 3 new Act 2 bosses
- **Difficulty Scaling:** Appropriate for mid-game

## Implementation Order

### Week 1-2: The Silent
1. Character data structure
2. 25 core Silent cards (attacks, skills)
3. Poison mechanic implementation
4. Shiv generation system
5. Character select integration

### Week 3-4: The Silent (Complete)
1. Remaining 15-20 Silent cards (powers, rare cards)
2. 10 Silent-specific relics
3. Starting relic (Ring of the Snake)
4. Balance pass on Silent cards
5. Testing and polish

### Week 5-6: The Defect (Part 1)
1. Character data structure
2. Orb system implementation
3. 25 core Defect cards
4. Channel/Evoke mechanics
5. Focus scaling system

### Week 7-8: The Defect (Complete)
1. Remaining 15-20 Defect cards
2. 10 Defect-specific relics
3. Starting relic (Cracked Core)
4. Balance pass on Defect cards
5. Testing and polish

### Week 9-10: Act 2 Content
1. 10 new enemy types
2. 3 new elite encounters
3. 3 new Act 2 bosses
4. Act 2 map generation
5. Difficulty scaling

### Week 11-12: Integration & Polish
1. Character selection UI improvements
2. Tutorial/tooltips for new mechanics
3. Comprehensive balance pass
4. Playtesting (50+ runs per character)
5. Bug fixes and polish

## Technical Implementation

### New Systems Required
1. **Status Effect System:** Poison damage over time
2. **Orb System:** Channel, evoke, focus mechanics
3. **Card Generation:** Shiv generation during combat
4. **Act System:** Multi-act progression

### Data Structures
- Character definitions (JSON)
- Silent cards (JSON - 2 files)
- Defect cards (JSON - 2 files)
- Character-specific relics (JSON - 2 files)
- Act 2 enemies (JSON)
- Act 2 bosses (JSON)

## Success Metrics

### Content Goals
- [x] 2 new playable characters
- [x] 80-100 new cards total
- [x] 20 character-specific relics
- [x] 10 Act 2 enemies
- [x] 3 Act 2 bosses

### Quality Goals
- [x] Each character feels distinct
- [x] Mechanics are intuitive
- [x] Balanced across all 3 characters
- [x] 100+ hours of replayability per character

### Technical Goals
- [x] +1,500 LOC (target)
- [x] Zero technical debt
- [x] Production-grade code
- [x] Comprehensive documentation

## Estimated Timeline
**Duration:** 12 weeks  
**Target Completion:** Month 6  
**LOC Target:** +1,500

---

**Status:** Planning Complete  
**Ready to Begin:** Week 1 - The Silent Implementation
