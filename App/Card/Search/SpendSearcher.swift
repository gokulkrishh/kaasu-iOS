import FoundationModels
import Observation

/// A card's search in plain words (owner, 30 Dec 2026: "Searching in plain words, like 'food last week'"). The rules answer
/// at once (`SpendSearch`). The model on the iPhone is asked only when they can't, after a pause in the typing.
@Observable
final class SpendSearcher {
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
    func prepare() { model.prewarm() }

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
        guard PhoneModel.isReady, answers[question] == nil,
            case .unclear(let reading, asksModel: true) = SpendSearch(
                typed, in: history, today: today, firstWeekday: firstWeekday)
        else { return }
        isAsking = true
        defer { if !Task.isCancelled { isAsking = false } }
        do {
            try await Task.sleep(for: .seconds(0.5))
            let answer = try await model.ask(
                SpendQuestion.prompt(for: typed), for: SpendAnswer.self, within: .seconds(3))
            try Task.checkCancellation()
            answers[question] = answer.hint.filter(
                completing: reading, typed: typed, in: history, today: today, firstWeekday: firstWeekday)
        } catch {
            // No answer: nothing matches, as before.
        }
        // For the next words. It does nothing while one is ready.
        model.prewarm()
    }
}

@Generable
nonisolated struct SpendAnswer {
    @Guide(description: "The kind of spend the words name, or none", .anyOf(SpendQuestion.choices))
    var kind: String
    @Guide(description: "The shop the words name, exactly as typed, or none")
    var shop: String
    @Guide(
        description:
            "The time the words give, such as today, last week, last 3 days, November or 5 to 10 December, or none")
    var when: String
    @Guide(description: "More than this many rupees, or 0")
    var over: Int
    @Guide(description: "Less than this many rupees, or 0")
    var under: Int

    var hint: SpendHint { SpendQuestion.hint(kind: kind, shop: shop, when: when, over: over, under: under) }
}
