import Foundation
import Observation

/// The shops the app has learned (`ShopBook`), kept in one small file in the app's own folder. Like the added cards, it is
/// locked with the iPhone, isn't in its backup, and goes at Sign out.
@Observable
final class ShopShelf {
    private(set) var book = ShopBook()
    /// The pages ask for every expense each time they are drawn, so an answer is worked out once.
    @ObservationIgnored private var known: [String: Category] = [:]
    @ObservationIgnored private var isAsking = false

    init() {
        guard let data = try? Data(contentsOf: Self.file),
            let kept = try? JSONDecoder().decode(ShopBook.self, from: data)
        else { return }
        book = kept
    }

    func category(of shop: String) -> Category {
        // Read before the shortcut, so a page is drawn again when the book changes.
        let book = book
        if let category = known[shop] { return category }
        let category = book.category(of: shop)
        known[shop] = category
        return category
    }

    /// The owner's word for a shop. It counts for every expense there, from now on.
    func correct(_ shop: String, to category: Category) {
        book.correct(shop, to: category)
        known = [:]
        save()
    }

    /// Asks the model about the shops nobody knows yet, one at a time. One it gives no answer for stays "Other", and is asked
    /// again another time.
    func learn(_ shops: [String]) async {
        guard PhoneModel.isReady, !isAsking else { return }
        isAsking = true
        defer { isAsking = false }
        for shop in book.unknown(in: shops) {
            let answer = await ShopSorter.category(of: shop)
            guard !Task.isCancelled else { return }
            guard let answer else { continue }
            book.remember(answer, for: shop)
            known = [:]
            save()
        }
    }

    func forget() {
        book = ShopBook()
        known = [:]
        try? FileManager.default.removeItem(at: Self.folder)
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
            var place = Self.folder
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try place.setResourceValues(values)
            try JSONEncoder().encode(book).write(to: Self.file, options: [.atomic, .completeFileProtection])
        } catch {
            // It still counts until the app closes.
        }
    }

    private static let folder = URL.applicationSupportDirectory.appending(path: "Shops", directoryHint: .isDirectory)
    private static var file: URL { folder.appending(path: "shops.json") }
}
