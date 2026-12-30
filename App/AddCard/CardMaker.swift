import CoreGraphics

/// The card kaasu made from two pictures: what it is, and the bank's own artwork with nothing private left in it.
nonisolated struct MadeCard: Equatable, Sendable {
    var draft: CardDraft
    var artwork: CardPixels
    var reading: CardReading
    var plan: FacePlan
}

/// From two pictures to a card. The work is done away from the main thread, and the pictures are let go when it ends.
nonisolated enum CardMaker {
    /// What the front looks like the right way up, for the animation to start from, and everything read on both sides.
    struct Read: Sendable {
        var front: CardSide
        var frontLines: [PrintedLine]
        var backLines: [PrintedLine]
        var people: Set<String>
        var turn: CardTurn
    }

    @concurrent static func read(front: CardSide, back: CardSide?) async -> Read {
        var front = front
        let seen = CardEyes.read(front)
        var turn = seen.turn
        if turn == .half {
            // Taken upside down. From here on it is the right way up.
            front.face = front.face.turnedOver
            front.large = front.face.image ?? front.large
            turn = .none
        }
        let backLines = back.map { CardEyes.read($0).lines } ?? []
        return Read(
            front: front, frontLines: seen.lines, backLines: backLines, people: CardEyes.people(in: seen.lines),
            turn: turn)
    }

    @concurrent static func make(_ read: Read, hint: CardHint?) async -> MadeCard {
        let reading = CardReader.read(front: read.frontLines, back: read.backLines, hint: hint, people: read.people)
        var holes = reading.secrets
        func wiped() -> CardPixels {
            PictureWipe.wipe(
                read.front.face, holes: holes.map(read.turn.flat), avoid: reading.printed.map(read.turn.flat))
        }
        // Wiped, then read again as a stranger would. Whatever can still be read goes too.
        var artwork = wiped()
        for _ in 0..<3 {
            let left = CardReader.leftovers(in: CardEyes.read(artwork, turn: read.turn), after: reading)
            if left.isEmpty { break }
            holes += left
            artwork = wiped()
        }
        let flat = reading.turned(by: read.turn)
        return MadeCard(draft: reading.draft, artwork: artwork, reading: flat, plan: FacePlan(flat))
    }
}
