import Foundation

/// How often Apple's on-device model, and the rules before it, put a shop in the right category. Runs on a Mac with Apple
/// Intelligence, on `names.txt`, with nothing sent anywhere: `scripts/shops/measure.sh`.
@main
struct Measure {
    static func main() async throws {
        let lines = try String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8).split(separator: "\n")
            .filter { !$0.hasPrefix("#") }
        guard PhoneModel.isReady else { return print("No model on this Mac: is Apple Intelligence on?") }
        var known = 0, rulesRight = 0, modelRightOnKnown = 0, unknown = 0, modelRight = 0, unsure = 0
        var slowest = 0.0, total = 0.0
        for line in lines {
            let parts = line.split(separator: "\t").map(String.init)
            let right = parts[1].split(separator: ",").map(String.init)
            let name = ShopName(parts[0])
            let rule = ShopRules.match(name)?.category
            let start = ContinuousClock.now
            let answer = await ShopSorter.category(of: name.text)
            let time = (ContinuousClock.now - start) / .seconds(1)
            slowest = max(slowest, time)
            total += time
            let isRight = answer.map { right.contains($0.rawValue) } ?? false
            if let rule {
                known += 1
                if right.contains(rule.rawValue) { rulesRight += 1 } else { print("RULES", line, "->", rule.rawValue) }
                if isRight { modelRightOnKnown += 1 }
            } else {
                unknown += 1
                if isRight { modelRight += 1 }
                if answer == .other, !isRight { unsure += 1 }
            }
            if !isRight { print(rule == nil ? "MODEL" : "model", line, "->", answer?.rawValue ?? "no answer") }
        }
        print("Rules: \(rulesRight) of \(known) right. The model alone on those: \(modelRightOnKnown).")
        print("Model, on names the rules don't know: \(modelRight) of \(unknown) right, \(unsure) left as Other.")
        print("Together: \(rulesRight + modelRight) of \(known + unknown).")
        print(String(format: "Time for one: %.2f s on average, %.2f s at most.", total / Double(lines.count), slowest))
    }
}
