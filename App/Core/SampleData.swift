import Foundation

/// Made-up data, the only data in the app until the server exists. No figure here is anyone's.
nonisolated extension Overview {
    static let sample = Overview(
        today: Day(2026, 12, 29),
        changeThisMonth: .rupees(41_300),
        cards: [
            CreditCard(
                id: "regalia", name: "Regalia Gold", network: .mastercardWorld, lastFour: "4021", due: .rupees(18_460),
                dueDate: Day(2027, 1, 12),
                statementDate: Day(2026, 12, 23), art: .regaliaGold),
            CreditCard(
                id: "millennia", name: "Millennia", network: .visaSignature, lastFour: "7718", due: .rupees(6_240),
                dueDate: Day(2027, 1, 18),
                statementDate: Day(2026, 12, 26), art: .millennia),
            CreditCard(
                id: "swiggy", name: "Swiggy", network: .mastercardWorld, lastFour: "3305", due: .rupees(2_380),
                dueDate: Day(2027, 1, 21),
                statementDate: Day(2026, 12, 27), art: .swiggy),
        ],
        banks: [
            BankAccount(
                id: "hdfc", bank: .hdfc, name: "HDFC Bank", source: "From alerts, 29 Dec", balance: .rupees(184_200),
                isEstimate: true, detail: "·· 5530"),
            BankAccount(
                id: "icici", bank: .icici, name: "ICICI Bank", source: "From alerts, 29 Dec", balance: .rupees(62_450),
                isEstimate: true, detail: "·· 9127"),
            BankAccount(
                id: "wise", bank: .wise, name: "Wise", source: "File added 20 Dec", balance: .rupees(57_600),
                detail: Money.dollars(640).text),
        ],
        spending: Spending(
            months: [
                .init(month: YearMonth(year: 2026, month: 7), spent: .rupees(52_000)),
                .init(month: YearMonth(year: 2026, month: 8), spent: .rupees(47_000)),
                .init(month: YearMonth(year: 2026, month: 9), spent: .rupees(61_000)),
                .init(month: YearMonth(year: 2026, month: 10), spent: .rupees(58_000)),
                .init(month: YearMonth(year: 2026, month: 11), spent: .rupees(54_100)),
                .init(month: YearMonth(year: 2026, month: 12), spent: .rupees(48_320)),
            ],
            expenses: [
                Expense(
                    id: "1", merchant: "Swiggy", category: .food, paidWith: "Google Pay", isUPI: true,
                    date: Day(2026, 12, 29), amount: .rupees(486)),
                Expense(
                    id: "2", merchant: "BigBasket", category: .groceries, paidWith: "Regalia Gold", cardID: "regalia",
                    date: Day(2026, 12, 29), amount: .rupees(1_932)),
                Expense(
                    id: "3", merchant: "Chennai Metro", category: .travel, isUPI: true, date: Day(2026, 12, 28),
                    amount: .rupees(200)),
                Expense(
                    id: "4", merchant: "Apollo Pharmacy", category: .health, paidWith: "PhonePe", isUPI: true,
                    date: Day(2026, 12, 28), amount: .rupees(648)),
                Expense(
                    id: "5", merchant: "Airtel", category: .bills, paidWith: "Millennia", cardID: "millennia",
                    date: Day(2026, 12, 27), amount: .rupees(1_179)),
                Expense(
                    id: "6", merchant: "Croma", category: .shopping, paidWith: "Regalia Gold", cardID: "regalia",
                    date: Day(2026, 12, 24), amount: .rupees(6_499)),
                Expense(
                    id: "7", merchant: "Indian Oil", category: .fuel, paidWith: "Regalia Gold", cardID: "regalia",
                    date: Day(2026, 12, 22), amount: .rupees(2_500)),
                Expense(
                    id: "8", merchant: "Swiggy", category: .food, paidWith: "Swiggy card", cardID: "swiggy",
                    date: Day(2026, 12, 21), amount: .rupees(612)),
                Expense(
                    id: "9", merchant: "Saravana Bhavan", category: .food, paidWith: "Regalia Gold", cardID: "regalia",
                    date: Day(2026, 12, 19), amount: .rupees(1_240)),
                Expense(
                    id: "10", merchant: "Swiggy", category: .food, paidWith: "Swiggy card", cardID: "swiggy",
                    date: Day(2026, 12, 16), amount: .rupees(354)),
                Expense(
                    id: "11", merchant: "Myntra", category: .shopping, paidWith: "Regalia Gold", cardID: "regalia",
                    date: Day(2026, 12, 14), amount: .rupees(2_899)),
                Expense(
                    id: "12", merchant: "ACT Fibernet", category: .bills, paidWith: "Regalia Gold", cardID: "regalia",
                    date: Day(2026, 12, 10), amount: .rupees(1_770)),
                Expense(
                    id: "13", merchant: "Swiggy", category: .food, paidWith: "Swiggy card", cardID: "swiggy",
                    date: Day(2026, 12, 8), amount: .rupees(729)),
                Expense(
                    id: "16", merchant: "Electricity", category: .bills, paidWith: "HDFC Bank",
                    date: Day(2026, 12, 6), amount: .rupees(4_772)),
                Expense(
                    id: "14", merchant: "Decathlon", category: .shopping, paidWith: "Regalia Gold", cardID: "regalia",
                    date: Day(2026, 12, 4), amount: .rupees(4_500)),
                Expense(
                    id: "17", merchant: "Rent", category: .bills, paidWith: "HDFC Bank", date: Day(2026, 12, 1),
                    amount: .rupees(18_000)),
                Expense(
                    id: "18", merchant: "BookMyShow", category: .entertainment, paidWith: "Regalia Gold",
                    cardID: "regalia",
                    date: Day(2026, 11, 29), amount: .rupees(1_200)),
                Expense(
                    id: "15", merchant: "Swiggy", category: .food, paidWith: "Swiggy card", cardID: "swiggy",
                    date: Day(2026, 11, 28), amount: .rupees(540)),
                Expense(
                    id: "19", merchant: "Apollo Pharmacy", category: .health, paidWith: "Regalia Gold",
                    cardID: "regalia",
                    date: Day(2026, 11, 27), amount: .rupees(851)),
                Expense(
                    id: "20", merchant: "IRCTC", category: .travel, paidWith: "Regalia Gold", cardID: "regalia",
                    date: Day(2026, 11, 25), amount: .rupees(3_500)),
                Expense(
                    id: "21", merchant: "Amazon", category: .shopping, paidWith: "Regalia Gold", cardID: "regalia",
                    date: Day(2026, 11, 20), amount: .rupees(2_340)),
                Expense(
                    id: "22", merchant: "Shell", category: .fuel, paidWith: "Regalia Gold", cardID: "regalia",
                    date: Day(2026, 11, 16), amount: .rupees(2_000)),
                Expense(
                    id: "23", merchant: "Blinkit", category: .groceries, paidWith: "Regalia Gold", cardID: "regalia",
                    date: Day(2026, 11, 11), amount: .rupees(684)),
                Expense(
                    id: "24", merchant: "Lenskart", category: .health, paidWith: "Regalia Gold", cardID: "regalia",
                    date: Day(2026, 11, 6), amount: .rupees(3_200)),
                Expense(
                    id: "25", merchant: "Netflix", category: .entertainment, paidWith: "Regalia Gold",
                    cardID: "regalia",
                    date: Day(2026, 11, 2), amount: .rupees(649)),
            ]),
        investments: [
            Holding(id: "mf", name: "Mutual funds", source: "Prices from 28 Dec", value: .rupees(985_000)),
            Holding(
                id: "us", name: "US stocks", source: "$7,000 at ₹90.00, 9:00 am", sourceShowsAmount: true,
                value: .rupees(630_000)),
            Holding(
                id: "epf", name: "EPF", source: "Calculated at 8.25%", value: .rupees(520_000), isEstimate: true),
            Holding(id: "in", name: "Indian stocks", source: "Statement, 30 Nov", value: .rupees(412_000)),
            Holding(id: "ppf", name: "PPF", source: "Calculated at 7.1%", value: .rupees(365_000), isEstimate: true),
            Holding(id: "nps", name: "NPS", source: "Prices from 28 Dec", value: .rupees(240_000)),
            Holding(
                id: "fd", name: "Fixed deposits", source: "2 deposits, next matures 14 Mar", value: .rupees(200_000)),
        ],
        things: [
            Holding(
                id: "land", name: "Land", source: "What you paid, all costs", value: .rupees(2_400_000),
                detail: "Estimate " + Money.rupees(2_950_000).text(estimate: true)),
            Holding(
                id: "car", name: "Car", source: "From insurance, March 2026", value: .rupees(840_000), isEstimate: true),
        ],
        loans: [
            Holding(
                id: "carloan", name: "Car loan", source: "Next EMI 5 Jan", value: .rupees(410_000), isEstimate: true,
                detail: "EMI " + Money.rupees(14_200).text)
        ],
        reviews: [
            ReviewItem(
                id: "a", from: "HDFC Bank", date: Day(2026, 12, 28), question: .missingName, amount: .rupees(1_250)),
            ReviewItem(id: "b", from: "ICICI Bank", date: Day(2026, 12, 26), question: .lockedStatement),
            ReviewItem(
                id: "c", from: "Wise", date: Day(2026, 12, 20), question: .direction, amount: .dollars(120),
                inRupees: .rupees(10_800)),
            ReviewItem(
                id: "d", from: "HDFC Bank", date: Day(2026, 12, 18), question: .ownAccount, amount: .rupees(5_000)),
        ],
        notes: LedgerNotes(
            bank: .init(
                text: "From alerts, 29 Dec. Wise from a file added 20 Dec, \(Money.dollars(640).text).",
                short: "from alerts on 29 Dec", showsAmount: true),
            investments: .init(
                text: "Prices from 28 Dec. EPF and PPF are calculated.", short: "prices from 28 Dec"),
            things: .init(
                text: "Land at what you paid. Estimate today \(Money.rupees(2_950_000).text(estimate: true)). "
                    + "Car from its insurance, March 2026.",
                short: "land and car", showsAmount: true),
            loans: .init(
                text: "Next EMI 5 Jan, \(Money.rupees(14_200).text).", short: "next EMI on 5 Jan", showsAmount: true)))
}
