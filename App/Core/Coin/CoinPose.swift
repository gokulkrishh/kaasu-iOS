import Foundation

/// Where the coin is and how it is turned. Lengths are in its radius: x to the right, y away from you, z up from the
/// table. `front` is out of the side with the name, `right` and `up` lie along that side as it is read.
nonisolated struct CoinPose: Equatable, Sendable {
    nonisolated struct Vector: Equatable, Sendable {
        var x = 0.0
        var y = 0.0
        var z = 0.0
    }

    var middle: Vector
    var right: Vector
    var up: Vector
    var front: Vector

    init(middle: Vector, turn: Turn) {
        self.middle = middle
        right = turn.right
        up = turn.up
        front = turn.front
    }

    /// A turn in space: where the coin's own three directions point after it.
    nonisolated struct Turn: Equatable, Sendable {
        var right = Vector(x: 1)
        var up = Vector(y: 1)
        var front = Vector(z: 1)

        /// Towards you over its near edge, about the line from left to right.
        static func over(_ angle: Double) -> Turn {
            Turn(up: Vector(y: cos(angle), z: sin(angle)), front: Vector(y: -sin(angle), z: cos(angle)))
        }

        /// About the line straight up, to the left.
        static func round(_ angle: Double) -> Turn {
            Turn(right: Vector(x: cos(angle), y: sin(angle)), up: Vector(x: -sin(angle), y: cos(angle)))
        }

        /// `first`, and then this one.
        func after(_ first: Turn) -> Turn {
            Turn(right: turned(first.right), up: turned(first.up), front: turned(first.front))
        }

        private func turned(_ vector: Vector) -> Vector {
            Vector(
                x: right.x * vector.x + up.x * vector.y + front.x * vector.z,
                y: right.y * vector.x + up.y * vector.y + front.y * vector.z,
                z: right.z * vector.x + up.z * vector.y + front.z * vector.z)
        }
    }
}
