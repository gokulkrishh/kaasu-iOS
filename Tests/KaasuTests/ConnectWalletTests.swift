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
}
