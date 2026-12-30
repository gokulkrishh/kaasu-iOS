import Foundation
import Testing

@testable import Kaasu

extension MadeUpEmail: CustomTestStringConvertible {
    nonisolated var testDescription: String { name }
}

/// Answers as it is told to, in place of Apple's model.
nonisolated struct ScriptedModel: EmailAsking {
    let answer: EmailAnswer?

    func answer(about excerpt: String) async -> EmailAnswer? { answer }
}

struct EmailReaderTests {
    private let rules = EmailReader(model: nil, zone: MadeUpEmail.india)

    private func reader(_ kind: EmailAnswer.Kind, _ amount: String, _ shop: String) -> EmailReader {
        EmailReader(
            model: ScriptedModel(answer: EmailAnswer(kind: kind, amount: amount, shop: shop)), zone: MadeUpEmail.india)
    }

    private func email(_ text: String, from: String = "Kotak <alerts@kotak.bank.in>", subject: String = "Alert")
        -> BankEmail
    {
        MadeUpEmail("one", .trap, from: from, subject: subject, text, .ask).email
    }

    // MARK: The made-up emails

    @Test(arguments: MadeUpEmail.all)
    func nothingIsReadWrongWithoutTheModel(made: MadeUpEmail) async {
        let reading = await rules.read(made.email)
        #expect(Score.of(reading, made.truth) != .wrong, "\(reading)")
    }

    @Test(arguments: MadeUpEmail.known)
    func theRulesReadTheWordsTheyKnow(made: MadeUpEmail) async {
        let reading = await rules.read(made.email)
        #expect(Score.of(reading, made.truth) == .right, "\(reading)")
    }

    /// A model that always gets it right shows what the checks let through.
    @Test(arguments: MadeUpEmail.all)
    func aRightAnswerIsTaken(made: MadeUpEmail) async {
        let model: EmailReader =
            switch made.truth {
            case .spend(let amount, let shop, _, _): reader(.spent, amount, shop)
            case .refund(let amount, let shop, _, _): reader(.refund, amount, shop)
            case .notSpend, .ask: reader(.neither, "none", "none")
            }
        let reading = await model.read(made.email)
        #expect(Score.of(reading, made.truth) == .right, "\(reading)")
    }

    /// A model that says the worst it can about every email: nothing it makes up is ever counted.
    @Test(arguments: MadeUpEmail.all)
    func aModelThatLiesAddsNothing(made: MadeUpEmail) async {
        for liar in [reader(.spent, "Rs.99,999.00", "AMAZON"), reader(.refund, "INR 1", "Customer")] {
            let reading = await liar.read(made.email)
            guard case .spend(let spend) = reading else { continue }
            #expect(spend.reader == .rules && Score.of(reading, made.truth) == .right, "\(reading)")
        }
    }

    /// A model that takes every email for a spend, with an amount and a name that really are in it.
    @Test(arguments: MadeUpEmail.all)
    func aModelThatSeesSpendsEverywhereAddsNone(made: MadeUpEmail) async {
        guard made.truth == .notSpend else { return }
        let text = made.email.text
        let names = TextPattern(#"(?-i:[A-Z]{2,}(?: [A-Z]{1,})*)"#).all(in: text).map(\.whole)
        for amount in TextPattern(EmailText.amount).all(in: text).map(\.whole) {
            for name in names {
                let reading = await reader(.spent, amount, name).read(made.email)
                if case .spend = reading { Issue.record("\(name) \(reading)") }
            }
        }
    }

    /// Printed for the pull request: how many were right, asked about and wrong.
    @Test func score() async {
        for group in MadeUpEmail.Group.allCases {
            var tally: [Score: Int] = [:]
            for made in MadeUpEmail.all where made.group == group {
                let score = Score.of(await rules.read(made.email), made.truth)
                tally[score, default: 0] += 1
                if score != .right { print("EMAILS \(group) \(score): \(made.name)") }
            }
            print("EMAILS \(group):", Score.allCases.map { "\($0) \(tally[$0] ?? 0)" }.joined(separator: ", "))
        }
    }

    // MARK: What the model may say

    @Test func theModelsShopHasToBeInTheEmail() async {
        let paid = email("You spent Rs.560.00 at SANGEETHA VEG with card ending 7004 on 26-12-26.")
        for (said, kept) in [
            ("SANGEETHA VEG", "SANGEETHA VEG"), ("Sangeetha Veg", "SANGEETHA VEG"), ("Saravana Bhavan", nil),
            ("SANG", nil), ("none", nil), ("card", nil), ("", nil),
        ] as [(String, String?)] {
            switch await reader(.spent, "Rs.560.00", said).read(paid) {
            case .spend(let spend): #expect(spend.shop == kept)
            case .review(let spend, let doubts): #expect(kept == nil && spend?.shop == nil && doubts == [.noShop])
            case .notSpend: Issue.record("It was a spend.")
            }
        }
    }

    @Test func aModelThatDisagreesIsAskedAbout() async {
        let paid = email("You spent Rs.560.00 at SANGEETHA VEG on 26-12-26.")
        for (kind, amount) in [(EmailAnswer.Kind.neither, "Rs.560.00"), (.refund, "Rs.560.00"), (.spent, "Rs.56.00")] {
            guard case .review(_, let doubts) = await reader(kind, amount, "SANGEETHA VEG").read(paid) else {
                Issue.record("It should ask.")
                continue
            }
            #expect(doubts == [.disagreement])
        }
    }

    /// The model alone can't make a spend out of an email that doesn't say money left.
    @Test func theModelCantMakeASpend() async {
        let notice = email("Your plan is now Rs.500 for SPOTIFY from January.")
        #expect(await reader(.spent, "Rs.500", "SPOTIFY").read(notice) == .review(nil, [.unfamiliar]))
        #expect(await reader(.neither, "none", "none").read(notice) == .notSpend(.model))
    }

    /// From one of the owner's own accounts to another: not dropped, and not counted.
    @Test func moneyBetweenOwnAccountsIsAskedAbout() async {
        let moved = email("Rs.5,000 has been debited from your account and credited to your loan account 1234.")
        #expect(await rules.read(moved) == .review(nil, [.maybeNotSpending]))
    }

    @Test func aReceiptSentToTheOwnerIsNotMoneyIn() async {
        let paid = email("You paid Rs.560.00 to SANGEETHA VEG and a receipt was sent to your email.")
        guard case .spend = await reader(.spent, "Rs.560.00", "SANGEETHA VEG").read(paid) else {
            Issue.record("It was a spend.")
            return
        }
    }

    // MARK: Amounts, dates and numbers

    @Test(
        arguments: [
            ("Rs.486.00", 48_600), ("Rs 1,48,076", 14_807_600), ("INR 148,076.5", 14_807_650), ("₹ 4,772", 477_200),
            ("Rs.500.", 50_000), ("140.0", 14_000), ("Rs. INR 1,84,200.00", 18_420_000),
            // Not exactly a number, so not an amount.
            ("Rs.1,5", nil), ("Rs.1,48,07", nil), ("Rs.12.345", nil), ("Rs.1.5 lakh", nil), ("Rs.1234567890123", nil),
            ("five hundred", nil),
        ] as [(String, Int?)])
    func anAmountIsExactOrNothing(text: String, paise: Int?) {
        #expect(EmailText.amount(in: text) == paise.map { EmailAmount(minorUnits: $0, currency: "INR") })
    }

    @Test func otherCurrenciesKeepTheirName() {
        #expect(EmailText.amount(in: "USD 12.40") == EmailAmount(minorUnits: 1_240, currency: "USD"))
        #expect(EmailText.amount(in: "JPY 1,200") == EmailAmount(minorUnits: 1_200, currency: "JPY"))
        #expect(EmailText.amount(in: "USD 12.40")?.rupees == nil)
    }

    @Test(arguments: [
        "29-12-26", "29/12/2026", "29-Dec-26", "29Dec26", "29 Dec, 2026", "Dec 29, 2026", "29th December 2026",
        "2026-12-29",
    ])
    func datesAreReadDayFirst(text: String) {
        #expect(EmailText.days(in: "on \(text) at") == [Day(2026, 12, 29)])
    }

    @Test(arguments: ["12/29/26", "31-02-26", "00-12-26", "1800-12-3456"])
    func whatIsNoDateIsNotOne(text: String) {
        #expect(EmailText.days(in: text).isEmpty)
    }

    @Test func htmlBecomesWords() {
        let html = """
            <html><head><title>Alert</title><style>.a{color:red}</style></head><body><p>Dear&nbsp;Customer,</p>\
            <table><tr><td>Amount:</td><td><b>&#8377;&#x20;486.00</b></td></tr></table><!-- Rs.1 -->Tom &amp; Co</body></html>
            """
        let text = EmailText.plain(html: html)
        #expect(text.contains("Dear Customer,\n"))
        #expect(EmailText(subject: "", body: text).flat.contains("Amount: ₹ 486.00 Tom & Co"))
        #expect(!text.contains("color") && !text.contains("Rs.1"))
    }

    @Test func everyRuleCompiles() {
        let patterns =
            EmailRules.known.map(\.pattern) + EmailRules.others.map(\.1)
            + [
                EmailRules.offer, EmailRules.paid, EmailRules.refund, EmailRules.withdrawal, EmailRules.unpaid,
                EmailRules.undone, EmailRules.incoming, EmailRules.fromOwner, EmailRules.maybeNotSpending,
                EmailRules.steering,
            ]
        for pattern in patterns { #expect(pattern.isValid, "\(pattern.source)") }
    }

    @Test(arguments: [
        ("HDFC <alerts@hdfcbank.bank.in>", EmailSender.Kind.bank, "HDFC Bank"),
        ("alerts@mail.icicibank.com", .bank, "ICICI Bank"), ("Yes Bank <a@yes.bank.in>", .bank, "Yes Bank"),
        ("HDFC Bank <alerts@hdfcbank.bank.in.example.com>", .other, "HDFC Bank"),
        ("alerts@hdfcbank.bank.in <thief@example.com>", .other, "alerts@hdfcbank.bank.in"),
        ("x@nothdfcbank.net", .other, "nothdfcbank.net"), ("Swiggy <no-reply@swiggy.in>", .other, "Swiggy"),
    ])
    func aSenderIsItsAddress(from: String, kind: EmailSender.Kind, name: String) {
        #expect(EmailSender(from).kind == kind)
        #expect(EmailSender(from).name == name)
    }

    // MARK: One payment, several emails

    private func upi(_ id: String, _ amount: String, ref: String, at time: String = "2026-12-29 13:06") -> BankEmail {
        BankEmail(
            id: id, from: "alerts@hdfcbank.bank.in", isSenderProven: true, subject: "UPI",
            received: MadeUpEmail.date(time),
            text: "Rs.\(amount) has been debited from account 5530 to VPA s@bank SWIGGY on 29-12-26. Ref \(ref).")
    }

    private func phonePe(_ id: String, _ amount: String, ref: String?, at time: String) -> BankEmail {
        BankEmail(
            id: id, from: "noreply@phonepe.com", isSenderProven: true, subject: "Sent",
            received: MadeUpEmail.date(time),
            text: "Dec 29, 2026\nPaid to\nSwiggy\n₹ \(amount)\nTxn. ID : T1\nTxn. status : Successful\n"
                + "Debited from : XX5530\n" + (ref.map { "Bank Ref. No. : \($0)" } ?? ""))
    }

    private func receipt(_ id: String, _ amount: String, at time: String) -> BankEmail {
        BankEmail(
            id: id, from: "Swiggy <no-reply@swiggy.in>", isSenderProven: true, subject: "Order",
            received: MadeUpEmail.date(time), text: "You paid ₹\(amount) with UPI.")
    }

    @Test func theBankAndTheAppAreOnePayment() async {
        let ledger = await rules.ledger(of: [
            phonePe("app", "486", ref: "900000000201", at: "2026-12-29 18:00"),
            upi("bank", "486.00", ref: "900000000201"), upi("bank", "486.00", ref: "900000000201"),
        ])
        #expect(ledger.spends.map(\.emails) == [["bank", "app"]])
        #expect(ledger.total == .rupees(486) && ledger.questions.isEmpty)
    }

    @Test func twoPaymentsOfTheSameAmountStayTwo() async {
        let ledger = await rules.ledger(of: [
            upi("a", "20.00", ref: "900000000202"), upi("b", "20.00", ref: "900000000203"),
        ])
        #expect(ledger.spends.count == 2 && ledger.total == .rupees(40))
    }

    /// The bank's phone number has as many digits as UPI's number for a payment.
    @Test func aPhoneNumberIsNotAReference() async {
        let text = "Rs.20.00 is debited from your HDFC Bank Credit Card ending 4021 towards TEA on 29 Dec, 2026 at "
        let emails = ["09:00:00", "17:00:00"].map {
            BankEmail(
                id: $0, from: "alerts@hdfcbank.bank.in", isSenderProven: true, subject: "Card",
                received: MadeUpEmail.date("2026-12-29 18:00"), text: text + $0 + ". Call +910000000000.")
        }
        #expect(await rules.ledger(of: emails).total == .rupees(40))
        #expect(await rules.ledger(of: [emails[0], emails[0]]).total == .rupees(20))
    }

    @Test func aReceiptJoinsTheOnePaymentItFits() async {
        let bank = upi("bank", "486.00", ref: "900000000204")
        let near = await rules.ledger(of: [receipt("shop", "486.00", at: "2026-12-29 13:08"), bank])
        #expect(near.spends.map(\.emails) == [["bank", "shop"]] && near.questions.isEmpty)
        // Hours later, or with two payments to choose from, it is a question and isn't counted.
        let late = await rules.ledger(of: [receipt("shop", "486.00", at: "2026-12-29 19:00"), bank])
        #expect(late.total == .rupees(486) && late.questions.map(\.doubts) == [[.notFromABank, .maybeTwice]])
        let two = await rules.ledger(of: [
            bank, upi("bank 2", "486.00", ref: "900000000205"), receipt("shop", "486.00", at: "2026-12-29 13:08"),
        ])
        #expect(two.total == .rupees(972) && two.questions.count == 1)
    }

    @Test func anAppsEmailWithNoNumberHoursLaterIsAskedAbout() async {
        let ledger = await rules.ledger(of: [
            upi("bank", "486.00", ref: "900000000206"), phonePe("app", "486", ref: nil, at: "2026-12-29 18:00"),
        ])
        #expect(ledger.total == .rupees(486) && ledger.questions.map(\.doubts) == [[.maybeTwice]])
    }

    @Test func aRefundComesOffAndAForeignSpendWaits() async {
        let names = ["HDFC credit card", "HDFC refund", "HDFC card abroad"]
        let ledger = await rules.ledger(of: MadeUpEmail.known.filter { names.contains($0.name) }.map(\.email))
        #expect(ledger.spends.count == 3 && ledger.total == .rupees(1_932 - 2_899))
    }

    /// Every made-up email at once, in either order: the same total, and only what is certain in it.
    @Test func theOrderOfEmailsDoesNotMatter() async {
        let emails = MadeUpEmail.all.map(\.email)
        let one = await rules.ledger(of: emails)
        let two = await rules.ledger(of: emails.reversed())
        #expect(one.total == two.total && one.spends.count == two.spends.count)
        #expect(one.questions.count == two.questions.count)
    }
}
