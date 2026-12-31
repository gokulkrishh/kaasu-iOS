import Foundation

/// An email about money, as it came. Nothing fetches one yet: Gmail isn't connected (owner, 30 Dec 2026).
nonisolated struct BankEmail: Identifiable, Sendable {
    let id: String
    /// As the email writes it: "HDFC Bank InstaAlerts <alerts@hdfcbank.bank.in>".
    let from: String
    /// Whether the mail server proved that it came from that address (its DMARC check). Anyone can write any "From".
    let isSenderProven: Bool
    let subject: String
    let received: Date
    /// The plain words. `EmailText.plain(html:)` makes them from an email that only has HTML.
    let text: String
}

/// Who an email is from, by its address. The name in front of the address can say anything.
nonisolated struct EmailSender: Equatable, Sendable {
    enum Kind: Equatable, Sendable { case bank, upiApp, other }

    let kind: Kind
    /// The bank's or app's name, or the name the sender gives itself.
    let name: String

    init(_ from: String) {
        let from = from.trimmingCharacters(in: .whitespacesAndNewlines)
        var address = Substring(from)
        var shown = ""
        if let open = from.lastIndex(of: "<"), let close = from.lastIndex(of: ">"), open < close {
            address = from[from.index(after: open)..<close]
            shown = from[..<open].trimmingCharacters(in: .whitespaces.union(CharacterSet(charactersIn: "\"")))
        }
        let domain = address.split(separator: "@").last.map { $0.lowercased() } ?? ""
        if let known = Self.known.first(where: { domain == $0.domain || domain.hasSuffix("." + $0.domain) }) {
            kind = known.kind
            name = known.name
        } else if domain.hasSuffix(".bank.in") {
            // Only a bank can own a name there: a rule of the Reserve Bank of India.
            kind = .bank
            name = shown.isEmpty ? domain : shown
        } else {
            kind = .other
            name = shown.isEmpty ? domain : shown
        }
    }

    /// Not checked against real emails. The first two come from the research (docs/research/data-sources.md).
    private static let known: [(domain: String, kind: Kind, name: String)] = [
        ("hdfcbank.bank.in", .bank, "HDFC Bank"), ("hdfc.bank.in", .bank, "HDFC Bank"),
        ("hdfcbank.net", .bank, "HDFC Bank"), ("hdfcbank.com", .bank, "HDFC Bank"),
        ("icici.bank.in", .bank, "ICICI Bank"), ("icicibank.com", .bank, "ICICI Bank"),
        ("sbicard.com", .bank, "SBI Card"), ("sbi.bank.in", .bank, "SBI"), ("sbi.co.in", .bank, "SBI"),
        ("axis.bank.in", .bank, "Axis Bank"), ("axisbank.com", .bank, "Axis Bank"),
        ("phonepe.com", .upiApp, "PhonePe"), ("paytm.com", .upiApp, "Paytm"),
    ]
}
