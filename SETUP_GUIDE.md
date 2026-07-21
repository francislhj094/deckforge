# Installation & Setup Guide

## Step 1: Install Godot 4.6+

### Windows
1. Visit https://godotengine.org/download/
2. Download **Godot Engine - Standard version** (4.6 or later)
   - Note: .NET version is optional; standard version works fine for this project
3. Extract the ZIP file to `C:\Godot\` (or your preferred location)
4. Rename the executable to `godot.exe` for simplicity
5. Add to PATH (optional but recommended):
   - Open System Properties → Environment Variables
   - Edit PATH variable
   - Add `C:\Godot\` (or your installation path)
   - Restart terminal to apply changes

### Verify Installation
```bash
godot --version
# Should output: 4.6.stable.official or similar
```

---

## Step 2: Clone Slay The Robot Framework

### Using Git
```bash
cd d:/SteamGame
git clone https://github.com/DesirePathGames/Slay-The-Robot.git framework
```

### Alternative: Manual Download
1. Visit https://github.com/DesirePathGames/Slay-The-Robot
2. Click "Code" → "Download ZIP"
3. Extract to `d:\SteamGame\framework\`

### Verify Framework
```bash
ls d:/SteamGame/framework/
# Should show: README.md, project.godot, and source files
```

---

## Step 3: Create Your Game Project

### Option A: Using Godot Editor (Recommended)
1. Launch Godot
2. Click "New Project"
3. Set project path: `d:\SteamGame\game`
4. Set renderer: **Forward+** (best for 2D/3D hybrid if needed)
5. Click "Create & Edit"

### Option B: Command Line
```bash
mkdir -p d:/SteamGame/game
cd d:/SteamGame/game
godot --editor --quit
# Creates project.godot file
```

---

## Step 4: Set Up Project Structure

### Create Folder Structure
```bash
cd d:/SteamGame/game

# Core game directories
mkdir -p cards characters enemies relics events
mkdir -p art/cards art/characters art/enemies art/ui art/vfx
mkdir -p audio/sfx audio/music
mkdir -p scenes/combat scenes/map scenes/ui
mkdir -p scripts/core scripts/cards scripts/enemies
```

### Verify Structure
```bash
ls -R
```

Expected output:
```
./cards:
(empty for now)

./characters:
(empty for now)

./enemies:
(empty for now)

./art:
cards/  characters/  enemies/  ui/  vfx/

./audio:
sfx/  music/

./scenes:
combat/  map/  ui/
```

---

## Step 5: Integrate Slay The Robot Framework

### Copy Framework Files into Your Project
```bash
cd d:/SteamGame

# Copy core framework files (adjust paths based on framework structure)
cp -r framework/addons game/addons
cp -r framework/core game/core
cp -r framework/examples game/examples
```

### Enable Framework in Godot
1. Open your project in Godot Editor
2. Go to **Project** → **Project Settings** → **Plugins**
3. Find "Slay The Robot" and enable it
4. Restart Godot editor

---

## Step 6: Configure Project Settings

### Game Resolution
1. **Project** → **Project Settings** → **Display** → **Window**
2. Set **Viewport Width:** 1920
3. Set **Viewport Height:** 1080
4. Set **Mode:** Windowed (change to fullscreen later)
5. Enable **Resizable:** On

### Input Map (Controller Support)
1. **Project** → **Project Settings** → **Input Map**
2. Add actions:
   - `ui_select` → Enter, Space, Gamepad A
   - `ui_cancel` → Escape, Gamepad B
   - `ui_menu` → Tab, Gamepad Start
   - `card_play` → Left Click, Gamepad A
   - `card_discard` → Right Click, Gamepad X
   - `end_turn` → E, Gamepad Y

### Rendering Settings (Steam Deck Optimization)
1. **Project** → **Project Settings** → **Rendering**
2. **Renderer:** Forward+
3. **MSAA 2D:** 2x (balance quality/performance)
4. **VSync Mode:** Enabled

---

## Step 7: Create Initial Scenes

### Create Main Scene
1. In Godot Editor: **Scene** → **New Scene**
2. Add root node: **Node2D** (rename to "Main")
3. Save as `res://scenes/main.tscn`

### Create Combat Scene Template
1. **Scene** → **New Scene**
2. Add root node: **Node2D** (rename to "Combat")
3. Add children:
   - **CanvasLayer** (rename to "UI")
     - **MarginContainer** → **VBoxContainer** (for layout)
   - **Node2D** (rename to "Enemies")
   - **Node2D** (rename to "Player")
4. Save as `res://scenes/combat/combat.tscn`

### Create Card Scene Template
1. **Scene** → **New Scene**
2. Add root node: **Control** (rename to "Card")
3. Add children:
   - **Panel** (card background)
   - **VBoxContainer**:
     - **Label** (card name)
     - **TextureRect** (card art)
     - **RichTextLabel** (card description)
     - **Label** (energy cost)
4. Save as `res://scenes/ui/card.tscn`

---

## Step 8: Test Basic Setup

### Create Test Script
Create `res://scripts/core/game_manager.gd`:

```gdscript
extends Node

func _ready():
    print("Game Manager Initialized")
    print("Godot Version: " + Engine.get_version_info().string)
    print("Slay The Robot Framework: Loaded")

func _input(event):
    if event.is_action_pressed("ui_cancel"):
        print("ESC pressed - Game would pause here")
```

### Attach Script to Main Scene
1. Open `main.tscn`
2. Select root "Main" node
3. Attach script: `res://scripts/core/game_manager.gd`

### Run the Project
1. Press **F5** or click **Play** button
2. If prompted, select `main.tscn` as main scene
3. Console should print:
   ```
   Game Manager Initialized
   Godot Version: 4.6.stable.official
   Slay The Robot Framework: Loaded
   ```

---

## Step 9: Set Up Version Control (Git)

### Initialize Git Repository
```bash
cd d:/SteamGame/game
git init
```

### Create .gitignore
```bash
cat > .gitignore << 'EOF'
# Godot-specific
.import/
export.cfg
export_presets.cfg
.mono/
data_*/
mono_crash.*.json

# Godot 4+ cache
.godot/

# OS-specific
.DS_Store
Thumbs.db

# Builds
builds/
*.exe
*.pck
*.zip

# Temp files
*.tmp
*.log
*~
EOF
```

### Initial Commit
```bash
git add .
git commit -m "Initial project setup with Slay The Robot framework

- Added project structure (cards, characters, enemies, relics, scenes)
- Integrated Slay The Robot framework v2.0.0+
- Created basic scene templates (main, combat, card)
- Configured project settings for 1920x1080 with Steam Deck support
- Set up input map for keyboard + controller

Phase 1: Prototype (Month 1) - IN PROGRESS"
```

---

## Step 10: Install Development Tools (Optional but Recommended)

### Aseprite (Pixel Art)
- **Paid:** https://www.aseprite.org/ ($19.99)
- **Free alternative:** https://www.piskelapp.com/ (browser-based)

### Audacity (Audio Editing)
- **Free:** https://www.audacityteam.org/

### Tiled (Map Editor, if needed)
- **Free:** https://www.mapeditor.org/

---

## Troubleshooting

### Issue: "Godot not found" after installation
**Solution:** Restart terminal, or manually specify full path:
```bash
C:/Godot/godot.exe --version
```

### Issue: Framework plugin not appearing
**Solution:**
1. Verify framework files copied to `game/addons/`
2. Check `game/addons/slay_the_robot/plugin.cfg` exists
3. Restart Godot editor completely

### Issue: Project won't run
**Solution:**
1. Check console for errors
2. Verify main scene is set: **Project** → **Project Settings** → **Application** → **Run** → **Main Scene**
3. Try creating minimal test scene with just a Node2D

### Issue: Steam Deck performance concerns
**Solution (for later):**
1. Profile with Godot's built-in profiler
2. Reduce MSAA or disable if needed
3. Use texture compression
4. Limit particles/VFX

---

## What's Next?

You now have:
- ✅ Godot 4.6+ installed and configured
- ✅ Slay The Robot framework integrated
- ✅ Project structure created
- ✅ Basic scenes set up
- ✅ Version control initialized
- ✅ Test project running

**Next Steps:**
1. **Choose your game theme** (see GAME_DESIGN.md)
2. **Design 10 starter cards** for Character 1
3. **Create 2 basic enemy types**
4. **Implement core combat loop** using Slay The Robot's data-driven API
5. **Playtest the 5-minute loop**

**Continue to:** `CARD_DESIGN_TEMPLATE.md` (to be created) for card implementation guide.
