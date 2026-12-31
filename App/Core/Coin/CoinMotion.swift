import Foundation

/// What the coin on an empty card's page does (owner, 31 Dec 2026): it rolls in once and lies down, and a tap tosses it.
/// It goes by the clock, so any moment can be asked for and tested. Times are in seconds, on whatever clock the caller has.
nonisolated struct CoinMotion: Equatable, Sendable {
    /// Up and down again.
    static let toss = 0.68
    /// How high its middle goes, in its radius, where there is room.
    static let height = 2.1
    /// It rests turned a little, as a coin that rolled there would.
    private static let resting = CoinPose.Turn.round(0.14)

    private nonisolated struct Toss: Equatable, Sendable {
        let start: Double
        let halfTurns: Int
        let height: Double
        let from: CoinPose.Turn
        let to: CoinPose.Turn
    }

    private var arrival: Double?
    private var tossed: Toss?
    /// How it lies, once it does.
    private var lies = Self.resting

    /// It is on the page, or on its way.
    var hasArrived: Bool { arrival != nil }

    /// When it lies still. Nil before it has come.
    var ends: Double? {
        if let tossed { return tossed.start + Self.toss + CoinTrack.landing.takes }
        return arrival.map { $0 + CoinTrack.arrival.takes }
    }

    mutating func arrive(at time: Double) {
        guard arrival == nil else { return }
        arrival = time
    }

    /// There from the start, for Reduce Motion.
    mutating func lieThere() { arrive(at: -.infinity) }

    /// Tosses a coin that lies still, over itself `halfTurns` times: an odd number shows its other side. False while it is
    /// moving, or not there.
    @discardableResult
    mutating func toss(at time: Double, halfTurns: Int, height: Double = Self.height) -> Bool {
        guard let ends, time >= ends else { return false }
        let from = lies
        lies = CoinPose.Turn.over(Double(halfTurns) * .pi).after(from)
        tossed = Toss(start: time, halfTurns: halfTurns, height: height, from: from, to: lies)
        return true
    }

    /// The other side at once, for Reduce Motion.
    mutating func turnOver() {
        guard hasArrived else { return }
        lies = CoinPose.Turn.over(.pi).after(lies)
        tossed = nil
        arrival = -.infinity
    }

    /// Nil before it has come.
    func pose(at time: Double) -> CoinPose? {
        guard let arrival, time >= arrival else { return nil }
        guard let tossed else { return CoinTrack.arrival.pose(at: time - arrival, endingAs: lies) }
        let part = (time - tossed.start) / Self.toss
        let landing = CoinTrack.landing
        guard part < 1 else { return landing.pose(at: time - tossed.start - Self.toss, endingAs: tossed.to) }

        // In the air: over and over, up and down, to just how and where the landing starts.
        let down = landing.pose(at: 0, endingAs: tossed.to).middle
        let isOver = !tossed.halfTurns.isMultiple(of: 2)
        let over = part * (Double(tossed.halfTurns) * .pi + CoinTrack.landingLean)
        let round = (isOver ? 1 : -1) * landing.turned * part
        let rise = CoinTrack.half + (down.z - CoinTrack.half) * part + 4 * tossed.height * part * (1 - part)
        return CoinPose(
            middle: CoinPose.Vector(x: down.x * part, y: down.y * part, z: rise),
            turn: .over(over).after(.round(round)).after(tossed.from))
    }

    /// The taps the hand has felt by then, and how strong the last one was. The coin's landing is one, and so is each time
    /// round as it wobbles.
    func felt(by time: Double) -> (count: Int, strength: Double) {
        guard let arrival else { return (0, 0) }
        let track = tossed == nil ? CoinTrack.arrival : .landing
        let start = tossed.map { $0.start + Self.toss } ?? arrival
        let ticks = track.ticks.prefix { start + $0.time <= time }
        guard tossed != nil, time >= start else { return (ticks.count, ticks.last?.strength ?? 0) }
        return (ticks.count + 1, ticks.last?.strength ?? 0.7)
    }
}
