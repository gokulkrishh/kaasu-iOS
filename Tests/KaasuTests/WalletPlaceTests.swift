import Foundation
import Testing

@testable import Kaasu

struct WalletPlaceTests {
    private func place(_ width: CGFloat, _ height: CGFloat, cards: Int = 3) -> WalletPlace {
        WalletPlace(in: CGSize(width: width, height: height), sides: 24, cards: cards)
    }

    /// An iPhone 17 Pro, inside its safe area.
    @Test func onTheOwnersIPhone() {
        let place = place(402, 778)
        #expect(place.width == 340)
        #expect(abs(place.height - 330.5) < 0.1)
        #expect(abs(place.top - 149.9) < 0.1)
    }

    @Test(arguments: [(402.0, 778.0), (440.0, 860.0), (375.0, 647.0), (320.0, 548.0), (402.0, 400.0)])
    func theOpenWalletFitsThePage(width: Double, height: Double) {
        let place = place(width, height)
        #expect(place.width <= 340)
        #expect(place.width <= width - 48)
        #expect(place.width >= 200)
        #expect(place.top >= 0)
        #expect(abs(place.height - place.width * WalletPose.open(3).height / WalletPose.width) < 0.001)
    }

    /// A narrow iPhone takes the wallet in, and a short one makes it smaller so it still fits its room.
    @Test func aSmallerPageHasASmallerWallet() {
        #expect(place(320, 778).width == 272)
        #expect(place(402, 400).width < place(402, 778).width)
        #expect(place(402, 400).top < place(402, 778).top)
    }

    /// The main page and the page that connects Gmail ask with the same page, so one can follow the other with the
    /// wallet standing still.
    @Test func theSamePageGivesTheSamePlace() {
        #expect(place(402, 778) == place(402, 778))
        #expect(place(402, 778) != place(402, 700))
    }
}
