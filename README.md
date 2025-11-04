# Treasure Dig Game 🏖️💎

An exciting iOS offline game where you dig through sand to find hidden treasure while competing against AI enemies!

## Game Description

**Treasure Dig** is a fast-paced action puzzle game where:
- **Your Mission**: Find the buried treasure by digging through layers of sand
- **The Challenge**: Enemy diggers are also searching for the treasure and will try to stop you
- **The Strategy**: Plan your path carefully - every move counts!

## Features

✨ **Engaging Gameplay**
- Grid-based digging mechanics
- Swipe controls for intuitive movement
- Real-time enemy AI that digs and chases

🎮 **Game Elements**
- **Player (Blue)**: Your character with a trusty shovel
- **Enemies (Red)**: 3 AI opponents that dig and hunt
- **Treasure (Gold Chest)**: Hidden beneath the sand
- **Sand Tiles**: Dig through to create paths
- **Bedrock Walls**: Indestructible boundaries

🏆 **Win Conditions**
- **Victory**: Reach the treasure before enemies
- **Defeat**: Enemy reaches treasure first or catches you

📊 **Scoring System**
- Earn points for each sand tile you dig
- Track your moves to improve efficiency
- Compete against yourself for better scores

## How to Play

1. **Movement**: Swipe in any direction (up, down, left, right) to move
2. **Digging**: Automatically dig sand when you move into it
3. **Strategy**:
   - Watch enemy positions
   - Plan the shortest path to treasure
   - Create pathways efficiently
4. **Restart**: Tap "TAP TO RESTART" after game over

## Technical Details

- **Platform**: iOS 14.0+
- **Framework**: SpriteKit (2D game engine)
- **Language**: Swift 5.0
- **Orientation**: Landscape only
- **Mode**: Offline single-player

## Project Structure

```
TreasureDigGame/
├── AppDelegate.swift          # App lifecycle
├── GameViewController.swift   # Main view controller
├── GameScene.swift           # Core game logic
├── Player.swift              # Player character
├── Enemy.swift               # AI enemy behavior
├── SandTile.swift           # Grid tile system
├── Treasure.swift           # Treasure object
├── Info.plist               # App configuration
└── Base.lproj/
    ├── Main.storyboard      # Main interface
    └── LaunchScreen.storyboard  # Launch screen
```

## Installation

### Requirements
- Xcode 13.0 or later
- iOS Simulator or physical iOS device
- macOS for development

### Steps
1. Clone this repository
2. Open `TreasureDigGame.xcodeproj` in Xcode
3. Select your target device/simulator
4. Press `Cmd + R` to build and run

## Game Mechanics

### Player
- **Speed**: Fast movement (0.15s per tile)
- **Abilities**: Dig sand, move through empty spaces
- **Controls**: Swipe gestures

### Enemies
- **Count**: 3 AI opponents
- **Behavior**:
  - Pathfinding toward treasure
  - Chase player when nearby
  - Autonomous digging
- **Speed**: Moderate (0.25s per tile)
- **Strategy**: Mix of treasure-seeking and player-hunting

### Grid System
- **Size**: 16x12 tiles
- **Tile Types**:
  - Sand (tan): Diggable
  - Empty (dark): Open path
  - Bedrock (gray): Walls

## Future Enhancements

Potential features for future versions:
- Multiple difficulty levels
- Power-ups and special items
- More enemy types with unique behaviors
- Level progression system
- Sound effects and music
- Haptic feedback
- Achievements and leaderboards
- Different treasure types
- Environmental hazards
- Multiplayer mode

## License

This project is open source and available for educational purposes.

## Credits

Created with SpriteKit and Swift for iOS.

---

**Ready to dig?** Open the project in Xcode and start your treasure hunt! 💎⛏️