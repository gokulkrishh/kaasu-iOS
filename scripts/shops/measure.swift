import Foundation

/// How often Apple's on-device model, and the rules before it, put a shop in the right category. Runs on a Mac with Apple
/// Intelligence, on `names.txt`, with nothing sent anywhere: `scripts/shops/measure.sh`.
@main
struct Measure {
    static func main() async throws {
        let lines = try String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8).split(separator: "\n")
            .filter { !$0.hasPrefix("#") }
        guard PhoneModel.isReady else { return print("No model on this Mac: is Apple Intelligence on?") }
        var known = 0, rulesRight = 0, unknown = 0, modelRight = 0, unsure = 0
        var slowest = 0.0, total = 0.0
        for line in lines {
            let parts = line.split(separator: "\t").map(String.init)
            let right = parts[1].split(separator: ",").map(String.init)
            let name = ShopName(parts[0])
            if let rule = ShopRules.match(name)?.category {
                known += 1
                if right.contains(rule.rawValue) { rulesRight += 1 } else { print("RULES", line, "->", rule.rawValue) }
                continue
            }
            unknown += 1
            let start = ContinuousClock.now
            let answer = await ShopSorter.category(of: name.text)
            let time = (ContinuousClock.now - start) / .seconds(1)
            slowest = max(slowest, time)
            total += time
            if let answer, right.contains(answer.rawValue) {
                modelRight += 1
            } else {
                if answer == .other { unsure += 1 }
                print("MODEL", line, "->", answer?.rawValue ?? "no answer")
            }
        }
        print("Rules: \(rulesRight) of \(known) right.")
        print("Model, on names the rules don't know: \(modelRight) of \(unknown) right, \(unsure) wrongly left as Other.")
        print("Together: \(rulesRight + modelRight) of \(known + unknown).")
        print(String(format: "Time for one: %.2f s on average, %.2f s at most.", total / Double(max(1, unknown)), slowest))
    }
}
