import SpriteKit

class Enemy: SKSpriteNode {
    var gridX: Int
    var gridY: Int
    var moveSpeed: TimeInterval = 0.25
    var thinkInterval: TimeInterval = 0.5
    private var lastThinkTime: TimeInterval = 0
    private var isMoving = false
    private var currentPath: [(Int, Int)] = []

    init(gridX: Int, gridY: Int, size: CGSize) {
        self.gridX = gridX
        self.gridY = gridY

        super.init(texture: nil, color: .red, size: size)

        self.name = "enemy"

        // Draw enemy character
        drawCharacter()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func drawCharacter() {
        // Body
        let body = SKShapeNode(rectOf: CGSize(width: size.width * 0.6, height: size.height * 0.5))
        body.fillColor = .red
        body.strokeColor = .darkGray
        body.lineWidth = 2
        body.position = CGPoint(x: 0, y: 0)
        addChild(body)

        // Head
        let head = SKShapeNode(circleOfRadius: size.width * 0.25)
        head.fillColor = UIColor(red: 0.3, green: 0.5, blue: 0.3, alpha: 1.0)
        head.strokeColor = .darkGray
        head.lineWidth = 2
        head.position = CGPoint(x: 0, y: size.height * 0.35)
        addChild(head)

        // Eyes (make it look menacing)
        let leftEye = SKShapeNode(circleOfRadius: size.width * 0.08)
        leftEye.fillColor = .yellow
        leftEye.position = CGPoint(x: -size.width * 0.1, y: size.height * 0.35)
        addChild(leftEye)

        let rightEye = SKShapeNode(circleOfRadius: size.width * 0.08)
        rightEye.fillColor = .yellow
        rightEye.position = CGPoint(x: size.width * 0.1, y: size.height * 0.35)
        addChild(rightEye)
    }

    func canThink(currentTime: TimeInterval) -> Bool {
        return !isMoving && currentTime - lastThinkTime >= thinkInterval
    }

    func think(currentTime: TimeInterval, playerPos: (Int, Int), treasurePos: (Int, Int), grid: [[TileType]]) -> (dx: Int, dy: Int)? {
        lastThinkTime = currentTime

        // Calculate distance to player and treasure
        let distToPlayer = abs(gridX - playerPos.0) + abs(gridY - playerPos.1)
        let distToTreasure = abs(gridX - treasurePos.0) + abs(gridY - treasurePos.1)

        var targetX = treasurePos.0
        var targetY = treasurePos.1

        // If player is close and closer to treasure, try to intercept
        if distToPlayer < 8 && distToPlayer < distToTreasure {
            // Chase player
            targetX = playerPos.0
            targetY = playerPos.1
        }

        // Simple pathfinding: move towards target
        var bestMove: (dx: Int, dy: Int)? = nil
        var bestScore = Int.max

        let moves = [(0, -1), (0, 1), (-1, 0), (1, 0)] // up, down, left, right

        for move in moves {
            let newX = gridX + move.0
            let newY = gridY + move.1

            // Check bounds
            if newX < 0 || newX >= grid.count || newY < 0 || newY >= grid[0].count {
                continue
            }

            // Can't move through bedrock
            if grid[newX][newY] == .bedrock {
                continue
            }

            // Calculate score (Manhattan distance to target)
            let score = abs(newX - targetX) + abs(newY - targetY)

            // Prefer empty tiles (no digging needed)
            let adjustedScore = grid[newX][newY] == .sand ? score + 2 : score

            if adjustedScore < bestScore {
                bestScore = adjustedScore
                bestMove = move
            }
        }

        return bestMove
    }

    func moveTo(gridX: Int, gridY: Int, worldPosition: CGPoint, completion: @escaping () -> Void) {
        guard !isMoving else { return }

        isMoving = true
        self.gridX = gridX
        self.gridY = gridY

        let moveAction = SKAction.move(to: worldPosition, duration: moveSpeed)
        moveAction.timingMode = .easeInEaseOut

        run(moveAction) {
            self.isMoving = false
            completion()
        }
    }
}
