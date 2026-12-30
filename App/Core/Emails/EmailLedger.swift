import Foundation

/// The spends in a set of emails, each counted once. A payment often comes in two: from the bank and from the UPI app or
/// the shop.
nonisolated struct EmailLedger: Sendable {
    struct Question: Equatable, Sendable {
        var spend: EmailSpend?
        var doubts: Set<EmailReading.Doubt>
        let email: BankEmail.ID
    }

    private(set) var spends: [EmailSpend] = []
    private(set) var questions: [Question] = []
    private(set) var skipped = 0

    /// Two emails about one payment come this close together.
    private static let close: TimeInterval = 15 * 60

    /// What was spent, less what came back. A payment in another currency isn't in it: see `EmailAmount.rupees`.
    var total: Money {
        spends.compactMap { spend in
            spend.amount.rupees.map { Money(minorUnits: spend.direction == .refund ? -$0.minorUnits : $0.minorUnits) }
        }.total
    }

    /// The order doesn't matter: what is certain goes in first, so an email that asks can join it.
    init(_ readings: [(email: BankEmail.ID, reading: EmailReading)]) {
        var seen: Set<BankEmail.ID> = []
        let once = readings.filter { seen.insert($0.email).inserted }
        var sure: [EmailSpend] = []
        for (_, reading) in once {
            switch reading {
            case .spend(let spend): sure.append(spend)
            case .notSpend: skipped += 1
            case .review: break
            }
        }
        // Banks first: the bank's word on the amount and the account is the one to keep.
        sure.sort {
            ($0.source.kind == .bank ? 0 : 1, $0.received, $0.emails.first ?? "")
                < ($1.source.kind == .bank ? 0 : 1, $1.received, $1.emails.first ?? "")
        }
        for spend in sure {
            switch match(spend) {
            case .same(let index): spends[index].join(spend)
            case .maybe: questions.append(Question(spend: spend, doubts: [.maybeTwice], email: spend.emails[0]))
            case .new: spends.append(spend)
            }
        }
        for (email, reading) in once {
            guard case .review(let spend, var doubts) = reading else { continue }
            if let spend {
                // Only a sender that is who it says can add to a payment. An unknown one isn't trusted with its shop.
                let canJoin = doubts.isSubset(of: [.notFromABank, .noShop, .unfamiliar])
                switch match(spend) {
                case .same(let index) where canJoin:
                    spends[index].join(spend)
                    continue
                case .same, .maybe: doubts.insert(.maybeTwice)
                case .new: break
                }
            }
            questions.append(Question(spend: spend, doubts: doubts, email: email))
        }
    }

    private enum Match { case same(Int), maybe, new }

    private func match(_ spend: EmailSpend) -> Match {
        var same: [Int] = []
        var isMaybe = false
        for (index, other) in spends.enumerated() where other.direction == spend.direction {
            if let one = other.reference, let two = spend.reference {
                // UPI's number settles it. The same one with another amount is for the owner.
                guard one == two else { continue }
                if other.amount == spend.amount { return .same(index) }
                isMaybe = true
                continue
            }
            guard other.amount == spend.amount else { continue }
            if let one = other.digits, let two = spend.digits, !one.hasSuffix(two), !two.hasSuffix(one) { continue }
            if other.source == spend.source {
                // The bank sent it again, or the same amount was paid twice.
                if let stamp = other.stamp, stamp == spend.stamp, other.shop == spend.shop, other.digits == spend.digits
                {
                    return .same(index)
                }
                continue
            }
            if abs(other.received.timeIntervalSince(spend.received)) <= Self.close {
                same.append(index)
            } else if abs(other.day.days(until: spend.day)) <= 1 {
                isMaybe = true
            }
        }
        // Two payments it could belong to: no telling which.
        return same.count == 1 ? .same(same[0]) : same.isEmpty && !isMaybe ? .new : .maybe
    }
}

nonisolated extension EmailSpend {
    /// Takes what another email adds. What is already known stays.
    fileprivate mutating func join(_ other: EmailSpend) {
        shop = shop ?? other.shop
        digits = digits ?? other.digits
        reference = reference ?? other.reference
        isUPI = isUPI || other.isUPI
        emails += other.emails
    }
}

nonisolated extension EmailReader {
    /// One at a time: the on-device model answers one question at once.
    func ledger(of emails: [BankEmail]) async -> EmailLedger {
        var readings: [(email: BankEmail.ID, reading: EmailReading)] = []
        for email in emails { readings.append((email.id, await read(email))) }
        return EmailLedger(readings)
    }
}
