import Foundation

/// One run of the rolling coin, from its first state until it lies flat, worked out once and then read by the clock. Its
/// end is the coin's resting place, so everything before is measured back from there.
nonisolated struct CoinTrack: Sendable {
    /// Half the coin's thickness.
    static let half = 0.075
    /// The last of the way down is eased, so it comes to rest on the table and not a hair over it.
    private static let easing = 0.05

    /// Seconds until it lies flat.
    let takes: Double
    /// How far round the coin's own picture turns on the way.
    let turned: Double
    /// Each time the point it stands on has gone once round. That is what a finger under the table would feel.
    let ticks: [Tick]
    private let states: [RollingDisc.State]

    nonisolated struct Tick: Equatable, Sendable {
        let time: Double
        /// From 0 to 1, less as it lies down.
        let strength: Double
    }

    init(_ disc: RollingDisc, from start: RollingDisc.State, flatAt flat: Double) {
        states = disc.states(from: start, flatAt: flat)
        let end = states[states.count - 1]
        takes = Double(states.count - 1) / RollingDisc.kept
        turned = end.heading + end.rolled
        ticks = Self.ticks(in: states)
    }

    /// Rolls in from the left, past the screen's edge, curls round and lies down. The numbers are picked from thousands of
    /// runs, for one that starts far enough out and stays inside the empty space.
    static let arrival = CoinTrack(
        RollingDisc(leanDrag: 0.43, headingDrag: 2.157, spinDrag: 1.05),
        from: RollingDisc.State(lean: 1.504, headingSpeed: 1.045, spin: -9.743), flatAt: 0.02)

    /// How far it leans as it comes down from a toss.
    static let landingLean = 0.42
    /// Comes down on its edge and wobbles flat.
    static let landing: CoinTrack = {
        let disc = RollingDisc(leanDrag: 1, headingDrag: 5, spinDrag: 3)
        // A little slower than a coin that would keep going round at this lean.
        let speed = (4 * disc.gravity / sin(landingLean)).squareRoot() * 0.9
        return CoinTrack(
            disc, from: RollingDisc.State(lean: landingLean, headingSpeed: speed, spin: 0), flatAt: 0.012)
    }()

    /// `flat` is how the coin lies at the end.
    func pose(at time: Double, endingAs flat: CoinPose.Turn) -> CoinPose {
        let place = min(max(time * RollingDisc.kept, 0), Double(states.count - 1))
        let index = min(Int(place), states.count - 2)
        let part = place - Double(index)
        let from = states[index]
        let to = states[index + 1]
        func between(_ value: KeyPath<RollingDisc.State, Double>) -> Double {
            from[keyPath: value] + (to[keyPath: value] - from[keyPath: value]) * part
        }

        let lean = between(\.lean) * min(1, max(0, (takes - time) / Self.easing))
        let end = states[states.count - 1]
        let turn = CoinPose.Turn.round(between(\.heading))
            .after(.over(lean))
            .after(.round(between(\.rolled) - turned))
            .after(flat)
        return CoinPose(
            middle: CoinPose.Vector(
                x: between(\.x) - end.x, y: between(\.y) - end.y, z: sin(lean) + Self.half * cos(lean)),
            turn: turn)
    }

    /// The iPhone can't tap faster than this and still be felt as single taps.
    private static let apart = 0.07

    private static func ticks(in states: [RollingDisc.State]) -> [Tick] {
        var ticks: [Tick] = []
        var laps = 0.0
        for (index, state) in states.enumerated() {
            let lap = (state.heading / (2 * .pi)).rounded(.down)
            guard lap > laps else { continue }
            laps = lap
            let time = Double(index) / RollingDisc.kept
            guard time - (ticks.last?.time ?? -1) >= apart else { continue }
            ticks.append(Tick(time: time, strength: min(1, 0.15 + sin(state.lean) * 0.7)))
        }
        return ticks
    }
}
