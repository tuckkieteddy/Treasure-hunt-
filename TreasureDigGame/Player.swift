import SpriteKit

class Player: SKSpriteNode {
    var gridX: Int
    var gridY: Int
    var moveSpeed: TimeInterval = 0.15
    var digCooldown: TimeInterval = 0.1
    private var lastDigTime: TimeInterval = 0
    private var isMoving = false

    init(gridX: Int, gridY: Int, size: CGSize) {
        self.gridX = gridX
        self.gridY = gridY

        super.init(texture: nil, color: .blue, size: size)

        self.name = "player"

        // Draw a simple character
        drawCharacter()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func drawCharacter() {
        // Body
        let body = SKShapeNode(rectOf: CGSize(width: size.width * 0.6, height: size.height * 0.5))
        body.fillColor = .blue
        body.strokeColor = .darkGray
        body.lineWidth = 2
        body.position = CGPoint(x: 0, y: 0)
        addChild(body)

        // Head
        let head = SKShapeNode(circleOfRadius: size.width * 0.25)
        head.fillColor = UIColor(red: 1.0, green: 0.8, blue: 0.6, alpha: 1.0)
        head.strokeColor = .darkGray
        head.lineWidth = 2
        head.position = CGPoint(x: 0, y: size.height * 0.35)
        addChild(head)

        // Tool (shovel)
        let shovel = SKShapeNode(rectOf: CGSize(width: size.width * 0.15, height: size.height * 0.5))
        shovel.fillColor = .brown
        shovel.strokeColor = .darkGray
        shovel.lineWidth = 1
        shovel.position = CGPoint(x: size.width * 0.4, y: -size.height * 0.1)
        shovel.zRotation = CGFloat.pi / 6
        shovel.name = "shovel"
        addChild(shovel)
    }

    func canMove() -> Bool {
        return !isMoving
    }

    func moveTo(gridX: Int, gridY: Int, worldPosition: CGPoint, completion: @escaping () -> Void) {
        guard !isMoving else { return }

        isMoving = true
        self.gridX = gridX
        self.gridY = gridY

        let moveAction = SKAction.move(to: worldPosition, duration: moveSpeed)
        moveAction.timingMode = .easeInEaseOut

        // Animate shovel during movement
        if let shovel = childNode(withName: "shovel") {
            let swing = SKAction.sequence([
                SKAction.rotate(toAngle: -CGFloat.pi / 6, duration: moveSpeed / 2),
                SKAction.rotate(toAngle: CGFloat.pi / 6, duration: moveSpeed / 2)
            ])
            shovel.run(swing)
        }

        run(moveAction) {
            self.isMoving = false
            completion()
        }
    }

    func canDig(currentTime: TimeInterval) -> Bool {
        return currentTime - lastDigTime >= digCooldown
    }

    func performDig(currentTime: TimeInterval) {
        lastDigTime = currentTime

        // Dig animation
        if let shovel = childNode(withName: "shovel") {
            let digAction = SKAction.sequence([
                SKAction.rotate(toAngle: CGFloat.pi / 3, duration: 0.05),
                SKAction.rotate(toAngle: CGFloat.pi / 6, duration: 0.05)
            ])
            shovel.run(digAction)
        }

        // Scale pulse
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.1, duration: 0.05),
            SKAction.scale(to: 1.0, duration: 0.05)
        ])
        run(pulse)
    }
}
