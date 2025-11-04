import SpriteKit

class Treasure: SKSpriteNode {
    var gridX: Int
    var gridY: Int
    private var isRevealed = false

    init(gridX: Int, gridY: Int, size: CGSize) {
        self.gridX = gridX
        self.gridY = gridY

        super.init(texture: nil, color: .clear, size: size)

        self.name = "treasure"
        self.alpha = 0.0 // Hidden until sand is dug

        drawTreasure()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func drawTreasure() {
        // Treasure chest
        let chest = SKShapeNode(rectOf: CGSize(width: size.width * 0.7, height: size.height * 0.5), cornerRadius: 5)
        chest.fillColor = UIColor(red: 0.8, green: 0.6, blue: 0.2, alpha: 1.0)
        chest.strokeColor = UIColor(red: 0.6, green: 0.4, blue: 0.1, alpha: 1.0)
        chest.lineWidth = 3
        chest.position = CGPoint(x: 0, y: 0)
        addChild(chest)

        // Lock
        let lock = SKShapeNode(circleOfRadius: size.width * 0.12)
        lock.fillColor = .gray
        lock.strokeColor = .black
        lock.lineWidth = 2
        lock.position = CGPoint(x: 0, y: 0)
        addChild(lock)

        // Shine effect
        let shine = SKShapeNode(circleOfRadius: size.width * 0.15)
        shine.fillColor = .yellow
        shine.alpha = 0.3
        shine.position = CGPoint(x: 0, y: 0)
        shine.name = "shine"
        addChild(shine)

        // Pulsing animation for shine
        let pulse = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.5, duration: 0.8),
            SKAction.fadeAlpha(to: 0.2, duration: 0.8)
        ])
        shine.run(SKAction.repeatForever(pulse))
    }

    func reveal() {
        guard !isRevealed else { return }
        isRevealed = true

        // Fade in and scale up
        let reveal = SKAction.group([
            SKAction.fadeIn(withDuration: 0.5),
            SKAction.scale(to: 1.2, duration: 0.3),
            SKAction.sequence([
                SKAction.wait(forDuration: 0.3),
                SKAction.scale(to: 1.0, duration: 0.2)
            ])
        ])

        run(reveal)

        // Sparkle particles
        let sparkle = SKEmitterNode()
        sparkle.particleBirthRate = 30
        sparkle.particleLifetime = 1.0
        sparkle.particleColor = .yellow
        sparkle.particleColorBlendFactor = 1.0
        sparkle.particleScale = 0.2
        sparkle.particleScaleRange = 0.1
        sparkle.particleSpeed = 30
        sparkle.particleSpeedRange = 20
        sparkle.emissionAngle = 0
        sparkle.emissionAngleRange = CGFloat.pi * 2
        sparkle.position = CGPoint(x: 0, y: 0)
        addChild(sparkle)
    }

    func checkIfRevealed(grid: [[TileType]]) -> Bool {
        if grid[gridX][gridY] == .empty && !isRevealed {
            reveal()
            return true
        }
        return isRevealed
    }
}
