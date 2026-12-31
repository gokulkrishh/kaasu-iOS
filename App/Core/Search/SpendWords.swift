import Foundation

/// The everyday words a search is read with. Shop names aren't here: they come from the card's own expenses.
nonisolated enum SpendWords {
    /// Small letters, with no accents and no apostrophes: "McDonald's" and "mcdonalds" are the same.
    static func plain(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .filter { $0 != "'" && $0 != "\u{2019}" }
    }

    /// What people call each kind of spend, besides its own name. Only words that mean one kind: a "hotel" may be a meal or a
    /// room, and "tablets" medicine or a gadget, so they aren't here. Apple's model was to know the rest, but it also named
    /// a kind for people and for things with none (31 Dec 2026), so this list is long.
    private static func words(for kind: Category) -> [String] {
        let list =
            switch kind {
            case .food:
                """
                food, food delivery, eating, eating out, ate, eat, dining, dining out, meal, meals, lunch, dinner, \
                breakfast, brunch, snack, snacks, coffee, tea, chai, restaurant, restaurants, takeaway, cafe, cafes, bakery, \
                biryani, pizza, pizzas, burger, burgers, dosa, dosas, idli, ice cream, sweets, dessert, desserts, cake, cakes, \
                juice, pizza night, pizza nights
                """
            case .groceries:
                """
                grocery, vegetable, vegetables, veggies, fruit, fruits, milk, eggs, supermarket, supermarkets, atta, dal, \
                rice, cooking oil, provisions
                """
            case .fuel: "petrol, diesel, gas station, petrol pump, petrol bunk, filling up, tank, full tank"
            case .travel:
                """
                travelling, traveling, cab, cabs, taxi, taxis, auto, autos, bus, buses, train, trains, metro, flight, \
                flights, airfare, parking, toll, tolls, transport, commute, commuting, ride, rides, trip, trips, vacation, \
                vacations, vacation booking, vacation bookings, holiday booking, holiday bookings, hotel stay, hotel stays, \
                hotel room, hotel booking, hotel bookings
                """
            case .health:
                """
                medical, medicine, medicines, pharmacy, doctor, doctors, hospital, hospitals, clinic, dentist, healthcare, \
                gym, spectacles, specs, eye test, eye checkup, checkup, health checkup, blood test, blood tests, lab test, \
                lab tests, vaccine, vaccines, physio, physiotherapy
                """
            case .shopping:
                """
                shop, shops, shopped, clothes, clothing, dress, dresses, shirt, shirts, jeans, saree, sarees, shoes, \
                running shoes, running kit, sports, sportswear, gadget, gadgets, electronics, laptop, laptops, headphones, \
                earphones, phone case, charger, furniture, jewellery, racket, badminton racket, cricket bat, gift, gifts, toys
                """
            case .bills:
                """
                bill, phone bill, phone recharge, recharge, recharges, electricity, internet, broadband, wifi, utilities, \
                rent, insurance, gas cylinder, cylinder, lpg, house rent, water bill, water bills, car insurance, \
                bike insurance, school fees
                """
            case .entertainment:
                """
                movie, movies, series, shows, cinema, film, films, concert, concerts, games, gaming, streaming, fun, \
                cricket match, football match, theatre
                """
            case .bigPurchase: "big purchases, large purchase, large purchases"
            case .other: "others"
            }
        return list.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
    }

    /// Each phrase split into its words, the longest first, so "eating out" is read before "eating".
    static let kinds: [(words: [String], kind: Category, isName: Bool)] = Category.allCases.flatMap { kind in
        let name = plain(kind.rawValue)
        return ([name] + words(for: kind).filter { $0 != name }).map {
            ($0.split(separator: " ").map(String.init), kind, $0 == name)
        }
    }
    .sorted { $0.0.count > $1.0.count }

    /// Words that say nothing about which expenses.
    static let filler: Set<String> = set(
        """
        a an the my me i we our all any every show find list get see give what whats which where when how much many did do was \
        were is are have has had spent spend spends spending expense expenses payment payments paid pay purchase purchases \
        bought buy transaction transactions order orders ordered cost costs costing card on in at for from of to with by \
        please total money things stuff only just made amount during using went go going rupees worth that than \
        anything everything something exactly ticket tickets visit visits new filled fee fees
        """)

    /// Between two of a thing.
    static let joiners: Set<String> = [",", "and", "or", "plus"]

    /// These turn a search round, or pick one out of many, which a filter can't do. Better to find nothing than the opposite.
    static let beyondAFilter: Set<String> = set(
        """
        not no except excluding exclude without besides but dont didnt non never \
        most least biggest largest highest costliest smallest lowest cheapest
        """)

    /// Words about a time, a size or a number that can't be pinned down. The model would only make something up.
    static let vague: Set<String> = set(
        """
        start starting beginning middle mid end ending early late recent recently lately few couple several some big small \
        huge large little lot lots usual regular often first last next tomorrow day days week weeks month months year years \
        quarter time times morning evening night
        """)

    static let numbers: [String: Int] = [
        "one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "seven": 7, "eight": 8, "nine": 9, "ten": 10,
        "eleven": 11, "twelve": 12, "fifteen": 15, "twenty": 20, "thirty": 30, "fifty": 50,
    ]

    static let multipliers: [String: Decimal] = [
        "k": 1_000, "thousand": 1_000, "hundred": 100, "lakh": 100_000, "lakhs": 100_000, "lac": 100_000,
        "lacs": 100_000,
        "crore": 10_000_000, "crores": 10_000_000,
    ]

    static let rupees: Set<String> = ["₹", "rs", "inr", "rupee", "rupees", "bucks"]

    /// "nov", "november" and "sept": 1 to 12.
    static let months: [String: Int] = {
        var months = ["sept": 9]
        for month in 1...12 {
            let name = YearMonth(year: 2000, month: month).name.lowercased()
            months[name] = month
            months[String(name.prefix(3))] = month
        }
        return months
    }()

    /// 1 for Sunday to 7 for Saturday, as `Day.weekday`. "sun", "sat" and the like are also words in shops' names, and those
    /// are looked for first.
    static let weekdays: [String: Int] = {
        var weekdays = ["tues": 3, "thur": 5, "thurs": 5]
        let names = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
        for (index, name) in names.enumerated() {
            weekdays[name] = index + 1
            weekdays[name + "s"] = index + 1
            weekdays[String(name.prefix(3))] = index + 1
        }
        return weekdays
    }()

    private static func set(_ words: String) -> Set<String> {
        Set(words.split(whereSeparator: \.isWhitespace).map(String.init))
    }
}
