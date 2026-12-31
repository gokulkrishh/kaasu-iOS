import Foundation

/// A coin rolling on a table without slipping, as a thin disc: Newton's and Euler's equations about the point it stands
/// on, with a little drag so it settles. Lengths are in the coin's own radius, and times in seconds.
///
/// This is why it looks like a real one with nothing drawn by hand: as the coin lies down, the point it stands on has to
/// run round faster and faster, and then it is flat.
nonisolated struct RollingDisc: Sendable {
    /// How it stands and moves.
    nonisolated struct State: Sendable {
        /// Between its face and the table: a quarter turn is upright, 0 is flat.
        var lean: Double
        var leanSpeed = 0.0
        /// Which way it is heading, seen from above.
        var heading = 0.0
        var headingSpeed: Double
        /// How far it has rolled about its own middle.
        var rolled = 0.0
        /// The turning about its own axis, with the part of the heading's in it.
        var spin: Double
        /// Its middle, on the table.
        var x = 0.0
        var y = 0.0

        fileprivate func moved(by rate: State, times: Double) -> State {
            var next = self
            next.lean += rate.lean * times
            next.leanSpeed += rate.leanSpeed * times
            next.heading += rate.heading * times
            next.headingSpeed += rate.headingSpeed * times
            next.rolled += rate.rolled * times
            next.spin += rate.spin * times
            next.x += rate.x * times
            next.y += rate.y * times
            return next
        }
    }

    /// Gravity. Lower than a real coin's by its size, or it would all be over before it is seen.
    var gravity = 138.87
    /// What slows each of the three turnings.
    var leanDrag: Double
    var headingDrag: Double
    var spinDrag: Double

    /// A disc's resistance to turning: about a line across it, and about its axis.
    private static let across = 0.25
    private static let axis = 0.5

    private func rate(_ now: State) -> State {
        let sine = max(sin(now.lean), 1e-3)
        let cosine = cos(now.lean)
        let turning = now.headingSpeed
        let leaning =
            (-(Self.axis + 1) * turning * sine * now.spin + Self.across * turning * turning * sine * cosine
                - gravity * cosine) / (Self.across + 1)
        let heading =
            now.leanSpeed * (Self.axis * now.spin - Self.across * turning * cosine) / Self.across
            - turning * cosine * now.leanSpeed
        return State(
            lean: now.leanSpeed,
            leanSpeed: leaning - leanDrag * now.leanSpeed,
            heading: turning,
            headingSpeed: heading / sine - headingDrag * turning,
            rolled: now.spin - turning * cosine,
            spin: turning * sine * now.leanSpeed / (Self.axis + 1) - spinDrag * now.spin,
            x: -now.spin * cos(now.heading) + now.leanSpeed * sine * sin(now.heading),
            y: -now.spin * sin(now.heading) - now.leanSpeed * sine * cos(now.heading))
    }

    /// One step, by Runge and Kutta's fourth order rule.
    private func step(_ now: State, _ time: Double) -> State {
        let one = rate(now)
        let two = rate(now.moved(by: one, times: time / 2))
        let three = rate(now.moved(by: two, times: time / 2))
        let four = rate(now.moved(by: three, times: time))
        return
            now
            .moved(by: one, times: time / 6)
            .moved(by: two, times: time / 3)
            .moved(by: three, times: time / 3)
            .moved(by: four, times: time / 6)
    }

    /// States kept a second. A screen shows at most 120.
    static let kept = 240.0
    private static let steps = 10

    /// Every state until it is as good as flat, or until `limit` seconds.
    func states(from start: State, flatAt flat: Double, limit: Double = 4) -> [State] {
        var states = [start]
        var now = start
        while Double(states.count) < limit * Self.kept {
            for _ in 0..<Self.steps {
                now = step(now, 1 / Self.kept / Double(Self.steps))
                if now.lean < flat { return states + [now] }
            }
            states.append(now)
        }
        return states
    }
}
