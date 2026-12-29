import Foundation

/// What the Add sheet does to the page.
nonisolated extension Overview {
    /// A cash expense also comes off the cash that was counted.
    mutating func addExpense(_ expense: Expense, isCash: Bool = false) {
        spending.add(expense)
        guard isCash,
            let index = things.firstIndex(where: { $0.countedOn.map { expense.date >= $0 } ?? false })
        else { return }
        things[index].value.minorUnits = max(things[index].value.minorUnits - expense.amount.minorUnits, 0)
        things[index].isEstimate = true
    }

    /// Counting the cash in one place again replaces the old count.
    mutating func setCash(_ amount: Money, keptIn place: String) {
        let place = place.isEmpty ? "Purse" : place
        let cash = Holding(
            id: "cash-\(place.lowercased())", name: "Cash", source: "\(place), counted \(today.short)", value: amount,
            countedOn: today)
        if let index = things.firstIndex(where: { $0.id == cash.id }) {
            things[index] = cash
        } else {
            things.append(cash)
        }
    }

    /// Valued at what it is insured for, or at what was paid until that is known.
    mutating func addCar(_ name: String, paid: Money, bought: Day?, insuredFor: Money?) {
        let name = name.isEmpty ? "Car" : name
        things.append(
            Holding(
                id: UUID().uuidString, name: name,
                source: insuredFor == nil ? "What you paid" : "From insurance, \(today.short)",
                value: insuredFor ?? paid, isEstimate: true))
        countPurchase(name, paid, on: bought)
    }

    /// Net worth counts what was paid. The estimate is shown beside it.
    mutating func addLand(in place: String, paid: Money, bought: Day?, worthNow: Money?) {
        let name = place.isEmpty ? "Land" : "Land, \(place)"
        things.append(
            Holding(
                id: UUID().uuidString, name: name, source: "What you paid, all costs", value: paid,
                detail: worthNow.map { "Estimate " + $0.text(estimate: true) }))
        countPurchase(name, paid, on: bought)
    }

    mutating func addLoan(_ name: String, left: Money, terms: LoanTerms) {
        loans.append(
            Holding(
                id: UUID().uuidString, name: name.isEmpty ? "Loan" : name,
                source: "Next EMI \(today.next(dayOfMonth: terms.paidOn).short)", value: left,
                detail: terms.emi.map { "EMI " + $0.text }, loan: terms))
    }

    /// Buying a car or land counts in that month's spending (owner, 29 Dec 2026). A month the page doesn't show is left
    /// alone.
    private mutating func countPurchase(_ name: String, _ paid: Money, on day: Day?) {
        guard let day, spending.months.contains(where: { $0.month == day.yearMonth }) else { return }
        spending.add(
            Expense(id: UUID().uuidString, merchant: name, category: .bigPurchase, date: day, amount: paid))
    }
}
