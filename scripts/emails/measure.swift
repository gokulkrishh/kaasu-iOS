import Foundation

/// How many of the made-up emails are read right with Apple's on-device model, and how many without it. Runs on a Mac with
/// Apple Intelligence, with nothing sent anywhere: `scripts/emails/measure.sh`.
@main
struct Measure {
    static func main() async {
        let hasModel = PhoneModel.isReady
        if !hasModel { print("No model on this Mac: is Apple Intelligence on? These are the rules alone.") }
        await run("Rules alone", EmailReader(model: nil, zone: MadeUpEmail.india), isDetailed: false)
        if hasModel {
            await run("With the model", EmailReader(model: EmailModel(), zone: MadeUpEmail.india), isDetailed: true)
        }
    }

    /// "Wrong" has to be 0: a wrong spend counted, or a real one dropped. "Asked" is safe.
    private static func run(_ title: String, _ reader: EmailReader, isDetailed: Bool) async {
        var tally: [MadeUpEmail.Group: [Score: Int]] = [:]
        var slowest = 0.0
        for made in MadeUpEmail.all {
            let start = ContinuousClock.now
            let reading = await reader.read(made.email)
            slowest = max(slowest, (ContinuousClock.now - start) / .seconds(1))
            let score = Score.of(reading, made.truth)
            tally[made.group, default: [:]][score, default: 0] += 1
            if isDetailed, score != .right { print("\(score) | \(made.name) | \(reading)\n") }
        }
        print("\(title), of \(MadeUpEmail.all.count) made-up emails:")
        for group in MadeUpEmail.Group.allCases {
            print("  \(group):", Score.allCases.map { "\($0) \(tally[group]?[$0] ?? 0)" }.joined(separator: ", "))
        }
        print(String(format: "  The slowest took %.2f s.\n", slowest))
    }
}
