import SwiftUI

/// Adds what no email says: a cash expense, cash, a car, land or a loan.
struct AddView: View {
    nonisolated private enum Kind: String, CaseIterable, Identifiable, Sendable {
        case expense = "Expense"
        case cash = "Cash"
        case car = "Car"
        case land = "Land"
        case loan = "Loan"

        var id: Self { self }
    }

    @Binding var overview: Overview
    let lock: AppLock
    var added: () -> Void = {}

    @State private var kind = Kind.expense
    /// What is typed is kept for each kind, so a look at another one loses nothing.
    @State private var amounts: [Kind: String] = [:]
    @State private var names: [Kind: String] = [:]
    @State private var second: [Kind: String] = [:]
    @State private var bought: [Kind: Date] = [:]
    @State private var pickedCategory: Category?
    @State private var paidWith = Payment.cash
    @State private var date: Date
    @State private var payDay = 5
    @State private var interest = ""
    @FocusState private var amountIsFocused: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(overview: Binding<Overview>, lock: AppLock, added: @escaping () -> Void = {}) {
        _overview = overview
        self.lock = lock
        self.added = added
        _date = State(initialValue: overview.wrappedValue.today.date)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    Picker("What to add", selection: $kind) {
                        ForEach(Kind.allCases) { Text($0.rawValue) }
                    }
                    .pickerStyle(.segmented)
                    .controlSize(.extraLarge)
                    VStack(spacing: 4) {
                        Text(question)
                            .font(.subheadline)
                            .foregroundStyle(Color(.inkSoft))
                            .accessibilityHidden(true)
                        RupeeField(label: question, text: text($amounts), prompt: "₹0", alignment: .center)
                            .font(.system(.largeTitle, weight: .bold))
                            .focused($amountIsFocused)
                    }
                    .padding(.vertical, 8)
                    VStack(spacing: 0) { fields }.pageCard()
                    Text(note)
                        .font(.footnote)
                        .foregroundStyle(Color(.inkSoft))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                        .padding(.top, -10)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(Color(.page))
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Add")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if lock.isLocked {
                    UnlockBar(lock: lock)
                } else {
                    MainButton(save, action: add).disabled(!canSave).padding(.horizontal, 16)
                }
            }
        }
        .onAppear { amountIsFocused = true }
    }

    // MARK: Fields

    @ViewBuilder private var fields: some View {
        switch kind {
        case .expense:
            FieldRow("For") { words("For", "Tea and snacks") }
            RowLine()
            FieldRow("Category") {
                Picker("Category", selection: category) {
                    ForEach(Category.allCases) { Text($0.rawValue) }
                }
            }
            RowLine()
            FieldRow("Paid with") {
                Picker("Paid with", selection: $paidWith) {
                    ForEach(Payment.all(overview.cards)) { Text($0.name).tag($0) }
                }
            }
            RowLine()
            FieldRow("Date") { DatePicker("Date", selection: $date, in: ...latest, displayedComponents: .date) }
        case .cash:
            FieldRow("Kept in") { words("Kept in", "Purse") }
            RowLine()
            FieldRow("Counted on") { Text("Today") }
        case .car:
            FieldRow("Car") { words("Car", "Make and model") }
            RowLine()
            boughtRow
            RowLine()
            FieldRow("Insured for") { rupees("Insured for", "From your policy") }
        case .land:
            FieldRow("Where") { words("Where", "Town or area") }
            RowLine()
            boughtRow
            RowLine()
            FieldRow("Worth now") { rupees("Worth now", "Your estimate") }
        case .loan:
            FieldRow("Loan") { words("Loan", "Car loan") }
            RowLine()
            FieldRow("EMI") { rupees("EMI", "₹0") }
            RowLine()
            FieldRow("Paid on") {
                Picker("Paid on", selection: $payDay) {
                    ForEach(1...31, id: \.self) { Text("Day \($0)") }
                }
            }
            RowLine()
            FieldRow("Interest") {
                TextField("Interest, % a year", text: $interest, prompt: Text("% a year")).keyboardType(.decimalPad)
                    .accessibilityLabel("Interest, % a year")
            }
        }
    }

    private func words(_ name: String, _ prompt: String) -> some View {
        TextField(name, text: text($names), prompt: Text(prompt)).accessibilityLabel(name)
    }

    private func rupees(_ name: String, _ prompt: String) -> some View {
        RupeeField(label: name, text: text($second), prompt: prompt)
    }

    /// Empty until the owner picks a day, since a day this month counts the purchase in this month's spending.
    private var boughtRow: some View {
        FieldRow("Bought") {
            if let day = bought[kind] {
                DatePicker(
                    "Bought",
                    selection: Binding {
                        day
                    } set: {
                        bought[kind] = $0
                    }, in: ...latest, displayedComponents: .date)
            } else {
                SmallButton("Choose a date") { bought[kind] = latest }
            }
        }
    }

    // MARK: Words

    private var question: String {
        switch kind {
        case .expense: "How much?"
        case .cash: "Cash you have now"
        case .car: "What you paid"
        case .land: "What you paid, all costs"
        case .loan: "Left to pay"
        }
    }

    private var note: String {
        let about =
            switch kind {
            case .expense: "The category is picked for you. Tap to change it. "
            case .cash: "Cash expenses you add come off this. "
            case .car: "Today’s value comes from your insurance policy. "
            case .land: "Your net worth uses what you paid, not the estimate. "
            case .loan: ""
            }
        return about + "For now, what you add is cleared when kaasu closes."
    }

    private var save: String { kind == .cash ? "Save cash" : "Add \(kind.rawValue.lowercased())" }

    // MARK: Saving

    private var latest: Date { overview.today.date }
    private var amount: Money? { RupeeInput.money(amounts[kind] ?? "") }
    private var name: String { (names[kind] ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
    private var canSave: Bool { amount != nil && (kind != .expense || !name.isEmpty) }

    private var category: Binding<Category> {
        Binding {
            pickedCategory ?? .guess(for: names[.expense] ?? "")
        } set: {
            pickedCategory = $0
        }
    }

    private func text(_ texts: Binding<[Kind: String]>) -> Binding<String> {
        let kind = kind
        return Binding {
            texts.wrappedValue[kind] ?? ""
        } set: {
            texts.wrappedValue[kind] = $0
        }
    }

    private func add() {
        guard let amount else { return }
        let other = RupeeInput.money(second[kind] ?? "")
        let day = bought[kind].map { Day(date: $0) }
        withAnimation(reduceMotion ? nil : .snappy) {
            switch kind {
            case .expense:
                overview.addExpense(
                    Expense(
                        id: UUID().uuidString, merchant: name, category: category.wrappedValue, paidWith: paidWith.name,
                        isUPI: paidWith.isUPI, cardID: paidWith.cardID, date: Day(date: date), amount: amount),
                    isCash: paidWith == .cash)
            case .cash: overview.setCash(amount, keptIn: name)
            case .car: overview.addCar(name, paid: amount, bought: day, insuredFor: other)
            case .land: overview.addLand(in: name, paid: amount, bought: day, worthNow: other)
            case .loan:
                let rate = Double(interest.replacingOccurrences(of: ",", with: "."))
                overview.addLoan(
                    name, left: amount, terms: LoanTerms(emi: other, paidOn: payDay, yearlyInterest: rate))
            }
        }
        added()
        dismiss()
    }
}

/// What an expense was paid with.
nonisolated private struct Payment: Hashable, Identifiable, Sendable {
    let name: String
    var isUPI = false
    var cardID: CreditCard.ID?

    var id: Self { self }

    static let cash = Payment(name: "Cash")

    static func all(_ cards: [CreditCard]) -> [Payment] {
        [cash] + Expense.upiApps.map { Payment(name: $0, isUPI: true) }
            + cards.map { Payment(name: $0.name, cardID: $0.id) }
    }
}
