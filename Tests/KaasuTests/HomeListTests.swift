import Foundation
import Testing

@testable import Kaasu

struct HomeListTests {
    /// The top row and the air under it, as home has them.
    private let top: CGFloat = 60

    private func place(_ width: CGFloat, _ height: CGFloat, cards: Int = 3) -> WalletPlace {
        WalletPlace(in: CGSize(width: width, height: height), sides: 24, cards: cards)
    }

    private func list(_ width: CGFloat, _ height: CGFloat, cards: Int = 3, bottom: CGFloat = 0) -> HomeList {
        HomeList(
            in: CGSize(width: width, height: height), place: place(width, height, cards: cards), top: top,
            bottom: bottom)
    }

    /// Where the last row ends, from the page's top.
    private func end(_ width: CGFloat, _ height: CGFloat, cards: Int = 3, bottom: CGFloat = 0) -> CGFloat {
        let place = place(width, height, cards: cards)
        let list = list(width, height, cards: cards, bottom: bottom)
        return place.top - list.lift + place.height + HomeList.head + CGFloat(list.rows) * HomeList.row
    }

    /// An iPhone 17 Pro, inside its safe area, as on the drawing the owner said yes to: five rows, and the wallet 54
    /// points higher.
    @Test func onTheOwnersIPhone() {
        let list = list(402, 778)
        #expect(list.rows == 5)
        #expect(abs(list.lift - 54.4) < 0.1)
    }

    /// Five rows, the last one ending where the page does: the larger iPhones, and the owner's with a card added.
    @Test(arguments: [(402.0, 778.0, 3), (390.0, 763.0, 3), (440.0, 860.0, 3), (402.0, 778.0, 4)])
    func fiveRowsEndAtThePagesBottom(width: Double, height: Double, cards: Int) {
        #expect(list(width, height, cards: cards).rows == 5)
        #expect(abs(end(width, height, cards: cards) - height) < 0.001)
    }

    /// The wallet goes up only by what the rows need, so a larger iPhone lifts it less, and a page with room for all
    /// five leaves it where it is.
    @Test func noMoreLiftThanTheRowsNeed() {
        #expect(list(440, 860).lift < list(402, 778).lift)
        #expect(abs(list(440, 860).lift - 28.2) < 0.1)
        #expect(list(440, 1_000).lift == 0)
        #expect(list(440, 1_000).rows == 5)
    }

    /// An iPhone with a Home button, where the screen ends at the page's bottom edge: three rows, clear of that edge.
    @Test func theSmallIPhone() {
        let list = list(375, 647, bottom: 12)
        #expect(list.rows == 3)
        #expect(list.lift > 0)
        #expect(abs(end(375, 647, bottom: 12) - (647 - 12)) < 0.001)
    }

    /// With five cards the open stack is tall. It gives up no more than `squeeze` to the lift, so a row has to go.
    @Test func manyCardsCostARow() {
        let place = place(402, 778, cards: 5)
        let list = list(402, 778, cards: 5)
        #expect(list.rows == 4)
        #expect(list.lift <= place.top - top + HomeList.squeeze + 0.001)
    }

    @Test(arguments: [320.0, 375.0, 390.0, 402.0, 440.0], [548.0, 647.0, 763.0, 778.0, 860.0, 1_000.0])
    func theRowsStayOnThePage(width: Double, height: Double) {
        for cards in 1...8 {
            let place = place(width, height, cards: cards)
            let list = list(width, height, cards: cards, bottom: 12)
            #expect(list.lift >= 0)
            #expect(list.lift <= max(0, place.top - top) + HomeList.squeeze + 0.001)
            #expect((0...HomeList.most).contains(list.rows))
            if list.rows > 0 {
                #expect(end(width, height, cards: cards, bottom: 12) <= height - 12 + 0.001)
            }
        }
    }

    /// The made-up day: two spends today, two yesterday and one the day before, from UPI and from two cards.
    @Test func theFiveLatestSpends() {
        let sample = Overview.sample
        let latest = sample.spending.latest(5, upTo: sample.today)
        #expect(latest.map(\.merchant) == ["Swiggy", "BigBasket", "Chennai Metro", "Apollo Pharmacy", "Airtel"])
        #expect(latest.filter { $0.cardID == nil }.count == 3)
        // The first two are today's, and add up to home's first sum.
        #expect(latest.prefix(2).map(\.amount).total == .rupees(2_418))
    }

    @Test func fewerWhenThereAreFewer() {
        let sample = Overview.sample
        let three = sample.spending.latest(3, upTo: sample.today)
        #expect(three.map(\.merchant) == ["Swiggy", "BigBasket", "Chennai Metro"])
        #expect(sample.spending.latest(0, upTo: sample.today).isEmpty)
        #expect(sample.spending.latest(5, upTo: Day(2020, 1, 1)).isEmpty)
        #expect(sample.spending.latest(1_000, upTo: sample.today).count == sample.spending.expenses.count)
    }

    /// A spend dated after today isn't in home's sums, so it isn't in its list.
    @Test func nothingFromTomorrow() {
        var spending = Overview.sample.spending
        spending.add(
            Expense(id: "later", merchant: "Later", category: .other, date: Day(2026, 12, 30), amount: .rupees(10)))
        #expect(spending.latest(5, upTo: Day(2026, 12, 29)).first?.merchant == "Swiggy")
        #expect(spending.latest(5, upTo: Day(2026, 12, 30)).first?.merchant == "Later")
    }
}
