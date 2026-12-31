import Observation
import SwiftUI

/// The cards the owner has added. There is no database (owner, 30 Dec 2026): one small file says what they are, and each
/// card's artwork is a picture beside it, in the app's own folder. They are there the next time the app opens, are
/// locked with the iPhone, aren't in its backup, and go at Sign out or when the card is removed.
@Observable
final class CardShelf {
    private(set) var added: [AddedCard] = []
    /// Goes up as a card drops into the wallet, for the tap that is felt.
    private(set) var drops = 0

    var cards: [CreditCard] { added.map(\.card) }

    init() {
        guard let data = try? Data(contentsOf: Self.list),
            let kept = try? JSONDecoder().decode([AddedCard].self, from: data)
        else { return }
        added = kept.filter { FileManager.default.fileExists(atPath: Self.picture($0.id).path) }
    }

    /// Puts a card in the wallet. The same card scanned again takes the place of the one before. False when the iPhone
    /// couldn't keep it.
    func add(_ card: AddedCard, face: UIImage) -> Bool {
        guard let picture = face.jpegData(compressionQuality: 0.94) else { return false }
        do {
            try Self.makeFolder()
            try picture.write(to: Self.picture(card.id), options: [.atomic, .completeFileProtection])
            let old = added.filter { $0.bank == card.bank && $0.lastFour == card.lastFour && $0.kind == card.kind }
            let next = added.filter { !old.contains($0) } + [card]
            try save(next)
            CardPictures.keep(face, for: card.id)
            added = next
            old.forEach { Self.forget($0.id) }
            drops += 1
            return true
        } catch {
            Self.forget(card.id)
            return false
        }
    }

    func remove(_ id: CreditCard.ID) {
        let next = added.filter { $0.id != id }
        guard next.count != added.count else { return }
        try? save(next)
        added = next
        Self.forget(id)
    }

    func removeAll() {
        added = []
        try? FileManager.default.removeItem(at: Self.folder)
        CardPictures.forgetAll()
    }

    private func save(_ cards: [AddedCard]) throws {
        try JSONEncoder().encode(cards).write(to: Self.list, options: [.atomic, .completeFileProtection])
    }

    private static let folder = URL.applicationSupportDirectory.appending(path: "Cards", directoryHint: .isDirectory)
    private static var list: URL { folder.appending(path: "cards.json") }
    fileprivate static func picture(_ id: String) -> URL { folder.appending(path: "\(id).jpg") }

    private static func makeFolder() throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var place = folder
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try place.setResourceValues(values)
    }

    private static func forget(_ id: String) {
        try? FileManager.default.removeItem(at: picture(id))
        CardPictures.forget(id)
    }
}

/// The added cards' pictures, read from the phone once.
enum CardPictures {
    private static var kept: [String: UIImage] = [:]

    static func picture(_ id: String) -> UIImage {
        if let picture = kept[id] { return picture }
        guard let picture = UIImage(contentsOfFile: CardShelf.picture(id).path) else { return UIImage() }
        kept[id] = picture
        return picture
    }

    static func keep(_ picture: UIImage, for id: String) { kept[id] = picture }
    static func forget(_ id: String) { kept[id] = nil }
    static func forgetAll() { kept = [:] }
}
