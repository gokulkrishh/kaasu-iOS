import Foundation

/// A shop's name as a bank writes it, made plain: "RAZ*SWIGGY LIMITED BANGALORE IN" is "swiggy bangalore". The same shop comes
/// in several ways, and what the app knows about it goes by this.
nonisolated struct ShopName: Hashable, Sendable {
    let words: [String]

    var text: String { words.joined(separator: " ") }

    init(_ written: String) {
        var name = written.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        // A UPI address says who runs it, not what the shop is: "saravanastores@okhdfcbank".
        name = name.replacing(/@\S*/, with: "")
        // A company that takes the payment for the shop: "PYU*NETMEDS".
        if let star = name.firstIndex(of: "*"), Self.takers.contains(Self.letters(name[..<star])) {
            let rest = name[name.index(after: star)...]
            if rest.contains(where: \.isLetter) { name = String(rest) }
        }
        // "Domino's" and "McDonald's" are one word, with or without the mark.
        name = name.replacing(/['’`]/, with: "")
        var words = name.split { !$0.isLetter && !$0.isNumber }.map(String.init)
        // Shop numbers and reference numbers. A name's own digits come with letters, or are short: "1mg", "24 seven".
        words.removeAll { $0.count > 3 && $0.allSatisfy(\.isNumber) }
        while words.count > 1, let first = words.first, Self.starts.contains(first) { words.removeFirst() }
        while words.count > 1, let last = words.last, Self.ends.contains(last) { words.removeLast() }
        self.words = words
    }

    /// A name the app itself wrote, which has nothing to take off: "h&m" is "h m".
    init(plain name: Substring) {
        words = name.split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    private static func letters(_ text: Substring) -> String { String(text.filter(\.isLetter)) }

    private static let takers: Set<String> = [
        "raz", "razorpay", "rzp", "razp", "pyu", "payu", "paytm", "ptm", "ccavenue", "cca", "bdsk", "billdesk", "ind",
        "pos",
        "cas", "cashfree", "cf", "ipg", "phonepe", "ppe", "gpay", "easebuzz", "instamojo", "sq", "pp", "paypal",
        "juspay",
    ]
    private static let starts: Set<String> = ["upi", "pos", "ecom", "vps", "vin", "ms", "neft", "imps"]
    private static let ends: Set<String> = [
        "pvt", "ltd", "private", "limited", "p", "l", "llp", "inc", "corp", "co", "company", "in", "ind", "india",
    ]
}
