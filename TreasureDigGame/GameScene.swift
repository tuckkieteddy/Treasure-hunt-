import SpriteKit

class GameScene: SKScene {
    // Grid settings
    let gridWidth = 16
    let gridHeight = 12
    var tileSize: CGFloat = 50

    // Game objects
    var grid: [[TileType]] = []
    var tiles: [[SandTile]] = []
    var player: Player?
    var enemies: [Enemy] = []
    var treasure: Treasure?

    // UI
    var scoreLabel: SKLabelNode?
    var movesLabel: SKLabelNode?
    var gameOverLabel: SKLabelNode?
    var restartButton: SKLabelNode?

    // Game state
    var score = 0
    var moves = 0
    var gameOver = false
    var gameWon = false

    // Touch handling
    var touchStartLocation: CGPoint?
    var swipeThreshold: CGFloat = 20

    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.15, green: 0.1, blue: 0.05, alpha: 1.0)

        // Calculate tile size based on screen
        tileSize = min(size.width / CGFloat(gridWidth), size.height / CGFloat(gridHeight)) * 0.95

        setupGame()
        setupUI()
    }

    func setupGame() {
        // Initialize grid
        grid = Array(repeating: Array(repeating: .empty, count: gridHeight), count: gridWidth)
        tiles = []

        // Create grid with borders
        for x in 0..<gridWidth {
            var tileRow: [SandTile] = []
            for y in 0..<gridHeight {
                // Create borders with bedrock
                if x == 0 || x == gridWidth - 1 || y == 0 || y == gridHeight - 1 {
                    grid[x][y] = .bedrock
                } else {
                    grid[x][y] = .sand
                }

                let tile = SandTile(gridX: x, gridY: y,
                                   size: CGSize(width: tileSize, height: tileSize),
                                   type: grid[x][y])

                let worldPos = gridToWorld(x: x, y: y)
                tile.position = worldPos
                addChild(tile)
                tileRow.append(tile)
            }
            tiles.append(tileRow)
        }

        // Create starting area for player (top-left)
        for x in 1...3 {
            for y in (gridHeight - 4)..<(gridHeight - 1) {
                grid[x][y] = .empty
                tiles[x][y].tileType = .empty
                tiles[x][y].updateAppearance()
            }
        }

        // Place player
        let playerStartX = 2
        let playerStartY = gridHeight - 2
        let playerSize = CGSize(width: tileSize * 0.8, height: tileSize * 0.8)
        player = Player(gridX: playerStartX, gridY: playerStartY, size: playerSize)
        player?.position = gridToWorld(x: playerStartX, y: playerStartY)
        player?.zPosition = 10
        addChild(player!)

        // Place treasure (bottom area, buried)
        let treasureX = Int.random(in: (gridWidth/2 - 2)...(gridWidth/2 + 2))
        let treasureY = Int.random(in: 2...4)
        let treasureSize = CGSize(width: tileSize * 0.7, height: tileSize * 0.7)
        treasure = Treasure(gridX: treasureX, gridY: treasureY, size: treasureSize)
        treasure?.position = gridToWorld(x: treasureX, y: treasureY)
        treasure?.zPosition = 5
        addChild(treasure!)

        // Place enemies (spread around)
        let numEnemies = 3
        let enemySize = CGSize(width: tileSize * 0.8, height: tileSize * 0.8)

        for i in 0..<numEnemies {
            let startX = gridWidth - 3
            let startY = (gridHeight - 2) - (i * 3)

            // Clear starting area for enemy
            for x in (gridWidth - 4)..<(gridWidth - 1) {
                for dy in -1...1 {
                    let y = startY + dy
                    if y > 0 && y < gridHeight - 1 {
                        grid[x][y] = .empty
                        tiles[x][y].tileType = .empty
                        tiles[x][y].updateAppearance()
                    }
                }
            }

            let enemy = Enemy(gridX: startX, gridY: startY, size: enemySize)
            enemy.position = gridToWorld(x: startX, y: startY)
            enemy.zPosition = 10
            addChild(enemy)
            enemies.append(enemy)
        }
    }

    func setupUI() {
        // Score label
        scoreLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        scoreLabel?.text = "Score: 0"
        scoreLabel?.fontSize = 24
        scoreLabel?.fontColor = .white
        scoreLabel?.position = CGPoint(x: 80, y: size.height - 40)
        scoreLabel?.zPosition = 100
        scoreLabel?.horizontalAlignmentMode = .left
        addChild(scoreLabel!)

        // Moves label
        movesLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        movesLabel?.text = "Moves: 0"
        movesLabel?.fontSize = 24
        movesLabel?.fontColor = .white
        movesLabel?.position = CGPoint(x: size.width - 120, y: size.height - 40)
        movesLabel?.zPosition = 100
        movesLabel?.horizontalAlignmentMode = .right
        addChild(movesLabel!)

        // Controls hint
        let hintLabel = SKLabelNode(fontNamed: "Helvetica")
        hintLabel.text = "Swipe to move and dig • Find the treasure!"
        hintLabel.fontSize = 16
        hintLabel.fontColor = UIColor(white: 1.0, alpha: 0.7)
        hintLabel.position = CGPoint(x: size.width / 2, y: 20)
        hintLabel.zPosition = 100
        addChild(hintLabel)
    }

    func gridToWorld(x: Int, y: Int) -> CGPoint {
        let offsetX = (size.width - CGFloat(gridWidth) * tileSize) / 2
        let offsetY = (size.height - CGFloat(gridHeight) * tileSize) / 2

        return CGPoint(
            x: offsetX + CGFloat(x) * tileSize + tileSize / 2,
            y: offsetY + CGFloat(y) * tileSize + tileSize / 2
        )
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        // Check for restart button
        if gameOver, let button = restartButton, button.contains(location) {
            restartGame()
            return
        }

        touchStartLocation = location
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first,
              let startLocation = touchStartLocation,
              let player = player,
              !gameOver,
              player.canMove() else { return }

        let endLocation = touch.location(in: self)
        let dx = endLocation.x - startLocation.x
        let dy = endLocation.y - startLocation.y

        // Check if this is a swipe
        let distance = sqrt(dx * dx + dy * dy)
        if distance < swipeThreshold {
            return
        }

        // Determine direction
        var moveX = 0
        var moveY = 0

        if abs(dx) > abs(dy) {
            moveX = dx > 0 ? 1 : -1
        } else {
            moveY = dy > 0 ? 1 : -1
        }

        tryPlayerMove(dx: moveX, dy: moveY)
    }

    func tryPlayerMove(dx: Int, dy: Int) {
        guard let player = player else { return }

        let newX = player.gridX + dx
        let newY = player.gridY + dy

        // Check bounds
        if newX < 0 || newX >= gridWidth || newY < 0 || newY >= gridHeight {
            return
        }

        // Can't move through bedrock
        if grid[newX][newY] == .bedrock {
            return
        }

        // Check if there's sand to dig
        if grid[newX][newY] == .sand {
            // Dig the sand
            tiles[newX][newY].dig()
            grid[newX][newY] = .empty
            score += 1
            player.performDig(currentTime: currentTime)
        }

        // Move player
        moves += 1
        player.moveTo(gridX: newX, gridY: newY, worldPosition: gridToWorld(x: newX, y: newY)) {
            self.checkWinCondition()
        }

        updateUI()
    }

    var currentTime: TimeInterval = 0

    override func update(_ currentTime: TimeInterval) {
        self.currentTime = currentTime

        guard !gameOver else { return }

        // Update enemies
        for enemy in enemies {
            if enemy.canThink(currentTime: currentTime),
               let player = player,
               let treasure = treasure {

                if let move = enemy.think(
                    currentTime: currentTime,
                    playerPos: (player.gridX, player.gridY),
                    treasurePos: (treasure.gridX, treasure.gridY),
                    grid: grid
                ) {
                    let newX = enemy.gridX + move.dx
                    let newY = enemy.gridY + move.dy

                    // Dig if needed
                    if grid[newX][newY] == .sand {
                        tiles[newX][newY].dig()
                        grid[newX][newY] = .empty
                    }

                    // Move enemy
                    enemy.moveTo(gridX: newX, gridY: newY, worldPosition: gridToWorld(x: newX, y: newY)) {
                        self.checkLoseCondition()
                    }
                }
            }
        }

        // Check if treasure is revealed
        if let treasure = treasure {
            _ = treasure.checkIfRevealed(grid: grid)
        }
    }

    func checkWinCondition() {
        guard let player = player, let treasure = treasure else { return }

        if player.gridX == treasure.gridX && player.gridY == treasure.gridY {
            gameWon = true
            gameOver = true
            showGameOver(won: true)
        }
    }

    func checkLoseCondition() {
        guard let player = player, let treasure = treasure else { return }

        // Check if any enemy reached the treasure
        for enemy in enemies {
            if enemy.gridX == treasure.gridX && enemy.gridY == treasure.gridY {
                gameOver = true
                showGameOver(won: false)
                return
            }

            // Check if enemy caught the player
            if enemy.gridX == player.gridX && enemy.gridY == player.gridY {
                gameOver = true
                showGameOver(won: false)
                return
            }
        }
    }

    func showGameOver(won: Bool) {
        // Dim background
        let overlay = SKSpriteNode(color: UIColor(white: 0, alpha: 0.7), size: size)
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        overlay.zPosition = 200
        addChild(overlay)

        // Game over label
        gameOverLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        gameOverLabel?.text = won ? "YOU WIN!" : "GAME OVER!"
        gameOverLabel?.fontSize = 48
        gameOverLabel?.fontColor = won ? .green : .red
        gameOverLabel?.position = CGPoint(x: size.width / 2, y: size.height / 2 + 50)
        gameOverLabel?.zPosition = 201
        addChild(gameOverLabel!)

        // Result message
        let resultLabel = SKLabelNode(fontNamed: "Helvetica")
        resultLabel.text = won ? "You found the treasure!" : "Better luck next time!"
        resultLabel.fontSize = 24
        resultLabel.fontColor = .white
        resultLabel.position = CGPoint(x: size.width / 2, y: size.height / 2)
        resultLabel.zPosition = 201
        addChild(resultLabel)

        // Stats
        let statsLabel = SKLabelNode(fontNamed: "Helvetica")
        statsLabel.text = "Score: \(score) • Moves: \(moves)"
        statsLabel.fontSize = 20
        statsLabel.fontColor = .white
        statsLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 - 40)
        statsLabel.zPosition = 201
        addChild(statsLabel)

        // Restart button
        restartButton = SKLabelNode(fontNamed: "Helvetica-Bold")
        restartButton?.text = "TAP TO RESTART"
        restartButton?.fontSize = 28
        restartButton?.fontColor = .yellow
        restartButton?.position = CGPoint(x: size.width / 2, y: size.height / 2 - 100)
        restartButton?.zPosition = 201
        addChild(restartButton!)

        // Pulsing animation
        let pulse = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.5, duration: 0.5),
            SKAction.fadeAlpha(to: 1.0, duration: 0.5)
        ])
        restartButton?.run(SKAction.repeatForever(pulse))

        // Confetti if won
        if won {
            createConfetti()
        }
    }

    func createConfetti() {
        for _ in 0..<20 {
            let confetti = SKShapeNode(circleOfRadius: 5)
            confetti.fillColor = [.yellow, .green, .blue, .red, .purple].randomElement()!
            confetti.position = CGPoint(x: size.width / 2, y: size.height)
            confetti.zPosition = 205

            let randomX = CGFloat.random(in: -200...200)
            let fall = SKAction.moveBy(x: randomX, y: -size.height - 100, duration: 2.0)
            let rotate = SKAction.rotate(byAngle: CGFloat.pi * 4, duration: 2.0)
            let group = SKAction.group([fall, rotate])

            addChild(confetti)
            confetti.run(SKAction.sequence([group, SKAction.removeFromParent()]))
        }
    }

    func restartGame() {
        // Remove all children
        removeAllChildren()

        // Reset game state
        gameOver = false
        gameWon = false
        score = 0
        moves = 0
        enemies.removeAll()
        tiles.removeAll()
        grid.removeAll()

        // Setup again
        setupGame()
        setupUI()
    }

    func updateUI() {
        scoreLabel?.text = "Score: \(score)"
        movesLabel?.text = "Moves: \(moves)"
    }
}
