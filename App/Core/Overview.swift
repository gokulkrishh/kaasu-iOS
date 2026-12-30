import Foundation

/// Everything on the main screen.
nonisolated struct Overview: Sendable {
    /// The day the figures are for.
    let today: Day
    var changeThisMonth: Money
    var cards: [CreditCard]
    var banks: [BankAccount]
    var spending: Spending
    var investments: [Holding]
    var things: [Holding]
    var loans: [Holding]
    /// Emails that need an answer from the owner.
    var reviews: [ReviewItem]
    var notes: LedgerNotes

    var cardDues: Money { cards.compactMap(\.due).total }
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

    /// This month's expenses on a card.
    func expenses(on card: CreditCard) -> [Expense] {
        spending.expenses.filter { $0.cardID == card.id && $0.date.yearMonth == today.yearMonth }
    }

    /// Every expense on a card, whatever its month.
    func history(of card: CreditCard) -> CardHistory {
        CardHistory(expenses: spending.expenses.filter { $0.cardID == card.id })
    }

    /// Nil for a card with no expenses. The app doesn't know that nothing was spent on one just added, so it doesn't
    /// say ₹0.
    func spent(on card: CreditCard, firstWeekday: Int) -> SpentSums? {
        let expenses = history(of: card).expenses
        return expenses.isEmpty ? nil : SpentSums(expenses, today: today, firstWeekday: firstWeekday)
    }

    /// Spent on a card since its last statement.
    func nextBill(for card: CreditCard) -> Money {
        guard let statementDate = card.statementDate else { return .rupees(0) }
        return spending.expenses.filter { $0.cardID == card.id && $0.date > statementDate }.map(\.amount).total
    }
}

nonisolated struct CreditCard: Identifiable, Sendable {
    /// The picture of the card, by the bank's real design.
    enum Art: Sendable {
        case regaliaGold, millennia, swiggy
        /// A card the owner added, by a picture of their own.
        case scanned(Scan)

        struct Scan: Equatable, Sendable {
            let id: String
            /// The colour of its back: red, green and blue, 0 to 1.
            let back: SIMD3<Double>
        }
    }

    enum Kind: String, CaseIterable, Codable, Sendable {
        case credit = "Credit"
        case debit = "Debit"
        case prepaid = "Prepaid"
    }

    /// As the card's picture names it.
    enum Network: String, CaseIterable, Codable, Sendable {
        case visa = "Visa"
        case visaPlatinum = "Visa Platinum"
        case visaSignature = "Visa Signature"
        case visaInfinite = "Visa Infinite"
        case mastercard = "Mastercard"
        case mastercardWorld = "Mastercard World"
        case maestro = "Maestro"
        case rupay = "RuPay"
        case americanExpress = "American Express"
        case dinersClub = "Diners Club"
    }

    let id: String
    var bank = "HDFC Bank"
    let name: String
    var kind = Kind.credit
    /// Nil when a card the owner added doesn't say.
    let network: Network?
    /// The only part of the card's number the app keeps.
    let lastFour: String
    /// What is due, and the two dates, from the bank's statement. Nil until there is one.
    let due: Money?
    let dueDate: Day?
    let statementDate: Day?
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
        let month: YearMonth
        var spent: Money

        var id: YearMonth { month }
    }

    /// Oldest first; the last is this month.
    var months: [Month]
    /// Newest first.
    var expenses: [Expense]

    var thisMonth: Money { months.last?.spent ?? .rupees(0) }
    var monthName: String { months.last?.month.name ?? "" }
    var shortMonthName: String { months.last?.month.short ?? "" }

    /// "₹5,780 below November so far".
    var comparison: String? {
        guard months.count > 1 else { return nil }
        let previous = months[months.count - 2]
        let difference = thisMonth.minorUnits - previous.spent.minorUnits
        guard difference != 0 else { return "The same as \(previous.month.name) so far" }
        let amount = Money(minorUnits: abs(difference)).text
        return "\(amount) \(difference < 0 ? "below" : "above") \(previous.month.name) so far"
    }

    /// Puts an expense in its place by date and in its month's total.
    mutating func add(_ expense: Expense) {
        let place = expenses.firstIndex { $0.date <= expense.date } ?? expenses.endIndex
        expenses.insert(expense, at: place)
        if let index = months.firstIndex(where: { $0.month == expense.date.yearMonth }) {
            months[index].spent.minorUnits += expense.amount.minorUnits
        }
    }
}

nonisolated struct Expense: Identifiable, Sendable {
    let id: String
    let merchant: String
    let category: Category
    /// The card, app or account that paid. For UPI, nil when the bank's message doesn't say which app.
    var paidWith: String?
    var isUPI = false
    var cardID: CreditCard.ID?
    let date: Day
    let amount: Money

    /// "Food · UPI, Google Pay · Today".
    func note(today: Day) -> String {
        let method = isUPI ? (["UPI", paidWith].compactMap(\.self).joined(separator: ", ")) : paidWith
        return [category.rawValue, method, date.text(today: today)].compactMap(\.self).joined(separator: " · ")
    }

    static let upiApps = ["Google Pay", "PhonePe", "Paytm", "BHIM"]

    var needsApp: Bool { isUPI && paidWith == nil }
}

/// An investment, something owned, or a loan: a name, where the figure came from, and the figure.
nonisolated struct Holding: Identifiable, Sendable {
    let id: String
    let name: String
    var source: String
    /// The source names an amount, so it is hidden with the rest: "$7,000 at ₹90.00".
    var sourceShowsAmount = false
    var value: Money
    var isEstimate = false
    var detail: String?
}
