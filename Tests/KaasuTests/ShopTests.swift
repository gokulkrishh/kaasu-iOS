import Foundation
import Testing

@testable import Kaasu

struct ShopTests {
    @Test(arguments: [
        ("RAZ*SWIGGY LIMITED BANGALORE IN", "swiggy limited bangalore"), ("PYU*Netmeds", "netmeds"),
        ("UPI-SRI MURUGAN STORES-srimurugan@okaxis", "sri murugan stores srimurugan"),
        ("Domino's Pizza", "dominos pizza"), ("AVENUE SUPERMARTS LTD", "avenue supermarts"),
        ("INDIAN OIL 0045821", "indian oil"), ("TATA 1MG", "tata 1mg"), ("Café Noir", "cafe noir"),
        ("KALYAN*SILKS", "kalyan silks"), ("PAYTM", "paytm"), ("India", "india"), ("12345", ""), ("", ""),
    ])
    func aNameIsMadePlain(written: String, plain: String) {
        #expect(ShopName(written).text == plain)
    }

    @Test(arguments: [
        ("SWIGGY LIMITED BANGALORE", Kaasu.Category.food), ("SWIGGY INSTAMART", .groceries),
        ("Amazon Fresh", .groceries),
        ("AMAZON PRIME", .entertainment), ("IND*AMAZON PAY INDIA PVT LTD", .shopping), ("RELIANCE DIGITAL", .shopping),
        ("RELIANCE SMART POINT", .groceries), ("RELIANCE JIO INFOCOMM", .bills), ("H&M", .shopping),
        ("SRI BALAJI AUTO FUELS", .fuel), ("KAVERI MEDICALS", .health), ("INDIAN OIL CORP LTD", .fuel),
        ("BHARAT GAS AGENCY", .bills), ("ROYAL BIRYANI HOTEL", .food), ("Vi", .bills), ("CULT FIT EAT", .food),
        ("SREE ANNAPOORNA", .food),
        ("WAYCOOL FOODS SUNNY BEE", .groceries),
        ("GRACE SUPER MARKET", .groceries), ("SANGEETHA MOBILES", .shopping), ("LEMON TREE HOTELS", .travel),
        ("GREEN TRENDS SALON", .health), ("AAVIN MILK PARLOUR", .groceries),
        ("CHENNAI METRO WATER SUPPLY", .bills), ("NETC FASTAG RECHARGE", .travel),
    ])
    func theRulesKnow(name: String, category: Kaasu.Category) {
        #expect(ShopRules.match(name)?.category == category)
    }

    @Test(arguments: [
        "RAMESH KUMAR", "SEA SHELL CRAFTS", "SVC ENTERPRISES", "HOTEL TITAN", "", "@okaxis",
        // People, whose names are shops too.
        "SANGEETHA R", "NANDINI K", "ANNAPOORNA S", "AROKYA RAJ", "NAGARJUNA P",
    ])
    func theRulesDontGuess(name: String) {
        #expect(ShopRules.match(name) == nil)
        #expect(ShopBook().category(of: name) == .other)
    }

    @Test func theOwnerWinsOverTheRulesAndTheModel() {
        var book = ShopBook()
        book.remember(.food, for: "SVC ENTERPRISES")
        #expect(book.category(of: "SVC Enterprises Pvt Ltd") == .food)
        book.correct("SVC ENTERPRISES", to: .shopping)
        book.remember(.travel, for: "SVC ENTERPRISES")
        #expect(book.category(of: "SVC ENTERPRISES") == .shopping)
        // A known name stands for all its branches.
        book.correct("SWIGGY", to: .groceries)
        #expect(book.category(of: "SWIGGY LIMITED BANGALORE") == .groceries)
        // One known by a word doesn't.
        book.correct("KAVERI MEDICALS", to: .shopping)
        #expect(book.category(of: "KAVERI MEDICALS") == .shopping)
        #expect(book.category(of: "ANNAI MEDICALS") == .health)
    }

    @Test func eachUnknownShopIsAskedAboutOnce() {
        var book = ShopBook()
        #expect(
            book.unknown(in: ["Swiggy", "SVC ENTERPRISES", "SVC Enterprises Ltd", "", "RAMESH KUMAR"])
                == ["svc enterprises", "ramesh kumar"])
        book.remember(.other, for: "ramesh kumar")
        book.correct("SVC ENTERPRISES", to: .food)
        #expect(book.unknown(in: ["SVC ENTERPRISES", "RAMESH KUMAR"]).isEmpty)
    }

    @Test func theBookIsKeptAsItWas() throws {
        var book = ShopBook()
        book.correct("Croma", to: .bills)
        book.remember(.food, for: "SVC ENTERPRISES")
        #expect(try JSONDecoder().decode(ShopBook.self, from: JSONEncoder().encode(book)) == book)
    }

    @Test func theModelCanOnlyNameACategoryAShopCanBe() {
        #expect(ShopQuestion.choices.count == Category.forShops.count)
        #expect(!ShopQuestion.choices.contains("Big purchase") && !ShopQuestion.choices.contains("Other"))
        for choice in ShopQuestion.choices { #expect(ShopQuestion.instructions.contains("\n\(choice): ")) }
        #expect(ShopQuestion.category(for: "Fuel") == .fuel)
        #expect(ShopQuestion.category(for: ShopQuestion.unsure) == .other)
        #expect(ShopQuestion.category(for: "Big purchase") == .other)
    }

    /// The made-up data already has what the rules say, and sorting never touches an amount or a big purchase.
    @Test func sortingTheSampleChangesNothingUntilTheOwnerDoes() {
        var book = ShopBook()
        var sample = Overview.sample
        #expect(
            sample.sorted(by: book.category(of:)).spending.expenses.map(\.category)
                == sample.spending.expenses.map(\.category))
        book.correct("Swiggy", to: .shopping)
        sample.spending.expenses[1].category = .bigPurchase
        let sorted = sample.sorted(by: book.category(of:)).spending.expenses
        #expect(sorted.filter { $0.merchant == "Swiggy" }.allSatisfy { $0.category == .shopping })
        #expect(sorted[1].category == .bigPurchase)
        #expect(sorted.map(\.amount) == sample.spending.expenses.map(\.amount))
    }
}
