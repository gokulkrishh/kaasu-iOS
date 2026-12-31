import FoundationModels

/// Asks the model on the phone what a shop sells, for a name the rules don't know (`ShopRules`).
enum ShopSorter {
    /// Nil when there was no answer, so it can be asked another time.
    static func category(of shop: String) async -> Category? {
        let model = PhoneModel(instructions: ShopQuestion.instructions)
        guard let answer = try? await model.ask(ShopQuestion.prompt(for: shop), for: ShopAnswer.self) else {
            return nil
        }
        return ShopQuestion.category(for: answer.category)
    }
}

@Generable
nonisolated struct ShopAnswer {
    // First, so the choice after it follows from it.
    @Guide(description: "What this shop most likely sells, in a few words")
    var sells: String
    @Guide(description: "The category that fits best", .anyOf(ShopQuestion.choices))
    var category: String
}
