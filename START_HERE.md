# First Steps Checklist

## Immediate Actions (Complete in Order)

### 🔴 Critical - Do First

- [ ] **Install Godot 4.6+**
  - Download from: https://godotengine.org/download/
  - Verify installation: `godot --version`
  - See: SETUP_GUIDE.md for detailed instructions

- [ ] **Clone Slay The Robot Framework**
  ```bash
  cd d:/SteamGame
  git clone https://github.com/DesirePathGames/Slay-The-Robot.git framework
  ```

- [ ] **Choose Your Game Theme**
  - Review theme options in GAME_DESIGN.md
  - Make decision (affects all subsequent work)
  - Write down your chosen theme: _________________

- [ ] **Name Your Game**
  - Based on chosen theme
  - Keep it memorable and searchable
  - Game name: _________________

---

### 🟡 Important - Do This Week

- [ ] **Create Godot Project**
  - Open Godot → New Project
  - Path: `d:\SteamGame\game`
  - See: SETUP_GUIDE.md Step 3

- [ ] **Set Up Project Structure**
  - Run folder creation commands from SETUP_GUIDE.md Step 4
  - Verify all directories exist

- [ ] **Integrate Framework**
  - Copy framework files to your project
  - Enable plugin in Godot
  - See: SETUP_GUIDE.md Step 5

- [ ] **Design 10 Starter Cards**
  - For your first character
  - 5x basic attack
  - 4x basic defend  
  - 1x unique starter card
  - Document in: cards/character1_cards.json (to be created)

- [ ] **Design 2 Enemy Types**
  - Enemy 1: Simple attacker (low HP, predictable)
  - Enemy 2: Defender (medium HP, alternates attack/block)
  - Document in: enemies/act1_enemies.json (to be created)

---

### 🟢 Nice to Have - Do This Month

- [ ] **Create Basic Combat Scene**
  - Follow SETUP_GUIDE.md Step 7
  - Implement card display
  - Implement energy counter
  - Implement HP bars

- [ ] **Implement Card Playing**
  - Click card → spend energy → apply effect
  - Use Slay The Robot's card API
  - Test with 1 attack card and 1 defend card

- [ ] **Implement Enemy AI**
  - Enemy displays intent
  - Enemy executes action on their turn
  - Test with 2 enemy types

- [ ] **Playtest 5-Minute Loop**
  - Can you draw cards?
  - Can you play cards?
  - Does damage work?
  - Does block work?
  - Can you defeat 1 enemy?
  - **Is it fun?** ← Most important question

---

## Quick Reference Commands

### Start Godot Editor
```bash
godot --editor d:/SteamGame/game/project.godot
```

### Run Game
```bash
godot --path d:/SteamGame/game
```

### Check Framework Documentation
```bash
cd d:/SteamGame/framework
cat README.md
```

---

## Decision Points (Answer These First)

### 1. What's your game theme?
**Options:** Cyberpunk Hacker | Alchemist | Mech Combat | Curse Breaker | Time Traveler | Custom

**Your choice:** _________________

**Why this theme?** _________________

---

### 2. What's your game name?
**Name:** _________________

**Tagline:** _________________

---

### 3. What's your visual style?
**Options:** Pixel art | Vector minimalism | Hand-drawn

**Your choice:** _________________

**Reasoning:** _________________

---

### 4. What's your weekly time commitment?
**Hours per week:** _____ hours

**Expected timeline:**
- 10 hours/week = ~18 months to launch
- 20 hours/week = ~12 months to launch
- 40 hours/week (full-time) = ~6-9 months to launch

---

### 5. Do you have any art/audio skills?
**Art skills:** [ ] None [ ] Basic [ ] Intermediate [ ] Professional

**Audio skills:** [ ] None [ ] Basic [ ] Intermediate [ ] Professional

**Plan:**
- If "None": Use placeholders initially, commission or hire later
- If "Basic+": Create your own assets
- Consider AI-generated art for prototyping (like Balatro's aesthetic)

---

## Success Milestones (Copy to Track Progress)

### Week 1
- [ ] Godot installed and running
- [ ] Framework cloned and integrated
- [ ] Theme chosen
- [ ] Game named
- [ ] Project structure created

### Week 2
- [ ] 10 cards designed (on paper or JSON)
- [ ] 2 enemies designed (on paper or JSON)
- [ ] Basic combat scene created in Godot

### Week 3-4
- [ ] Cards implemented and playable
- [ ] Enemy AI implemented
- [ ] Combat loop functional

### Month 2
- [ ] 5-minute loop is fun
- [ ] Playtested with 3-5 people
- [ ] Feedback incorporated

### Month 3
- [ ] 20 cards total for Character 1
- [ ] 5 enemy types
- [ ] 10-node map progression
- [ ] 15-minute playable loop
- **Phase 1 Complete** ✅

---

## Critical Reminders

### ⚠️ Don't Start Without These Decisions
1. **Theme choice** - affects every card, enemy, art asset
2. **Game name** - needed for project setup and Steam page
3. **Visual style** - determines art pipeline

### ⚠️ Focus on Core Loop First
- Don't add features
- Don't polish art
- Don't compose music
- **Just make the core combat fun**

### ⚠️ If You Get Stuck
1. Ask Claude Code for help (that's me!)
2. Check Slay The Robot framework examples
3. Review Godot documentation: https://docs.godotengine.org/
4. Join Godot Discord: https://discord.gg/godotengine

---

## Resources Bookmarks

### Essential Links
- **Godot Download:** https://godotengine.org/download/
- **Slay The Robot Framework:** https://github.com/DesirePathGames/Slay-The-Robot
- **Godot Docs:** https://docs.godotengine.org/en/stable/
- **GodotSteam Plugin:** https://github.com/GodotSteam/GodotSteam
- **Steamworks Docs:** https://partner.steamgames.com/doc/home

### Free Asset Sources
- **Art:** OpenGameArt.org, Itch.io, Kenney.nl
- **Audio:** Freesound.org, Incompetech.com, OpenGameArt.org
- **Fonts:** Google Fonts, FontSquirrel.com
- **Icons:** Game-icons.net, Flaticon.com

### Learning Resources
- **Godot Tutorials:** GDQuest.com, HeartBeast (YouTube)
- **Deck-Builder Design:** GDC Talks on Slay the Spire
- **Game Balance:** Extra Credits (YouTube)

---

## Current Project Status

**Phase:** Setup / Pre-Development

**Next Action:** Install Godot 4.6+ (see SETUP_GUIDE.md)

**Blockers:** None yet

**Last Updated:** 2026-07-20

---

## Notes Section (Your Thoughts)

### Theme Ideas:
_________________
_________________
_________________

### Unique Mechanics to Explore:
_________________
_________________
_________________

### Concerns/Questions:
_________________
_________________
_________________

---

**Remember:** Balatro was made by one person in ~2 years and sold 5 million copies. You have AI assistance (Claude Code) and a production-ready framework (Slay The Robot). You can do this.

**The hardest part is starting. You're already here. Now install Godot and choose your theme.**
