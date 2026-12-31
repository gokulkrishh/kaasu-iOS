import Foundation
import Testing

@testable import Kaasu

/// The coin that rolls in on the page of a card with no spending.
struct CoinTests {
    private static func size(_ vector: CoinPose.Vector) -> Double {
        (vector.x * vector.x + vector.y * vector.y + vector.z * vector.z).squareRoot()
    }

    private static func far(_ one: CoinPose.Vector, _ other: CoinPose.Vector) -> Double {
        size(CoinPose.Vector(x: one.x - other.x, y: one.y - other.y, z: one.z - other.z))
    }

    private static func arrived() -> CoinMotion {
        var coin = CoinMotion()
        coin.arrive(at: 0)
        return coin
    }

    /// It begins past the left edge of the widest iPhone (440 points, with the coin's radius 50) and ends in the middle.
    @Test func itRollsInFromPastTheEdge() throws {
        let coin = Self.arrived()
        let start = try #require(coin.pose(at: 0))
        #expect(start.middle.x * 50 < -220 - 30)
        let end = try #require(coin.pose(at: .greatestFiniteMagnitude))
        #expect(abs(end.middle.x) < 1e-9 && abs(end.middle.y) < 1e-9)
    }

    /// At rest it lies flat on the table with its name up, and as good as straight.
    @Test func itRestsWithItsNameUp() throws {
        let coin = Self.arrived()
        let ends = try #require(coin.ends)
        #expect(ends > 2 && ends < 3.2)
        let end = try #require(coin.pose(at: ends))
        #expect(end.front.z > 0.9999)
        #expect(end.right.x > 0.98)
        #expect(abs(end.middle.z - CoinTrack.half) < 1e-6)
    }

    /// It stays in the empty space: never far to the right, and never down over the words.
    @Test func itStaysInTheSpace() throws {
        let coin = Self.arrived()
        for step in 0...300 {
            let pose = try #require(coin.pose(at: Double(step) / 100))
            #expect(pose.middle.x < 1)
            #expect(pose.middle.y > -0.75 && pose.middle.y < 1.6)
            #expect(pose.middle.z >= CoinTrack.half - 1e-9 && pose.middle.z < 1.1)
        }
    }

    /// Rolling without slipping: the point it stands on doesn't slide. Measured half way
    /// between two kept states, where the straight line between them goes the way the coin does.
    @Test func itDoesNotSlip() throws {
        let track = CoinTrack.arrival
        let step = 1e-4
        for state in stride(from: 24, to: 528, by: 12) {
            let time = (Double(state) + 0.5) / RollingDisc.kept
            let now = track.pose(at: time, endingAs: CoinPose.Turn())
            let next = track.pose(at: time + step, endingAs: CoinPose.Turn())
            // The lowest point of the thin disc, as a place on the coin.
            let flat = (now.front.x * now.front.x + now.front.y * now.front.y).squareRoot()
            let down = CoinPose.Vector(
                x: now.front.x * now.front.z / flat, y: now.front.y * now.front.z / flat, z: -flat)
            func along(_ way: CoinPose.Vector) -> Double { down.x * way.x + down.y * way.y + down.z * way.z }
            let right = along(now.right)
            let up = along(now.up)
            func place(_ pose: CoinPose) -> CoinPose.Vector {
                CoinPose.Vector(
                    x: pose.middle.x + pose.right.x * right + pose.up.x * up,
                    y: pose.middle.y + pose.right.y * right + pose.up.y * up)
            }
            let slides = Self.far(place(now), place(next)) / step
            let goes = Self.far(now.middle, next.middle) / step
            #expect(slides < 0.05 * max(goes, 1), "slides at \(slides) of \(goes) after \(time) s")
        }
    }

    /// The three directions stay square to each other, so the coin is never squashed.
    @Test func itKeepsItsShape() throws {
        var coin = Self.arrived()
        let toss1 = coin.toss(at: 10, halfTurns: 5)
        #expect(toss1)
        for step in 0...200 {
            let pose = try #require(coin.pose(at: 10 + Double(step) / 100))
            #expect(abs(Self.size(pose.right) - 1) < 1e-9)
            #expect(abs(Self.size(pose.front) - 1) < 1e-9)
            let across = pose.right.x * pose.front.x + pose.right.y * pose.front.y + pose.right.z * pose.front.z
            #expect(abs(across) < 1e-9)
        }
    }

    /// Nothing jumps where one part of the movement hands over to the next.
    @Test(arguments: [3, 4, 5, 6]) func aTossJoinsUp(halfTurns: Int) throws {
        var coin = Self.arrived()
        let before = try #require(coin.pose(at: 9.9999))
        let toss2 = coin.toss(at: 10, halfTurns: halfTurns)
        #expect(toss2)
        let after = try #require(coin.pose(at: 10))
        #expect(Self.far(before.middle, after.middle) < 1e-6)
        #expect(Self.far(before.right, after.right) < 1e-6)

        let lands = 10 + CoinMotion.toss
        let air = try #require(coin.pose(at: lands - 1e-7))
        let ground = try #require(coin.pose(at: lands + 1e-7))
        #expect(Self.far(air.middle, ground.middle) < 1e-4)
        #expect(Self.far(air.right, ground.right) < 1e-4)
        #expect(Self.far(air.front, ground.front) < 1e-4)
    }

    /// An odd number of half turns shows the other side, and an even one the same.
    @Test func aTossShowsASide() throws {
        var coin = Self.arrived()
        let toss3 = coin.toss(at: 10, halfTurns: 5)
        #expect(toss3)
        let back = try #require(coin.pose(at: 20))
        #expect(back.front.z < -0.9999)
        // The picture on the back is struck upside down to the front, so this is the vel upright: tip away from you.
        #expect(back.up.y < -0.98 && back.right.x > 0.98)
        let toss4 = coin.toss(at: 20, halfTurns: 6)
        #expect(toss4)
        #expect(try #require(coin.pose(at: 30)).front.z < -0.9999)
        let toss5 = coin.toss(at: 30, halfTurns: 5)
        #expect(toss5)
        #expect(try #require(coin.pose(at: 40)).front.z > 0.9999)
        #expect(try #require(coin.pose(at: 40)).right.x > 0.98)
    }

    /// A tap while it moves, or before it has come, does nothing.
    @Test func aMovingCoinIsLeftAlone() throws {
        var coin = CoinMotion()
        let toss6 = coin.toss(at: 1, halfTurns: 5)
        #expect(!toss6)
        #expect(coin.pose(at: 1) == nil)
        coin.arrive(at: 1)
        #expect(coin.pose(at: 0.5) == nil)
        let toss7 = coin.toss(at: 2, halfTurns: 5)
        #expect(!toss7)
        let toss8 = coin.toss(at: 5, halfTurns: 5)
        #expect(toss8)
        let toss9 = coin.toss(at: 5.5, halfTurns: 5)
        #expect(!toss9)
    }

    /// It comes once, however often the page asks.
    @Test func itComesOnce() {
        var coin = Self.arrived()
        let ends = coin.ends
        coin.arrive(at: 50)
        #expect(coin.ends == ends)
    }

    /// With Reduce Motion it lies there from the start, and a tap shows the other side at once.
    @Test func reduceMotionHasNoMovement() throws {
        var coin = CoinMotion()
        coin.lieThere()
        let first = try #require(coin.pose(at: 0))
        #expect(first.front.z > 0.9999 && abs(first.middle.x) < 1e-9)
        #expect(first == coin.pose(at: 5))
        coin.turnOver()
        #expect(try #require(coin.pose(at: 0)).front.z < -0.9999)
        #expect(coin.felt(by: 100).count == coin.felt(by: 0).count)
    }

    /// The taps get fainter as it lies down, and are far enough apart to be felt one by one.
    @Test func theTapsFade() throws {
        for track in [CoinTrack.arrival, .landing] {
            #expect(track.ticks.count >= 4)
            for (one, next) in zip(track.ticks, track.ticks.dropFirst()) {
                #expect(next.time - one.time >= 0.069)
            }
            let first = try #require(track.ticks.first)
            let last = try #require(track.ticks.last)
            #expect(last.strength < first.strength && last.strength > 0)
        }
        var coin = Self.arrived()
        #expect(coin.felt(by: 0).count == 0)
        #expect(coin.felt(by: 9).count == CoinTrack.arrival.ticks.count)
        coin.toss(at: 10, halfTurns: 5)
        #expect(coin.felt(by: 10.1).count == 0)
        #expect(coin.felt(by: 10 + CoinMotion.toss).count == 1)
    }

    /// On the owner's iPhone the coin and the words stand where the film had them; on the small one they fit.
    @Test func theyStandInTheMiddle() throws {
        let owners = try #require(EmptyCardPlace(room: 354))
        #expect(owners.radius == 50 && owners.toss == CoinMotion.height)
        // The top of the coin, seen from above, and the bottom of the words are as far from the middle.
        #expect(abs((owners.coin + owners.radius * 0.72) - (owners.words + 11) - 35) < 1)

        let small = try #require(EmptyCardPlace(room: 167))
        #expect(small.radius == 35)
        #expect(small.coin + small.radius < 167 / 2)
        #expect(small.reach < 167 - 72)
        #expect(EmptyCardPlace(room: 120) == nil)
    }
}
