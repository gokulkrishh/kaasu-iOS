import Foundation

/// What the app knows about shops without asking anything: names that are the same everywhere in India, and words that say
/// what a shop is. The answer is instant and always the same.
nonisolated enum ShopRules {
    struct Match: Equatable, Sendable {
        let category: Category
        /// The known name it was found by. Nil when only a word such as "pharmacy" gave it away.
        let brand: String?
    }

    static func match(_ written: String) -> Match? { match(ShopName(written)) }

    /// A known name first, the longest there is: "swiggy instamart" before "swiggy". Then the last word that says what the
    /// shop is, which in a name is the one that counts: "Balaji Auto Fuels" sells fuel.
    static func match(_ name: ShopName) -> Match? {
        let words = name.words
        for length in stride(from: min(longest, words.count), through: 1, by: -1) {
            for start in 0...(words.count - length) {
                let phrase = words[start..<(start + length)].joined(separator: " ")
                // One word can be part of any name, so it has to come first: "Shell", and not "Sea Shell Crafts".
                if length == 1, start > 0 { continue }
                if let category = brands[phrase] { return Match(category: category, brand: phrase) }
            }
        }
        for word in words.reversed() {
            if let category = kinds[word] { return Match(category: category, brand: nil) }
        }
        return nil
    }

    private static let brands = table(
        [
            (
                .food,
                """
                swiggy, zomato, eatsure, dominos, dominos pizza, jubilant foodworks, pizza hut, mcdonalds, hardcastle \
                restaurants, westlife foodworld, kfc, devyani international, sapphire foods, burger king, restaurant \
                brands asia, subway, starbucks, tata starbucks, cafe coffee day, ccd, third wave coffee, blue tokai, chaayos, \
                chai point, haldirams, haldiram, bikanervala, saravana bhavan, sangeetha, a2b, adyar ananda bhavan, \
                murugan idli, thalappakatti, dindigul thalappakatti, behrouz, faasos, box8, freshmenu, barbeque nation, \
                baskin robbins, naturals ice cream, wow momo, theobroma, magicpin, dineout, krispy kreme, paradise \
                biryani, bikanerwala, tim hortons, taco bell, cult fit eat, zepto cafe
                """
            ),
            (
                .groceries,
                """
                bigbasket, big basket, innovative retail concepts, blinkit, blink commerce, grofers, zepto, zeptonow, \
                kiranakart, swiggy instamart, instamart, swiggy stores, dmart, d mart, avenue supermarts, reliance fresh, \
                reliance smart, smart bazaar, reliance retail, jiomart, jio mart, more retail, more supermarket, \
                more megastore, spencers, natures basket, star bazaar, spar, lulu hypermarket, ratnadeep, heritage \
                fresh, nilgiris, nilgiris 1905, pazhamudir, kovai pazhamudir, licious, freshtohome, country delight, \
                milkbasket, metro cash, aavin, amul, nandini, mother dairy, amazon fresh, bb daily, bbnow, flipkart minutes
                """
            ),
            (
                .fuel,
                """
                indian oil, indianoil, iocl, bharat petroleum, bpcl, hindustan petroleum, hpcl, hp petrol, hp pay, \
                shell, nayara, nayara energy, jio bp, jiobp, reliance petroleum, essar oil, ather grid, tata power ez, \
                statiq, chargezone, zeon charging, jio bp pulse
                """
            ),
            (
                .travel,
                """
                uber, uber india, olacabs, ola cabs, ola, ani technologies, rapido, roppen, namma yatri, blusmart, irctc, \
                indian railways, redbus, abhibus, makemytrip, make my trip, goibibo, cleartrip, yatra, yatra online, \
                ixigo, easemytrip, easy trip planners, indigo, interglobe aviation, air india, akasa air, spicejet, \
                vistara, oyo, oravel stays, airbnb, booking com, agoda, treebo, fabhotels, zoomcar, fastag recharge, chennai \
                metro, cmrl, delhi metro, dmrc, namma metro, bmrcl, metro rail, tnstc, ksrtc, setc, msrtc, apsrtc, uts, \
                park plus, ihcl, taj hotels, cleartrip flights
                """
            ),
            (
                .health,
                """
                apollo pharmacy, apollo hospitals, apollo hospital, apollo clinic, apollo 247, apollo diagnostics, medplus, \
                netmeds, pharmeasy, tata 1mg, 1mg, practo, lenskart, titan eye, titan eyeplus, specsmakers, dr lal \
                pathlabs, dr lal, thyrocare, metropolis, fortis, manipal hospital, max healthcare, narayana health, \
                clove dental, cultfit, cult fit, cure fit, curefit, golds gym, anytime fitness, wellness forever, \
                dr agarwals, vasan eye, healthkart, frank ross
                """
            ),
            (
                .shopping,
                """
                amazon, amazon seller, flipkart, myntra, ajio, meesho, fashnear, nykaa, fsn e commerce, tata cliq, croma, \
                infiniti retail, reliance digital, vijay sales, poorvika, sangeetha mobiles, decathlon, ikea, h&m, h m, \
                zara, uniqlo, westside, zudio, trent, pantaloons, max fashion, lifestyle, shoppers stop, reliance trends, \
                trends, fabindia, bata, metro shoes, woodland, nike, adidas, puma, levis, titan, tanishq, kalyan jewellers, \
                malabar gold, grt jewellers, caratlane, crossword, landmark, higginbothams, pothys, nalli, rmkv, \
                chennai silks, saravana stores, saravana selvarathnam, pepperfry, urban ladder, home centre, firstcry, \
                hamleys, miniso, boat lifestyle, apple store, ebay, etsy, snapdeal, purplle, sugar cosmetics, the souled \
                store, souled store, bewakoof, asian paints, archies, vasanth and co, viveks
                """
            ),
            (
                .bills,
                """
                airtel, bharti airtel, jio, reliance jio, jio prepaid, jio recharge, vi, vodafone, vodafone idea, bsnl, act \
                fibernet, atria convergence, hathway, tata play, tata sky, dish tv, sun direct, tangedco, tneb, bescom, \
                msedcl, mahavitaran, adani electricity, tata power, bses, torrent power, tsspdcl, kseb, indane, chennai metro water, hp gas, \
                bharat gas, mahanagar gas, indraprastha gas, lic, life insurance corporation, acko, digit insurance, \
                go digit, policybazaar, star health, hdfc ergo, hdfc life, icici lombard, icici prudential life, sbi \
                life, tata aig, bajaj allianz, niva bupa, care health, max life, nobroker, metrowater, icloud, google \
                one, apple services
                """
            ),
            (
                .entertainment,
                """
                bookmyshow, bigtree entertainment, big tree entertainment, district by zomato, district movie, pvr, inox, pvr inox, cinepolis, spi \
                cinemas, netflix, spotify, hotstar, disney hotstar, jiohotstar, jiocinema, amazon prime, prime video, \
                sonyliv, sony liv, zee5, youtube, youtube premium, google youtube, apple music, gaana, jiosaavn, aha \
                video, steam, steam games, playstation, xbox, nintendo, wonderla, imagicaa, smaaash, timezone, kidzania, \
                audible, kindle
                """
            ),
        ], split: ",")

    private static let kinds = table(
        [
            (
                .food,
                """
                tea teas chai coffee cafe caffe snacks lunch dinner breakfast food foods foodcourt meals biryani biriyani briyani \
                juice juices restaurant restaurants resto kitchen dhaba tiffin tiffins mess bakery bakers bakes cakes sweets \
                mithai pizza burger burgers grill bistro eatery caterers canteen idli dosa parotta shawarma icecream bhojanalaya \
                darshini udupi
                """
            ),
            (
                .groceries,
                """
                groceries grocery grocers vegetables vegetable veggies fruit fruits milk dairy rice kirana provision provisions \
                supermarket supermart hypermarket minimart departmental maligai meat chicken mutton fish organics
                """
            ),
            (
                .fuel,
                """
                petrol diesel fuel fuels petroleum petroleums petro filling bunk cng servo
                """
            ),
            (
                .travel,
                """
                auto cab cabs taxi taxis bus train metro parking toll tollway plaza flight flights airlines airways airport \
                railway railways fastag travels tours tourism resort resorts lodge homestay
                """
            ),
            (
                .health,
                """
                medicine medicines pharmacy pharma pharmacies chemist chemists druggist druggists medical medicals doctor \
                hospital hospitals clinic clinics dentist dental gym fitness diagnostics diagnostic pathlabs scans optical \
                opticals opticians physiotherapy ayurveda nethralaya yoga
                """
            ),
            (
                .shopping,
                """
                clothes clothing shirt shoes footwear gift gifts book books bookstore stationery stationers stationary \
                textiles textile silks sarees garments fashions fashion apparel boutique tailors jewellers jewellery \
                jewels electronics electricals mobiles furniture furnishings hardware hardwares toys cosmetics
                """
            ),
            (
                .bills,
                """
                rent electricity water gas internet phone recharge broadband fibernet insurance assurance school college \
                university vidyalaya academy tuition
                """
            ),
            (
                .entertainment,
                """
                cinema cinemas theatre theatres multiplex movies movie gaming bowling
                """
            ),
        ], split: " ")

    private static let longest = brands.keys.map { $0.split(separator: " ").count }.max() ?? 1

    private static func table(_ lists: [(Category, String)], split: Character) -> [String: Category] {
        var known: [String: Category] = [:]
        for (category, list) in lists {
            for item in list.split(separator: split) {
                known[ShopName(plain: item).text] = category
            }
        }
        return known
    }
}
