import Foundation
import Testing

@testable import Kaasu

struct WalletPoseTests {
    /// How much of a card shows above the pocket.
    private func rise(_ card: Int, in pose: WalletPose) -> CGFloat { pose.pocket - pose.cards[card] }

    @Test func aTuckedCardRestsWhereTheClosedWalletHasIt() {
        let closed = WalletPose.closed(3)
        for card in 0..<3 {
            let pose = WalletPose.open(3).tucking([card])
            #expect(rise(card, in: pose) == rise(card, in: closed))
        }
    }

    @Test func theOtherCardsAndThePocketStay() {
        let open = WalletPose.open(3)
        let pose = open.tucking([2])
        #expect(pose.cards[0] == open.cards[0])
        #expect(pose.cards[1] == open.cards[1])
        #expect(pose.pocket == open.pocket)
        // More of the card behind shows.
        #expect(pose.cards[2] > open.cards[2])
    }

    @Test func allCanBeTuckedAndNoneChangesNothing() {
        let open = WalletPose.open(3)
        let all = open.tucking([0, 1, 2])
        for card in 0..<3 { #expect(rise(card, in: all) == rise(card, in: .closed(3))) }
        #expect(open.tucking([]) == open)
        #expect(open.tucking([7]) == open)
    }

    @Test func aStripReachesTheCardInFrontOrTheLeather() {
        let open = WalletPose.open(3)
        #expect(open.strip(of: 0) == 0..<48)
        #expect(open.strip(of: 2) == 96..<open.pocket)
        // With the front card down, more of the one behind can be tapped.
        let tucked = open.tucking([2])
        #expect(tucked.strip(of: 1) == 48..<tucked.cards[2])
        // A card put down behind one that stands is out of sight.
        #expect(open.tucking([0]).strip(of: 0) == nil)
    }

    @Test func withRoomTheOpenWalletIsAsItWas() {
        #expect(WalletPose.open(3, tallest: .infinity) == .open(3))
        #expect(WalletPose.open(3, tallest: WalletPose.open(3).height) == .open(3))
    }

    @Test(arguments: [4, 7])
    func withoutRoomTheCardsStandCloserByTheSameStep(count: Int) {
        let tallest = WalletPose.open(count).height - 30
        let pose = WalletPose.open(count, tallest: tallest)
        #expect(abs(pose.height - tallest) < 0.001)
        #expect(pose.cards[0] == 0)
        #expect(rise(count - 1, in: pose) == WalletPose.openRise)
        for card in 1..<count {
            #expect(
                abs(pose.cards[card] - pose.cards[card - 1] - (WalletPose.openStep - 30 / CGFloat(count - 1))) < 0.001)
        }
    }

    @Test func theCardsNeverChangeOrder() {
        let pose = WalletPose.open(5, tallest: 100)
        #expect(pose.cards == pose.cards.sorted())
    }

    @Test func shutNoCardStandsOutAboveOrBelow() {
        let shut = WalletPose.shut(3)
        for card in 0..<3 {
            #expect(shut.strip(of: card) == nil)
            #expect(shut.cards[card] + WalletPose.card.height <= shut.height + WalletPose.lip)
        }
    }
}
