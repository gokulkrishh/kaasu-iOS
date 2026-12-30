import Foundation

/// What the on-device model is shown of an email, and what it answers. It is asked only when no rule knows the words.
///
/// It names the kind of email and copies the shop and the amount. It decides nothing alone: `EmailReader` finds the amount,
/// the date and the numbers by plain code, and takes the model's words only when they are in the email.
nonisolated struct EmailAnswer: Equatable, Sendable {
    enum Kind: Equatable, Sendable { case spent, refund, neither, unsure }

    var kind: Kind
    var amount: String
    var shop: String
}

nonisolated protocol EmailAsking: Sendable {
    /// Nil when there is no model, it refused, or it took too long.
    func answer(about excerpt: String) async -> EmailAnswer?
}

/// Reads one email: rules that know the bank's sentence first, then plain checks with the model's help. What isn't certain
/// is left for the owner, and never counted.
nonisolated struct EmailReader: Sendable {
    /// Nil on an iPhone without Apple Intelligence.
    var model: (any EmailAsking)?
    var zone = TimeZone.current

    /// A card's alert comes within minutes, and a shop's settlement within weeks.
    private static let oldest = 45
    private static let shopReach = 160

    func read(_ email: BankEmail) async -> EmailReading {
        let sender = EmailSender(email.from)
        let text = EmailText(subject: email.subject, body: email.text)
        let isSteering = EmailRules.steering.matches(text.subject + " " + text.flat)

        if let spend = known(email, sender, text) {
            if spend.amount.minorUnits == 0 { return .notSpend(.noPayment) }
            var doubts = doubts(about: spend, email)
            if isSteering { doubts.insert(.steering) }
            return doubts.isEmpty ? .spend(spend) : .review(spend, doubts)
        }

        let paid = payments(in: text)
        if paid.isEmpty { return await unpaid(email, sender, text, isSteering) }
        guard paid.count == 1, let payment = paid.first else { return .review(nil, [.severalAmounts]) }
        if payment.amount.minorUnits == 0 { return .notSpend(.noPayment) }
        return await unfamiliar(email, sender, text, payment, isSteering)
    }

    // MARK: Words a rule knows

    private func known(_ email: BankEmail, _ sender: EmailSender, _ text: EmailText) -> EmailSpend? {
        for rule in EmailRules.known where rule.bank == sender.name && sender.kind != .other {
            guard let match = rule.pattern.first(in: text.flat),
                let amount = match["amount"].flatMap(EmailText.amount(in:)),
                let day = match["date"].flatMap({ EmailText.days(in: $0).first })
            else { continue }
            return EmailSpend(
                amount: amount, direction: rule.direction,
                shop: (match["shop"] ?? match["vpa"]).flatMap(EmailRules.shop), day: day, received: email.received,
                digits: match["end"], reference: EmailText.reference(in: text.flat),
                isUPI: EmailText.isUPI(match.whole) || match["vpa"] != nil,
                stamp: EmailText.stamp(in: match.whole), source: sender, emails: [email.id])
        }
        return nil
    }

    /// What is wrong with a spend that was read in full.
    private func doubts(about spend: EmailSpend, _ email: BankEmail) -> Set<EmailReading.Doubt> {
        var doubts: Set<EmailReading.Doubt> = []
        if !email.isSenderProven { doubts.insert(.unprovenSender) }
        if spend.source.kind == .other { doubts.insert(.notFromABank) }
        if spend.shop == nil { doubts.insert(.noShop) }
        if let shop = spend.shop, spend.direction == .spent, EmailRules.maybeNotSpending.matches(shop) {
            doubts.insert(.maybeNotSpending)
        }
        let age = spend.day.days(until: Day(email.received, in: zone))
        if !(-1...Self.oldest).contains(age) { doubts.insert(.oddDate) }
        // The shop may be called "Declined by Nature", so its name isn't read for this.
        let rest = EmailText(subject: "", body: email.text).flat
            .replacingOccurrences(of: spend.shop ?? "\n", with: " ")
        if EmailRules.undone.matches(rest) { doubts.insert(.contradiction) }
        return doubts
    }

    // MARK: Words no rule knows

    private struct Payment {
        let amount: EmailAmount
        let isRefund: Bool
        /// Where the amount stands, with the lines around it when the email is a list.
        let words: String
    }

    /// The amounts that the words around them say were paid or returned.
    private func payments(in text: EmailText) -> [Payment] {
        func found(_ words: (Int) -> String) -> [Payment] {
            var payments: [Payment] = []
            for (index, sentence) in text.sentences.enumerated() {
                let near = words(index)
                let isRefund = EmailRules.refund.matches(near)
                guard isRefund || EmailRules.paid.matches(near), !EmailRules.unpaid.matches(near),
                    isRefund || !EmailRules.incoming.matches(near)
                else { continue }
                for found in sentence.amounts where !found.isAside {
                    guard !payments.contains(where: { $0.amount == found.amount }) else { continue }
                    payments.append(Payment(amount: found.amount, isRefund: isRefund, words: near))
                }
            }
            return payments
        }
        let own = found { text.sentences[$0].text }
        return own.isEmpty ? found(text.around) : own
    }

    /// No amount in it was paid.
    private func unpaid(
        _ email: BankEmail, _ sender: EmailSender, _ text: EmailText, _ isSteering: Bool
    ) async -> EmailReading {
        let isBothWays = text.sentences.contains {
            !$0.amounts.isEmpty && EmailRules.incoming.matches($0.text) && EmailRules.fromOwner.matches($0.text)
                && !EmailRules.unpaid.matches($0.text)
        }
        if isBothWays, sender.kind != .other { return .review(nil, [.maybeNotSpending]) }
        let all = text.subject + ". " + text.flat
        if let reason = EmailRules.others.first(where: { $0.1.matches(all) })?.0 { return .notSpend(reason) }
        // "The annual fee of Rs.590 has been charged": left aside as a fee, but it was paid.
        let isPaidAside = text.sentences.contains {
            !$0.amounts.isEmpty && EmailRules.paid.matches($0.text) && !EmailRules.unpaid.matches($0.text)
        }
        if isPaidAside, sender.kind != .other { return .review(nil, [.unfamiliar]) }
        let amounts = text.sentences.flatMap(\.amounts)
        guard amounts.contains(where: { !$0.isAside }) else {
            // The subject alone can still say that something was paid.
            return EmailText.amounts(in: text.subject).isEmpty || !EmailRules.paid.matches(text.subject)
                ? .notSpend(.noPayment) : .review(nil, [.unfamiliar])
        }
        if EmailRules.offer.matches(all) { return .notSpend(.offer) }
        guard sender.kind != .other else { return .notSpend(.noPayment) }
        guard !isSteering else { return .review(nil, [.steering]) }
        let answer = await model?.answer(about: excerpt(text))
        return answer?.kind == .neither ? .notSpend(.model) : .review(nil, [.unfamiliar])
    }

    private func unfamiliar(
        _ email: BankEmail, _ sender: EmailSender, _ text: EmailText, _ payment: Payment, _ isSteering: Bool
    ) async -> EmailReading {
        // The date beside the amount, or the only one in the email.
        let near = Set(EmailText.days(in: payment.words))
        let days = near.isEmpty ? Set(EmailText.days(in: text.flat)) : near
        let arrived = Day(email.received, in: zone)
        var spend = EmailSpend(
            amount: payment.amount, direction: payment.isRefund ? .refund : .spent, day: days.first ?? arrived,
            isDayPrinted: !days.isEmpty, received: email.received,
            digits: EmailText.digits(in: payment.words) ?? EmailText.digits(in: text.flat),
            reference: EmailText.reference(in: text.flat), isUPI: EmailText.isUPI(text.flat),
            stamp: EmailText.stamp(in: payment.words), source: sender, emails: [email.id])
        var doubts: Set<EmailReading.Doubt> = []
        if days.count > 1 {
            spend.day = arrived
            spend.isDayPrinted = false
            doubts.insert(.oddDate)
        }

        if isSteering {
            doubts.insert(.steering)
        } else if sender.kind == .other {
            // A shop's receipt. The shop is whoever sent it, unless that claims to be a bank.
            spend.shop = sender.name.lowercased().contains("bank") ? nil : EmailRules.shop(sender.name)
        } else if EmailRules.withdrawal.matches(payment.words) {
            spend.shop = "ATM"
        } else if let answer = await model?.answer(about: excerpt(text)) {
            spend.reader = .model
            let kind: EmailAnswer.Kind = payment.isRefund ? .refund : .spent
            if answer.kind != kind || EmailText.amount(in: answer.amount) != payment.amount {
                doubts.insert(.disagreement)
            }
            spend.shop = checked(answer.shop, near: payment.amount, in: text)
        } else {
            doubts.insert(.unfamiliar)
        }
        doubts.formUnion(self.doubts(about: spend, email))
        return doubts.isEmpty ? .spend(spend) : .review(spend, doubts)
    }

    // MARK: The model's words

    /// The sentences around the amounts, without long numbers: a reference or a phone number says nothing about the shop.
    private func excerpt(_ text: EmailText) -> String {
        var kept: Set<Int> = []
        for (index, sentence) in text.sentences.enumerated() where !sentence.amounts.isEmpty {
            kept.formUnion([max(0, index - 1), index, min(text.sentences.count - 1, index + 1)])
        }
        let words = ([text.subject] + kept.sorted().map { text.sentences[$0].text }).joined(separator: "\n")
        return String(Self.longNumber.removed(from: words, with: "#").prefix(1_200))
    }

    private static let longNumber = TextPattern(#"\d{6,}"#)

    /// The shop as the email prints it. Nil unless it is there, word for word, near the amount, and is a name.
    private func checked(_ shop: String, near amount: EmailAmount, in text: EmailText) -> String? {
        guard let shop = EmailRules.shop(shop), shop.count >= 2, shop.count <= 60 else { return nil }
        let words = shop.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
        guard !words.allSatisfy(Self.plainWords.contains) else { return nil }
        let place = TextPattern(
            #"(?<![\p{L}\p{N}])"# + NSRegularExpression.escapedPattern(for: shop) + #"(?![\p{L}\p{N}])"#)
        let amounts = TextPattern(EmailText.amount).all(in: text.flat)
            .filter { EmailText.amount(in: $0.whole) == amount }.map(\.range)
        for match in place.all(in: text.flat) {
            for range in amounts {
                let gap =
                    match.range.lowerBound >= range.upperBound
                    ? text.flat[range.upperBound..<match.range.lowerBound].count
                    : match.range.upperBound <= range.lowerBound
                        ? text.flat[match.range.upperBound..<range.lowerBound].count : Self.shopReach
                if gap < Self.shopReach { return match.whole }
            }
        }
        return nil
    }

    /// Words every bank's email has. A name made of only these isn't a shop's.
    private static let plainWords: Set<String> = Set(
        """
        a account ac alert amount an at atm autopay axis bank card cardholder cash credit customer date dear debit first \
        from greetings hdfc icici idfc india indian info kotak merchant money my name no none not of payment purchase \
        rs sbi shop state store successful the to transaction unknown upi vpa you your
        """.split { $0.isWhitespace }.map(String.init))
}
