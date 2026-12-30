import FoundationModels

/// Apple's model on the iPhone, for a short question about words: which kind of shop, what an email says, what a search
/// means. Its answer is always one of the app's own types, so it can't ramble. It reads and labels. It never adds up:
/// every total comes from plain code (owner, 30 Dec 2026).
///
/// Nothing leaves the phone. Apple's server model (`PrivateCloudComputeLanguageModel`) must never be used here
/// (docs/decisions/privacy.md).
///
/// An iPhone without Apple Intelligence has no model, and one that has it may still be downloading it. So every caller has
/// plain rules that work without an answer.
///
/// Each question gets a session of its own, so one answer can't colour the next.
final class PhoneModel {
    enum Failure: Error { case notReady, tookTooLong }

    static var isReady: Bool { SystemLanguageModel.default.isAvailable }

    private let instructions: String
    /// Warmed up, and not asked anything yet.
    private var warm: LanguageModelSession?

    init(instructions: String) {
        self.instructions = instructions
    }

    /// Loads the model, about a second or more before a question is likely: as a search field opens, for one.
    func prewarm() {
        guard Self.isReady, warm == nil else { return }
        let session = LanguageModelSession(instructions: instructions)
        session.prewarm()
        warm = session
    }

    /// The same question gets the same answer until an iOS update changes the model. Throws `Failure`, what Apple's model
    /// throws (it refused, or the words are in a language it doesn't have), or `CancellationError`.
    func ask<Answer: Generable & Sendable>(
        _ question: String, for type: Answer.Type, within limit: Duration = .seconds(8)
    ) async throws -> Answer {
        guard Self.isReady else { throw Failure.notReady }
        let session = warm ?? LanguageModelSession(instructions: instructions)
        warm = nil
        let asked = Task {
            try await session.respond(
                to: question, generating: type, options: GenerationOptions(samplingMode: .greedy)
            ).content
        }
        var isLate = false
        let clock = Task {
            try await Task.sleep(for: limit)
            isLate = true
            asked.cancel()
        }
        defer { clock.cancel() }
        do {
            return try await withTaskCancellationHandler {
                try await asked.value
            } onCancel: {
                asked.cancel()
            }
        } catch {
            throw isLate ? Failure.tookTooLong : error
        }
    }
}
