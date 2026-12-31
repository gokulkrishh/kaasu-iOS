import Foundation

/// What to do with the words typed in a card's search.
///
/// The words as they are come first, as they always have: a shop's name never waits. Only when nothing has them in its name or
/// kind are they read as a phrase, by the rules (`SpendReader`). Only words the rules don't know go to the model on the iPhone,
/// and only to be told what kind of spend they are.
nonisolated enum SpendSearch: Equatable, Sendable {
    /// Look for the words themselves. Also when nothing is typed.
    case plain
    case read(SpendFilter)
    /// The rules don't understand all of it. They have the part in `SpendReader.Reading`.
    case unclear(SpendReader.Reading, asksModel: Bool)

    init(_ typed: String, in history: CardHistory, today: Day, firstWeekday: Int) {
        guard typed.contains(where: { !$0.isWhitespace }), history.shown(search: typed).isEmpty else {
            self = .plain
            return
        }
        let reading = SpendReader.read(
            typed, merchants: Set(history.expenses.map(\.merchant)), today: today, firstWeekday: firstWeekday)
        if reading.isWhole {
            self = .read(reading.filter)
        } else {
            self = .unclear(
                reading, asksModel: typed.split(whereSeparator: \.isWhitespace).count > 1 && reading.isAboutAKind)
        }
    }
}
