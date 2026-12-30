import FoundationModels
import UIKit

/// Apple's model on the iPhone, asked what the card is. It never leaves the phone: Apple's server model
/// (`PrivateCloudComputeLanguageModel`) must never be used here (docs/decisions/privacy.md).
///
/// It sees the picture on iOS 27, and only the words Vision read on iOS 26. An iPhone without Apple Intelligence has no
/// model, and then the plain rules in `CardReader` do it alone. `CardReader` also checks its answer against the words.
enum CardModel {
    /// What it makes of the front. Nil when there is no model, or it takes too long.
    static func hint(front: CGImage, words: [PrintedLine], back: [PrintedLine]) async -> CardHint? {
        guard case .available = SystemLanguageModel.default.availability else { return nil }
        let asked = Task { try? await ask(front: front, words: words, back: back) }
        let limit = Task {
            try? await Task.sleep(for: .seconds(8))
            asked.cancel()
        }
        let answer = await asked.value
        limit.cancel()
        return answer?.hint
    }

    private static func ask(front: CGImage, words: [PrintedLine], back: [PrintedLine]) async throws -> CardAnswer {
        let session = LanguageModelSession(
            instructions: """
                You name what is printed on a bank card. Copy words exactly as they are printed. \
                Write "unknown" for anything that is not on the card. Never guess.
                """)
        let text = """
            Words on the front, from top to bottom:
            \(list(words))
            Words on the back:
            \(list(back))
            """
        if #available(iOS 27, *) {
            return try await session.respond(generating: CardAnswer.self) {
                "This is the front of a bank card. Say which card it is."
                text
                Attachment(front)
            }.content
        }
        return try await session.respond(to: "Say which card this is.\n" + text, generating: CardAnswer.self).content
    }

    /// Without the lines that hold a number or a date: the model has no use for them.
    private static func list(_ lines: [PrintedLine]) -> String {
        let shown = lines.filter { !CardWords.isPrivate($0.text) }.sorted { $0.box.minY < $1.box.minY }.prefix(24)
        return shown.isEmpty ? "none" : shown.map(\.text).joined(separator: "\n")
    }
}

@Generable
nonisolated struct CardAnswer {
    @Guide(description: "The bank or company that issued the card, from its name or its logo")
    var bank: String
    @Guide(
        description:
            "The name of this card among the bank's cards, such as Regalia Gold. Not the bank, the network or a person")
    var card: String
    @Guide(description: "The sort of card", .anyOf(["credit", "debit", "prepaid", "unknown"]))
    var kind: String
    @Guide(
        description: "The payment network, from its name or its logo",
        .anyOf(["Visa", "Mastercard", "RuPay", "American Express", "Diners Club", "unknown"]))
    var network: String
    @Guide(description: "The person's name printed on the card")
    var holder: String

    var hint: CardHint {
        CardHint(
            bank: known(bank), name: known(card), kind: CreditCard.Kind(rawValue: kind.capitalized),
            network: CreditCard.Network(rawValue: network), holder: known(holder))
    }

    private func known(_ word: String) -> String? {
        let word = word.trimmingCharacters(in: .whitespacesAndNewlines)
        return word.isEmpty || word.lowercased().contains("unknown") ? nil : word
    }
}
