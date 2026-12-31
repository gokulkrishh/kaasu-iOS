import Foundation
import Testing

@testable import Kaasu

struct ConnectWalletTests {
    private let closed = WalletPose.closed(3)

    private func pose(_ step: ConnectWallet.Step) -> WalletPose { ConnectWallet.pose(step, cards: 3) }

    /// The cards all the way in, as they are while Gmail connects: the knob is at the end then.
    private var inside: WalletPose { pose(.pushed(slid: 1)) }

    /// The page's wallet is the main page's closed one, so nothing but the cards may move, and it is never taller. The
    /// wallet's place is rounded to a pixel, and with another height it would move by one as that page takes over.
    @Test(arguments: [
        ConnectWallet.Step.pushed(slid: 0), .pushed(slid: 0.4), .pushed(slid: 1), .risen(0), .risen(2), .risen(3),
    ])
    func theLeatherNeverMoves(step: ConnectWallet.Step) {
        #expect(pose(step).pocket == closed.pocket)
        #expect(pose(step).back == closed.back)
        #expect(pose(step).height == closed.height)
        #expect(pose(step).cards.count == 3)
    }

    /// "keep the cards tucked in here": at rest it is the closed wallet itself, to the last digit, as the first screen
    /// leaves it and as the main page has it.
    @Test func atRestTheCardsAreTuckedAsInTheClosedWallet() {
        #expect(pose(.pushed(slid: 0)) == closed)
        #expect(pose(.pushed(slid: -1)) == closed)
    }

    /// No card ever stands out further than it does tucked.
    @Test func noCardComesOutFurtherThanTucked() {
        for slid in stride(from: 0.0, through: 1, by: 0.05) {
            let cards = pose(.pushed(slid: slid)).cards
            for card in 0..<3 { #expect(cards[card] >= closed.cards[card]) }
        }
        for risen in 0...3 {
            let cards = pose(.risen(risen)).cards
            for card in 0..<3 { #expect(cards[card] >= closed.cards[card]) }
        }
    }

    @Test func theSliderPushesTheCardsDownTogether() {
        let part = pose(.pushed(slid: 0.2))
        let down = part.cards[0] - closed.cards[0]
        #expect(down > 0)
        for card in 0..<3 { #expect(abs(part.cards[card] - closed.cards[card] - down) < 0.001) }
    }

    /// The front card has the least way to go, so it is in first, and each one stops there.
    @Test func eachCardStopsOnceItIsIn() {
        let deep = inside.cards[0]
        var last = closed.cards
        var firstIn: [Int] = []
        for slid in stride(from: 0.0, through: 1, by: 0.01) {
            let cards = pose(.pushed(slid: slid)).cards
            for card in 0..<3 {
                #expect(cards[card] >= last[card])
                #expect(cards[card] <= deep)
                if cards[card] == deep, !firstIn.contains(card) { firstIn.append(card) }
            }
            last = cards
        }
        #expect(firstIn == [2, 1, 0])
    }

    /// Let go from 85% and it counts, so by then the wallet has taken the cards.
    @Test func theCardsAreInWhereLettingGoCounts() {
        #expect(pose(.pushed(slid: SlideProgress.enough)) == inside)
        #expect(pose(.pushed(slid: SlideProgress.enough - 0.05)) != inside)
    }

    @Test func insideNoCardStandsOutAboveOrBelow() {
        for card in 0..<3 {
            #expect(inside.strip(of: card) == nil)
            #expect(inside.cards[card] + WalletPose.card.height <= inside.height + WalletPose.lip)
        }
    }

    /// Connected, the owner's cards come back up to where the blank ones were tucked, and no further.
    @Test func connectedTheCardsComeUpFromTheBack() {
        #expect(pose(.risen(0)) == inside)
        let one = pose(.risen(1))
        #expect(one.cards[0] == closed.cards[0])
        #expect(one.cards[1] == inside.cards[1])
        #expect(one.cards[2] == inside.cards[2])
        let two = pose(.risen(2))
        #expect(two.cards[1] == closed.cards[1])
        #expect(two.cards[2] == inside.cards[2])
    }

    /// The main page's wallet is closed when it arrives. With every card up again this one is the same wallet, to the
    /// last digit, so one can take the other's place unseen.
    @Test func withEveryCardUpItIsTheMainPagesClosedWallet() {
        #expect(pose(.risen(3)) == closed)
        #expect(pose(.risen(9)) == closed)
    }

    @Test(arguments: [0, 1, 2, 7, 12])
    func itIsTheClosedWalletWithAnyNumberOfCards(count: Int) {
        let closed = WalletPose.closed(count)
        #expect(ConnectWallet.pose(.pushed(slid: 0), cards: count) == closed)
        #expect(ConnectWallet.pose(.risen(count), cards: count) == closed)
        let inside = ConnectWallet.pose(.pushed(slid: 1), cards: count)
        #expect(ConnectWallet.pose(.risen(0), cards: count) == inside)
        #expect(inside.pocket == closed.pocket)
        #expect(inside.cards.count == count)
        for card in 0..<count { #expect(inside.strip(of: card) == nil) }
        let part = ConnectWallet.pose(.pushed(slid: 0.5), cards: count)
        #expect(part.height == closed.height)
        #expect(part.cards.allSatisfy { $0 >= 0 })
    }

    @Test func theCardsAreAllTheWayInOnlyFromEnough() {
        #expect(ConnectWallet.sunk(at: 0) == 0)
        #expect(ConnectWallet.sunk(at: -0.2) == 0)
        #expect(ConnectWallet.sunk(at: SlideProgress.enough / 2) == 0.5)
        #expect(ConnectWallet.sunk(at: SlideProgress.enough) == 1)
        #expect(ConnectWallet.sunk(at: 1) == 1)
    }

    /// The main page's wallet has its cards at rest and takes this one's place in one frame. So by then each card here
    /// has to be at rest too: within a quarter of a point, less than a pixel. The last card to come up is the front
    /// one, and the page takes over once it has rested and the words have faded. The card at the back has the longest
    /// way, so it is asked the same, as if it were the last.
    @Test(arguments: 1...12)
    func theCardsAreAtRestWhenTheMainPageTakesOver(count: Int) {
        let up = ConnectWallet.pose(.risen(count), cards: count)
        let down = ConnectWallet.pose(.risen(0), cards: count)
        let wait = ConnectWallet.rests + ConnectWallet.fades
        for card in 0..<count {
            let way = down.cards[card] - up.cards[card]
            #expect(way > 0)
            #expect(abs(Self.stillToGo(after: wait)) * way < 0.25)
        }
        // The wait is needed: with only the fade, the card at the back of a full wallet would still be off.
        let longest = ConnectWallet.pose(.risen(0), cards: 12).cards[0] - WalletPose.closed(12).cards[0]
        #expect(abs(Self.stillToGo(after: ConnectWallet.fades)) * longest > 0.25)
    }

    /// From Connected until the slider's circle fades is over a second with three cards: time for its tick to be
    /// drawn and seen.
    @Test func connectedIsReadBeforeItFades() {
        let untilFade = ConnectWallet.risesAfter + 2 * ConnectWallet.riseEvery + ConnectWallet.rests
        #expect(untilFade > 1)
        #expect(untilFade + ConnectWallet.fades < 2)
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
