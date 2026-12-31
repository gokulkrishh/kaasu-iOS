import Foundation

/// A regular expression that is compiled once and ignores case. `EmailRulesTests` checks that each one compiles.
nonisolated struct TextPattern: Sendable {
    let source: String
    private let expression: NSRegularExpression?

    var isValid: Bool { expression != nil }

    init(_ source: String) {
        self.source = source
        expression = try? NSRegularExpression(pattern: source, options: [.caseInsensitive])
    }

    func matches(_ text: String) -> Bool { first(in: text) != nil }

    func first(in text: String) -> Match? {
        expression?.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)).map { Match($0, text) }
    }

    func all(in text: String) -> [Match] {
        expression?.matches(in: text, range: NSRange(text.startIndex..., in: text)).map { Match($0, text) } ?? []
    }

    func removed(from text: String, with replacement: String = " ") -> String {
        expression?.stringByReplacingMatches(
            in: text, range: NSRange(text.startIndex..., in: text), withTemplate: replacement) ?? text
    }

    struct Match {
        private let result: NSTextCheckingResult
        private let text: String

        init(_ result: NSTextCheckingResult, _ text: String) {
            self.result = result
            self.text = text
        }

        var range: Range<String.Index> { Range(result.range, in: text) ?? text.startIndex..<text.startIndex }
        var whole: String { String(text[range]) }

        /// A named group, trimmed. Nil when it isn't in the pattern or matched nothing.
        subscript(name: String) -> String? {
            let place = result.range(withName: name)
            guard place.location != NSNotFound, let range = Range(place, in: text) else { return nil }
            let found = text[range].trimmingCharacters(in: .whitespacesAndNewlines)
            return found.isEmpty ? nil : found
        }
    }
}
