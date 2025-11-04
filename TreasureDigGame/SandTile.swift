import SpriteKit

enum TileType {
    case sand
    case empty
    case bedrock // Indestructible border
}

class SandTile: SKSpriteNode {
    var gridX: Int
    var gridY: Int
    var tileType: TileType

    init(gridX: Int, gridY: Int, size: CGSize, type: TileType) {
        self.gridX = gridX
        self.gridY = gridY
        self.tileType = type

        super.init(texture: nil, color: .clear, size: size)

        updateAppearance()
        self.name = "tile_\(gridX)_\(gridY)"
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateAppearance() {
        switch tileType {
        case .sand:
            self.color = UIColor(red: 0.76, green: 0.70, blue: 0.50, alpha: 1.0)
            self.alpha = 1.0
        case .empty:
            self.color = UIColor(red: 0.2, green: 0.15, blue: 0.1, alpha: 1.0)
            self.alpha = 0.3
        case .bedrock:
            self.color = UIColor.darkGray
            self.alpha = 1.0
        }
    }

    func dig() -> Bool {
        if tileType == .sand {
            tileType = .empty
            updateAppearance()

            // Particle effect for digging
            let particles = SKEmitterNode()
            particles.particleTexture = SKTexture(imageNamed: "spark")
            particles.particleBirthRate = 50
            particles.particleLifetime = 0.5
            particles.particleColor = UIColor(red: 0.76, green: 0.70, blue: 0.50, alpha: 1.0)
            particles.particleColorBlendFactor = 1.0
            particles.particleScale = 0.1
            particles.particleScaleRange = 0.05
            particles.particleSpeed = 50
            particles.particleSpeedRange = 30
            particles.emissionAngle = 0
            particles.emissionAngleRange = CGFloat.pi * 2
            particles.position = CGPoint(x: size.width / 2, y: size.height / 2)

            addChild(particles)

            particles.run(SKAction.sequence([
                SKAction.wait(forDuration: 0.2),
                SKAction.removeFromParent()
            ]))

            return true
        }
        return false
    }
}
