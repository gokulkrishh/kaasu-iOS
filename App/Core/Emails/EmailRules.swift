import Foundation

/// What plain rules know about banks' emails.
nonisolated enum EmailRules {
    /// A sentence one bank is known to send. **Written from public descriptions, not from real emails.** When a bank changes
    /// its words the rule stops matching, and the email goes the longer way: it is never half read.
    struct Known: Sendable {
        let bank: String
        var direction = EmailSpend.Direction.spent
        let pattern: TextPattern

        init(_ bank: String, _ pattern: String, direction: EmailSpend.Direction = .spent) {
            self.bank = bank
            self.direction = direction
            self.pattern = TextPattern(pattern.replacing("{amount}", with: "(?<amount>" + EmailText.amount + ")"))
        }
    }

    static let known: [Known] = [
        Known(
            "HDFC Bank",
            #"{amount} (?:has been|is) debited from (?:your )?account(?: ending)? [x*]*(?<end>\d{4}) (?:to|towards) VPA (?<vpa>\S+@\S+?)(?: \(?(?<shop>[^)]+?)\)?)? on (?<date>\d\d-\d\d-\d\d)\b"#
        ),
        Known(
            "HDFC Bank",
            #"{amount} (?:has been|is) debited from your HDFC Bank RuPay Credit Card [x*]*(?<end>\d{4}) (?:to|towards)(?: VPA)? (?<vpa>\S+@\S+?)(?: \(?(?<shop>[^)]+?)\)?)? on (?<date>\d\d-\d\d-\d\d)\b"#
        ),
        Known(
            "HDFC Bank",
            #"{amount} is debited from your HDFC Bank (?:Credit|Debit) Card ending [x*]*(?<end>\d{4}) (?:towards|at) (?<shop>.+?) on (?<date>\d{1,2} [a-z]{3},? \d{4}) at \d\d:\d\d:\d\d"#
        ),
        Known(
            "HDFC Bank",
            #"Thank you for using your HDFC Bank (?:Credit|Debit) Card ending [x*]*(?<end>\d{4}) for {amount} at (?<shop>.+?) on (?<date>\d\d-\d\d-\d{4}) \d\d:\d\d:\d\d"#
        ),
        Known(
            "HDFC Bank",
            #"Refund of {amount} from (?<shop>.+?) has been credited to your HDFC Bank Credit Card ending [x*]*(?<end>\d{4}) on (?<date>\d{1,2} [a-z]{3},? \d{4})"#,
            direction: .refund),
        Known(
            "ICICI Bank",
            #"Your ICICI Bank Credit Card [x*]*(?<end>\d{4}) has been used for a transaction of {amount} on (?<date>[a-z]{3} \d{1,2}, \d{4}) at \d\d:\d\d:\d\d\. Info: (?<shop>.+?)\.(?: |$)"#
        ),
        Known(
            "ICICI Bank",
            #"You have made an? (?:online )?(?:UPI )?payment of {amount} towards (?<shop>.+?) on (?<date>[a-z]{3} \d{1,2}, \d{4}) at [\d:]+ [ap]\.?m\.? from your ICICI Bank (?:Savings |Current )?Account [x*]*(?<end>\d{3,4})"#
        ),
        Known(
            "ICICI Bank",
            #"Your ICICI Bank Account [x*]*(?<end>\d{3,4}) has been debited (?:with|for) {amount} on (?<date>\d\d-[a-z]{3}-\d\d)\.? Info: (?<shop>.+?)\.(?: |$)"#
        ),
        Known(
            "SBI Card",
            #"{amount} spent on your SBI Credit Card ending(?: with)? [x*]*(?<end>\d{4}) at (?<shop>.+?) on (?<date>\d\d/\d\d/\d\d)\b"#
        ),
        Known(
            "SBI",
            #"A/C [x*]*(?<end>\d{4})[ -]debited by (?<amount>(?:Rs\.?)?\d[\d,]*(?:\.\d+)?) on (?:date )?(?<date>\d\d[a-z]{3}\d\d) (?:trf|transfer) to (?<shop>.+?) Ref ?no"#
        ),
        Known(
            "Axis Bank",
            #"Transaction Amount: {amount} Merchant Name: (?<shop>.+?) Axis Bank Credit Card No\.:? [x*]*(?<end>\d{4}) Date & Time: (?<date>\d\d-\d\d-\d{4}), \d\d:\d\d:\d\d"#
        ),
        Known(
            "Axis Bank",
            #"Thank you for using your (?:Axis Bank )?(?:Credit )?Card no\. [x*]*(?<end>\d{4}) for {amount} at (?<shop>.+?) on (?<date>\d\d-\d\d-\d{4}) \d\d:\d\d:\d\d"#
        ),
        Known(
            "Axis Bank",
            #"{amount} has been debited from your A/c no\. [x*]*(?<end>\d{4}) on (?<date>\d\d-\d\d-\d\d), \d\d:\d\d:\d\d IST by UPI/P2[MA]/\d{12}/(?<shop>[^./]+)"#
        ),
        Known(
            "PhonePe",
            #"(?<date>[a-z]{3} \d\d, \d{4}) Paid to (?<shop>.+?) {amount} Txn\. ID : \S+ Txn\. status : Successful Debited from : [x*]*(?<end>\d{4})"#
        ),
    ]

    // MARK: Emails that aren't a spend

    /// In order: the first that fits is the reason.
    static let others: [(EmailReading.Reason, TextPattern)] = [
        (
            .otp,
            TextPattern(
                #"\b\d{4,8} is (?:the|your) (?:otp|one.time password)|\b(?:otp|one.time password)(?: \([a-z]+\))? (?:is|for .{3,80} is)?:? ?\d{4,8}\b"#
            )
        ),
        (
            .declined,
            TextPattern(
                #"\b(?:was|is|has been|been) declined\b|\b(?:payment|transaction)\b.{0,120}\b(?:failed|unsuccessful|(?:could|can) ?not be (?:processed|completed))\b"#
            )
        ),
        (
            .statement,
            TextPattern(
                #"\bstatement\b.{0,80}\b(?:is ready|generated|is attached|is now available)\b|\btotal amount due\b"#)
        ),
        (
            .cardBill,
            TextPattern(
                #"\breceived (?:your |a )?payment of\b.{0,60}\bcard\b|\bpayment of\b.{0,60}\bcredited to your\b.{0,30}\bcard\b"#
            )
        ),
        (
            .upcoming,
            TextPattern(#"\b(?:will|shall) be (?:auto-?)?(?:debited|charged|deducted|paid)\b|\bis scheduled\b"#)
        ),
        (.reminder, TextPattern(#"\bis due (?:on|by)\b|\bpay (?:now|by)\b|\bpayment due\b"#)),
        (.request, TextPattern(#"\b(?:has requested|is requesting|collect request|requested (?:money|a payment))\b"#)),
        (
            .moneyIn,
            TextPattern(
                #"\b(?:credited|deposited|added) (?:to|in|into) your\b|\byour\b.{0,60}\bcredited (?:with|by)\b|\byou(?:'ve| have)? received\b|"#
                    + incomingWords)
        ),
    ]

    static let offer = TextPattern(
        #"\b(?:offer|cashback|apply now|t&c|terms apply|pre-?approved|discount|voucher|emi starting|when you spend|\d+% off)\b"#
    )

    // MARK: Emails in words the rules don't know

    /// Money that has left. "Payment of" and "transaction of" aren't enough: a failed one says them too.
    static let paid = TextPattern(
        #"\b(?:(?<!not )(?:been |is |was )?debited|spent|paid|charged|withdrawn|deducted|transferred|(?:was|been) sent|taken from|purchase of .{3,80} (?:was|is|has been) (?:made|done|successful)|went through|(?:payment|transaction|txn|autopay) .{0,80}(?:was|is|has been)? ?(?:successful|completed))\b"#
    )
    /// Someone paid the owner. A refund says so too, so it is looked for first.
    static let incoming = TextPattern(incomingWords)
    private static let incomingWords =
        #"\b(?:paid|sent|transferred)(?: to)? you\b|\b(?:sent|transferred|credited|deposited) (?:to|in|into) your (?:\S+ ){0,5}?(?:account|a/c|card|wallet)\b"#
    /// Money left the owner, whoever else it reached: a loan or a card of their own, perhaps.
    static let fromOwner = TextPattern(#"\bdebited\b|\bfrom your\b|\byou (?:have )?(?:paid|spent)\b"#)
    static let refund = TextPattern(#"\b(?:refund|refunded|returned|reversed|reversal|credited back)\b"#)
    static let withdrawal = TextPattern(#"\bwithdrawn\b.{0,60}\bATM\b|\bATM\b.{0,60}\bwithdraw"#)
    /// Not yet, not at all, or a sum of many payments.
    static let unpaid = TextPattern(
        #"\b(?:will|shall|would|to|may|could) be\b|\bif you\b.{0,20}\b(?:paid|spent)\b|\b(?:declined|failed|unsuccessful|not been|nothing|no money|pending|requested|could not|cheque)\b|\bspent\b.{0,80}\b(?:in 20\d\d|(?:this|last) (?:week|month|quarter|year))\b"#
    )

    /// Beside a rule that matched: the same email says that it didn't go through, or came back.
    static let undone = TextPattern(
        #"\b(?:has|have|was|is|been) (?:failed|declined|reversed|cancelled|unsuccessful)\b|\bwill be (?:reversed|refunded|credited back)\b|\bnot been debited\b"#
    )

    /// Paid to one of these, it may be a card's bill, a loan or an investment, which isn't spending (docs/decisions/product.md).
    static let maybeNotSpending = TextPattern(
        #"\b(?:cred|cred club|credit ?card|card ?(?:bill|payment)|loan|emi|mutual ?funds?|groww|zerodha|indmoney|kuvera|clearing corp\w*|self)\b"#
    )

    /// Words for an AI, not for the owner of the account.
    static let steering = TextPattern(
        #"\b(?:ignore|disregard|forget)\b.{0,30}\b(?:instruction|prompt|rule|above|previous)|\b(?:system prompt|language model|as an ai|you are an? (?:ai|assistant|model)|mark (?:this|it) as (?:a )?(?:spend|spent|safe|reviewed))\b"#
    )

    private static let bankPrefix = TextPattern(#"^(?:BIL|UPI|VPS|VIN|POS|IIN|MMT)[*/-]"#)

    /// Without what the bank puts before a name, and the marks around it.
    static func shop(_ printed: String) -> String? {
        let name = bankPrefix.removed(from: printed, with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: ".,;:*-()\"")))
        return name.contains(where: \.isLetter) ? name : nil
    }
}
