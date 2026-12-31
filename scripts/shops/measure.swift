import Foundation
import FoundationModels

/// How often the rules, and Apple's on-device model after them, put a shop in the right category. Runs on a Mac with Apple
/// Intelligence, with nothing sent anywhere: `scripts/shops/measure.sh`.
///
/// It tries three ways of asking, on the names the rules don't know. A wrong category is worse than Other, so they are
/// counted apart.
@main
struct Measure {
    struct Shop {
        let name: ShopName
        let right: [String]
    }

    static func main() async throws {
        guard PhoneModel.isReady else { return print("No model on this Mac: is Apple Intelligence on?") }
        for path in CommandLine.arguments.dropFirst() {
            var unknown: [Shop] = []
            var known = 0
            var right = 0
            for shop in try shops(path) {
                guard let rule = ShopRules.match(shop.name)?.category.rawValue else {
                    unknown.append(shop)
                    continue
                }
                known += 1
                if shop.right.contains(rule) { right += 1 } else { print("RULES \(shop.name.text): \(rule)") }
            }
            print("\n\(path)\nRules: \(right) of \(known) right, \(unknown.count) not known.")
            for way in Way.allCases { await measure(way, unknown) }
        }
    }

    private static func shops(_ path: String) throws -> [Shop] {
        try String(contentsOfFile: path, encoding: .utf8).split(separator: "\n").filter { !$0.hasPrefix("#") }.map {
            let parts = $0.split(separator: "\t").map(String.init)
            return Shop(name: ShopName(parts[0]), right: parts[1].split(separator: ",").map(String.init))
        }
    }

    private static func measure(_ way: Way, _ shops: [Shop]) async {
        var right = 0, left = 0, wrong = 0, silent = 0
        var misses: [String] = []
        let start = ContinuousClock.now
        for shop in shops {
            guard let answer = await way.category(of: shop.name.text) else {
                silent += 1
                continue
            }
            if shop.right.contains(answer.rawValue) {
                right += 1
            } else {
                if answer == .other { left += 1 } else { wrong += 1 }
                misses.append("\(shop.name.text): \(answer.rawValue)")
            }
        }
        let each = (ContinuousClock.now - start) / .seconds(1) / Double(max(1, shops.count))
        print("\n\(way.rawValue)")
        print(
            "  \(right) of \(shops.count) right, \(left) left as Other, \(wrong) wrong, \(silent) no answer.",
            terminator: " ")
        print(String(format: "%.2f s each.", each))
        print("  " + misses.joined(separator: "; "))
    }
}

enum Way: String, CaseIterable {
    case now = "A, as the app asks now"
    case examples = "B, with examples"
    case short = "C, with examples and only the category"

    static let withExamples = """
        You are an expert on shops and companies in India. You get a name from a bank statement. Pick the category of \
        what it most likely sells.
        Food: places to eat, sweets, cafes. Groceries: supermarkets, vegetables, milk, meat. Fuel: petrol pumps, vehicle \
        charging. Travel: hotels to stay in, taxis, buses, trains, flights. Health: hospitals, labs, medicines, gyms, \
        salons. Shopping: clothes, electronics, jewellery, furniture, books. Bills: phone, internet, power, gas, \
        insurance, school, taxes. Entertainment: films, streaming, games, parks.
        If you know the company, go by what it sells. If not, go by the words in its name.
        Answer Unsure only for a person's name, or a name with no hint, such as "Om Enterprises".

        Name: udupi sri krishna vilas -> Food
        Name: rajdhani thali -> Food
        Name: devi vegetable mandi -> Groceries
        Name: ganga highway fuels -> Fuel
        Name: the park residency -> Travel
        Name: aravali speciality hosp -> Health
        Name: monte carlo -> Shopping
        Name: city cable network -> Bills
        Name: snow world -> Entertainment
        Name: suresh babu k -> Unsure
        Name: om enterprises -> Unsure
        """

    func category(of shop: String) async -> Category? {
        switch self {
        case .now: return await ShopSorter.category(of: shop)
        case .examples:
            let model = PhoneModel(instructions: Self.withExamples)
            let answer = try? await model.ask(ShopQuestion.prompt(for: shop), for: ShopAnswer.self)
            return answer.map { ShopQuestion.category(for: $0.category) }
        case .short:
            let model = PhoneModel(instructions: Self.withExamples)
            let answer = try? await model.ask(ShopQuestion.prompt(for: shop), for: OnlyCategory.self)
            return answer.map { ShopQuestion.category(for: $0.category) }
        }
    }
}

@Generable
nonisolated struct OnlyCategory {
    @Guide(description: "The category that fits best", .anyOf(ShopQuestion.choices))
    var category: String
}
