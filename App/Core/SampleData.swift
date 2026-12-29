import Foundation

/// Made-up data, the only data in the app until the server exists. No figure here is anyone's.
nonisolated extension Overview {
    static let sample = Overview(
        changeThisMonth: .rupees(41_300),
        cards: [
            CreditCard(
                id: "regalia", name: "Regalia Gold", lastFour: "4021", due: .rupees(18_460), dueDate: "12 Jan",
                art: .regaliaGold),
            CreditCard(
                id: "millennia", name: "Millennia", lastFour: "7718", due: .rupees(6_240), dueDate: "18 Jan",
                art: .millennia),
            CreditCard(
                id: "swiggy", name: "Swiggy", lastFour: "3305", due: .rupees(2_380), dueDate: "21 Jan", art: .swiggy),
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
            monthName: "December", previousMonthName: "November",
            months: [
                .init(id: "Jul", spent: .rupees(52_000)), .init(id: "Aug", spent: .rupees(47_000)),
                .init(id: "Sep", spent: .rupees(61_000)), .init(id: "Oct", spent: .rupees(58_000)),
                .init(id: "Nov", spent: .rupees(54_100)), .init(id: "Dec", spent: .rupees(48_320)),
            ],
            expenses: [
                Expense(
                    id: "1", merchant: "Swiggy", category: "Food", paidWith: "Google Pay", isUPI: true, day: "Today",
                    amount: .rupees(486)),
                Expense(
                    id: "2", merchant: "BigBasket", category: "Groceries", paidWith: "Regalia Gold", day: "Today",
                    amount: .rupees(1_932)),
                Expense(
                    id: "3", merchant: "Chennai Metro", category: "Travel", isUPI: true, day: "Yesterday",
                    amount: .rupees(200)),
                Expense(
                    id: "4", merchant: "Apollo Pharmacy", category: "Health", paidWith: "PhonePe", isUPI: true,
                    day: "Yesterday", amount: .rupees(648)),
                Expense(
                    id: "5", merchant: "Airtel", category: "Bills", paidWith: "Millennia", day: "27 Dec",
                    amount: .rupees(1_179)),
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
        ])
}
