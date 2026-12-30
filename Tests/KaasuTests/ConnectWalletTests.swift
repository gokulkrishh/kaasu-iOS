import Foundation
import Testing

@testable import Kaasu

struct ConnectWalletTests {
    private let open = WalletPose.open(3)

    private func pose(_ step: ConnectWallet.Step) -> WalletPose { ConnectWallet.pose(step, cards: 3) }

    /// The page's wallet is the first screen's, so nothing but the cards may move.
    @Test(arguments: [
        ConnectWallet.Step.tucked, .standing(slid: 0), .standing(slid: 0.4), .standing(slid: 1), .inside, .risen(0),
        .risen(2), .risen(3),
    ])
    func theLeatherNeverMoves(step: ConnectWallet.Step) {
        #expect(pose(step).pocket == open.pocket)
        #expect(pose(step).height == open.height)
        #expect(pose(step).cards.count == 3)
    }

    @Test func atRestTheCardsStandAsInTheOpenWallet() {
        #expect(pose(.standing(slid: 0)) == open)
        #expect(pose(.standing(slid: -1)) == open)
    }

    @Test func theSliderPushesTheCardsDownTogether() {
        let part = pose(.standing(slid: 0.2))
        let down = part.cards[0] - open.cards[0]
        #expect(down > 0)
        for card in 0..<3 { #expect(abs(part.cards[card] - open.cards[card] - down) < 0.001) }
    }

    /// The front card has the least way to go, so it is in first, and each one stops there.
    @Test func eachCardStopsOnceItIsIn() {
        let inside = pose(.inside).cards[0]
        var last = open.cards
        var firstIn: [Int] = []
        for slid in stride(from: 0.0, through: 1, by: 0.01) {
            let cards = pose(.standing(slid: slid)).cards
            for card in 0..<3 {
                #expect(cards[card] >= last[card])
                #expect(cards[card] <= inside)
                if cards[card] == inside, !firstIn.contains(card) { firstIn.append(card) }
            }
            last = cards
        }
        #expect(firstIn == [2, 1, 0])
    }

    /// Let go from 85% and it counts, so by then the wallet has taken the cards.
    @Test func theCardsAreInWhereLettingGoCounts() {
        #expect(pose(.standing(slid: SlideProgress.enough)) == pose(.inside))
        #expect(pose(.standing(slid: 1)) == pose(.inside))
        #expect(pose(.standing(slid: SlideProgress.enough - 0.05)) != pose(.inside))
    }

    @Test func insideNoCardStandsOutAboveOrBelow() {
        let inside = pose(.inside)
        for card in 0..<3 {
            #expect(inside.strip(of: card) == nil)
            #expect(inside.cards[card] + WalletPose.card.height <= inside.height + WalletPose.lip)
        }
    }

    @Test func connectedTheCardsComeUpFromTheBack() {
        #expect(pose(.risen(0)) == pose(.inside))
        let one = pose(.risen(1))
        #expect(one.cards[0] == open.cards[0])
        #expect(one.cards[1] == pose(.inside).cards[1])
        #expect(one.cards[2] == pose(.inside).cards[2])
        #expect(pose(.risen(3)) == open)
        #expect(pose(.risen(9)) == open)
    }

    /// The main page's wallet is closed when it arrives, in the room the open one takes. Tucked is the same picture, so
    /// one can take the other's place unseen.
    @Test func tuckedIsTheMainPagesClosedWallet() {
        let tucked = pose(.tucked)
        let closed = WalletPose.closed(3)
        for card in 0..<3 {
            #expect(tucked.pocket - tucked.cards[card] == closed.pocket - closed.cards[card])
        }
        #expect(tucked.pocket - tucked.back == closed.pocket - closed.back)
    }

    /// The page lays the wallet out as tall as the main page's closed one, at every step. Only where it is counted from
    /// changes: the cards stand as far out of it as before.
    @Test func movedToTheClosedPocketTheCardsStandAsTheyDid() {
        let closed = WalletPose.closed(3)
        for step in [ConnectWallet.Step.standing(slid: 0), .standing(slid: 0.4), .inside, .risen(2)] {
            let pose = pose(step)
            let moved = pose.moved(toPocket: closed.pocket)
            #expect(moved.height == closed.height)
            for card in 0..<3 {
                #expect(abs((moved.pocket - moved.cards[card]) - (pose.pocket - pose.cards[card])) < 0.001)
            }
        }
    }

    /// With many cards the open wallet is kept under the page's top row, as the main page keeps its own. The leather is
    /// then where that shorter wallet has it, at every step, and the cards still go all the way in.
    @Test func withManyCardsTheWalletStaysUnderTheTopRow() {
        let tallest = WalletPose.open(7).height - 60
        let open = WalletPose.open(7, tallest: tallest)
        #expect(open.height < WalletPose.open(7).height)
        let steps: [ConnectWallet.Step] = [
            .tucked, .standing(slid: 0), .standing(slid: 0.5), .inside, .risen(3), .risen(7),
        ]
        for step in steps {
            let pose = ConnectWallet.pose(step, cards: 7, tallest: tallest)
            #expect(pose.pocket == open.pocket)
            #expect(pose.height <= tallest + 0.001)
            #expect(pose.cards.allSatisfy { $0 >= 0 })
        }
        #expect(ConnectWallet.pose(.standing(slid: 0), cards: 7, tallest: tallest) == open)
        #expect(ConnectWallet.pose(.risen(7), cards: 7, tallest: tallest) == open)
        let inside = ConnectWallet.pose(.inside, cards: 7, tallest: tallest)
        for card in 0..<7 { #expect(inside.strip(of: card) == nil) }
        #expect(ConnectWallet.pose(.standing(slid: 1), cards: 7, tallest: tallest) == inside)
    }

    @Test func withRoomTheWalletIsAsItWas() {
        for step in [ConnectWallet.Step.tucked, .standing(slid: 0.3), .inside, .risen(2)] {
            #expect(ConnectWallet.pose(step, cards: 3, tallest: 1000) == ConnectWallet.pose(step, cards: 3))
        }
    }

    @Test func aWalletWithNoCardsStillHasItsLeather() {
        for step in [ConnectWallet.Step.tucked, .standing(slid: 0.5), .inside, .risen(1)] {
            let pose = ConnectWallet.pose(step, cards: 0)
            #expect(pose.cards.isEmpty)
            #expect(pose.pocket == WalletPose.open(0).pocket)
        }
    }

    /// Which way the cards go decides which one leads, so the page must say when they are out.
    @Test func theCardsAreOutWhileTheyStand() {
        #expect(!ConnectWallet.Step.tucked.isOut)
        #expect(ConnectWallet.Step.standing(slid: 0).isOut)
        #expect(ConnectWallet.Step.standing(slid: 1).isOut)
        #expect(!ConnectWallet.Step.inside.isOut)
        #expect(!ConnectWallet.Step.risen(0).isOut)
        #expect(ConnectWallet.Step.risen(1).isOut)
    }

    @Test func theCardsAreAllTheWayInOnlyFromEnough() {
        #expect(ConnectWallet.sunk(at: 0) == 0)
        #expect(ConnectWallet.sunk(at: -0.2) == 0)
        #expect(ConnectWallet.sunk(at: SlideProgress.enough / 2) == 0.5)
        #expect(ConnectWallet.sunk(at: SlideProgress.enough) == 1)
        #expect(ConnectWallet.sunk(at: 1) == 1)
    }

    /// The main page's wallet has its cards at rest and takes this one's place in one frame. So by then each card here
    /// has to be at rest too: within a quarter of a point, less than a pixel. The spring and the 0.03 seconds between
    /// cards are `WalletArt`'s, where the front card goes in first.
    @Test(arguments: 1...10)
    func theCardsAreAtRestWhenTheMainPageTakesOver(count: Int) {
        let standing = ConnectWallet.pose(.risen(count), cards: count)
        let tucked = ConnectWallet.pose(.tucked, cards: count)
        let wait = ConnectWallet.tuck(cards: count)
        for card in 0..<count {
            let setsOff = 0.03 * Double(count - 1 - card)
            let way = tucked.cards[card] - standing.cards[card]
            #expect(abs(Self.stillToGo(after: wait - setsOff)) * way < 0.25)
        }
        // The wait is needed: after the 0.45 seconds this page waited at first, the card at the back was still off.
        let way = tucked.cards[0] - standing.cards[0]
        #expect(abs(Self.stillToGo(after: 0.45 - 0.03 * Double(count - 1))) * way > 0.25)
    }

    /// How far from its place a card still is this long into a spring of 0.5 seconds with a bounce of 0.22, as a part
    /// of the way it had to go: 1 at the start, 0 at rest, below 0 while it is past its place.
    private static func stillToGo(after seconds: Double) -> Double {
        guard seconds > 0 else { return 1 }
        let damping = 1 - 0.22
        let speed = 2 * Double.pi / 0.5
        let swing = speed * (1 - damping * damping).squareRoot()
        let fall = exp(-damping * speed * seconds)
        return fall * (cos(swing * seconds) + damping * speed / swing * sin(swing * seconds))
    }
}
