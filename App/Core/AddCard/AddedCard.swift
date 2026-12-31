import Foundation

/// A card the owner added, as it is kept on the iPhone: what it is, and nothing that could be used to pay with it. Its
/// artwork is a picture file named after `id`.
nonisolated struct AddedCard: Codable, Equatable, Identifiable, Sendable {
    let id: String
    var bank: String
    var name: String
    var kind: CreditCard.Kind
    var network: CreditCard.Network?
    var lastFour: String
    /// The colour of its back: red, green and blue, 0 to 1.
    var backTone: [Double]

    init?(id: String = UUID().uuidString, draft: CardDraft, backTone: SIMD3<Double>) {
        guard let bank = draft.bank, let kind = draft.kind, let lastFour = draft.lastFour, lastFour.count == 4,
            lastFour.allSatisfy(\.isNumber)
        else { return nil }
        self.id = id
        self.bank = bank
        name = draft.name ?? bank
        self.kind = kind
        network = draft.network
        self.lastFour = lastFour
        self.backTone = [backTone.x, backTone.y, backTone.z]
    }

    /// As a card in the wallet. Nothing is known yet of what is due on it.
    var card: CreditCard {
        CreditCard(
            id: id, bank: bank, name: name, kind: kind, network: network, lastFour: lastFour, due: nil, dueDate: nil,
            statementDate: nil,
            art: .scanned(
                .init(id: id, back: backTone.count == 3 ? SIMD3(backTone[0], backTone[1], backTone[2]) : .zero)))
    }
}
