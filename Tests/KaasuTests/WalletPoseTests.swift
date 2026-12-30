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
}
