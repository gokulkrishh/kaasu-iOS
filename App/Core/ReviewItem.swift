import Foundation

/// An email the app couldn't finish reading by itself, as one question with two answers.
nonisolated struct ReviewItem: Identifiable, Sendable {
    enum Question: Sendable { case missingName, lockedStatement, direction, ownAccount, newKind }
    enum Answer: Sendable { case first, second, named(String) }

    let id: String
    let from: String
    let date: Day
    let question: Question
    var amount: Money?
    /// The amount to count when it wasn't in rupees.
    var inRupees: Money?

    /// Names the amount for the first, third and fourth, so it is drawn with `PrivateText`.
    var ask: String {
        let amount = amount?.text ?? ""
        return switch question {
        case .missingName: "Who was \(amount) paid to?"
        case .lockedStatement: "This statement is locked"
        case .direction: "Did \(amount) come in or go out?"
        case .ownAccount: "Is \(amount) to your own account?"
        case .newKind: "New kind of email"
        }
    }

    var found: String {
        switch question {
        case .missingName: "The shop name is missing."
        case .lockedStatement: "The password stays on this iPhone."
        case .direction: "The email doesn’t say."
        case .ownAccount: "That wouldn’t count as spending."
        case .newKind: "Nothing was added from it."
        }
    }

    var answers: (first: String, second: String) {
        switch question {
        case .missingName: ("Add a name", "Not an expense")
        case .lockedStatement: ("Enter password", "Skip it")
        case .direction: ("Came in", "Went out")
        case .ownAccount: ("Yes, mine", "No, spent")
        case .newKind: ("Add by hand", "Ignore")
        }
    }

    static func lead(_ count: Int) -> String {
        switch count {
        case 0: "Nothing to review."
        case 1: "1 email needs a quick answer."
        default: "\(count) emails need a quick answer."
        }
    }
}

nonisolated extension Overview {
    /// Takes an answered email off the list, and adds the expense when the answer says it was one.
    mutating func answer(_ id: ReviewItem.ID, _ answer: ReviewItem.Answer) {
        guard let index = reviews.firstIndex(where: { $0.id == id }) else { return }
        let item = reviews.remove(at: index)
        let merchant: String? =
            switch (item.question, answer) {
            case (.missingName, .named(let name)): name
            case (.direction, .second): "\(item.from) payment"
            case (.ownAccount, .second): "\(item.from) transfer"
            default: nil
            }
        guard let merchant, let amount = item.inRupees ?? item.amount else { return }
        spending.add(
            Expense(
                id: "review-\(item.id)", merchant: merchant, category: .guess(for: merchant), paidWith: item.from,
                date: item.date, amount: amount))
    }
}
