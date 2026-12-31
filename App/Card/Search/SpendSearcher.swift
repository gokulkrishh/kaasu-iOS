import FoundationModels
import Observation

/// A card's search in plain words (owner, 30 Dec 2026: "Searching in plain words, like 'food last week'"). The rules answer
/// at once (`SpendSearch`). The model on the iPhone is asked only when they can't, after a pause in the typing.
@Observable
final class SpendSearcher {
    /// Off for build 26 (31 Dec 2026): measured on the Mac, 5 of 40 phrases showed a list nobody had asked for. The rules
    /// still answer at once, and what they can't read is looked for as the words are.
    private static let asksModel = false

    /// The words are with the model.
    private(set) var isAsking = false
    /// What the model made of a search, until the page closes. Nothing of it is saved.
    private var answers: [Question: SpendFilter] = [:]
    @ObservationIgnored private let model = PhoneModel(instructions: SpendQuestion.instructions)

    private struct Question: Hashable {
        let typed: String
        let card: String
    }

    /// As the search field opens, so the model is loaded by the time it is needed.
    func prepare() {
        guard Self.asksModel else { return }
        model.prewarm()
    }

    /// What to show for the words typed. Nil looks for the words as they are.
    func filter(_ typed: String, card: String, in history: CardHistory, today: Day, firstWeekday: Int) -> SpendFilter? {
        switch SpendSearch(typed, in: history, today: today, firstWeekday: firstWeekday) {
        case .plain: nil
        case .read(let filter): filter
        case .unclear: answers[Question(typed: typed, card: card)]
        }
    }

    /// For a `task(id: typed)`, so the next letter stops it.
    func ask(_ typed: String, card: String, in history: CardHistory, today: Day, firstWeekday: Int) async {
        let question = Question(typed: typed, card: card)
        // The words before these may have been stopped with the model still on them.
        isAsking = false
        guard Self.asksModel, PhoneModel.isReady, answers[question] == nil,
            case .unclear(let reading, asksModel: true) = SpendSearch(
                typed, in: history, today: today, firstWeekday: firstWeekday)
        else { return }
        isAsking = true
        defer { if !Task.isCancelled { isAsking = false } }
        do {
            try await Task.sleep(for: .seconds(0.5))
            let answer = try await model.ask(
                SpendQuestion.prompt(for: reading.unread), for: SpendAnswer.self, within: .seconds(3))
            try Task.checkCancellation()
            if let kind = SpendQuestion.kind(for: answer.kind) { answers[question] = reading.filter(with: kind) }
        } catch {
            // No answer: nothing matches, as before.
        }
        // For the next words. It does nothing while one is ready.
        model.prewarm()
    }
}

@Generable
nonisolated struct SpendAnswer {
    // First, so the choice after it follows from it.
    @Guide(description: "What these words mean, in a few words")
    var means: String
    @Guide(description: "The kind of spend they name", .anyOf(SpendQuestion.choices))
    var kind: String
}
