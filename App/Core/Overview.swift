import Foundation

/// Everything on the main screen.
nonisolated struct Overview: Sendable {
    var changeThisMonth: Money
    var cards: [CreditCard]
    var banks: [BankAccount]
    var spending: Spending
    var investments: [Holding]
    var things: [Holding]
    var loans: [Holding]

    var cardDues: Money { cards.map(\.due).total }
    var banksTotal: Money { banks.map(\.balance).total }

    /// Money you could use: bank and investments, after card dues.
    var bankAndInvestments: Money {
        Money(
            minorUnits: banksTotal.minorUnits + investments.map(\.value).total.minorUnits - cardDues.minorUnits)
    }

    /// Everything owned less everything owed.
    var netWorth: Money {
        Money(
            minorUnits: bankAndInvestments.minorUnits + things.map(\.value).total.minorUnits
                - loans.map(\.value).total.minorUnits)
    }
}

nonisolated struct CreditCard: Identifiable, Sendable {
    /// The picture of the card, by the bank's real design.
    enum Art: Sendable { case regaliaGold, millennia, swiggy }

    let id: String
    let name: String
    let lastFour: String
    let due: Money
    let dueDate: String
    let art: Art
}

nonisolated struct BankAccount: Identifiable, Sendable {
    enum Bank: Sendable { case hdfc, icici, wise }

    let id: String
    let bank: Bank
    let name: String
    /// Where the balance came from and when: "From alerts, 29 Dec".
    let source: String
    let balance: Money
    var isEstimate = false
    /// The last four digits, or the balance in its own currency.
    let detail: String
}

nonisolated struct Spending: Sendable {
    struct Month: Identifiable, Sendable {
        let id: String
        let spent: Money
    }

    let monthName: String
    let previousMonthName: String
    /// Oldest first; the last is this month.
    let months: [Month]
    var expenses: [Expense]

    var thisMonth: Money { months.last?.spent ?? .rupees(0) }

    /// "₹5,780 below November so far".
    var comparison: String? {
        guard months.count > 1 else { return nil }
        let difference = thisMonth.minorUnits - months[months.count - 2].spent.minorUnits
        guard difference != 0 else { return "The same as \(previousMonthName) so far" }
        let amount = Money(minorUnits: abs(difference)).text
        return "\(amount) \(difference < 0 ? "below" : "above") \(previousMonthName) so far"
    }
}

nonisolated struct Expense: Identifiable, Sendable {
    let id: String
    let merchant: String
    let category: String
    /// The card or app that paid. For UPI, nil when the bank's message doesn't say which app.
    var paidWith: String?
    var isUPI = false
    let day: String
    let amount: Money

    /// "Food · UPI, Google Pay · Today".
    var note: String {
        let method = isUPI ? (["UPI", paidWith].compactMap(\.self).joined(separator: ", ")) : paidWith
        return [category, method, day].compactMap(\.self).joined(separator: " · ")
    }

    var needsApp: Bool { isUPI && paidWith == nil }
}

/// An investment, something owned, or a loan: a name, where the figure came from, and the figure.
nonisolated struct Holding: Identifiable, Sendable {
    let id: String
    let name: String
    let source: String
    /// The source names an amount, so it is hidden with the rest: "$7,000 at ₹90.00".
    var sourceShowsAmount = false
    let value: Money
    var isEstimate = false
    var detail: String?
}
