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
        /// Whether it is clear which way up the front was.
        var isSure: Bool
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
            turn: turn, isSure: seen.isSure)
    }

    /// Nil when something private can still be read after every try. Then there is no picture to keep.
    @concurrent static func make(_ read: Read, hint: CardHint?) async -> MadeCard? {
        let reading = CardReader.read(
            front: read.frontLines, back: read.backLines, hint: hint, people: read.people, isSure: read.isSure)
        var holes = reading.secrets
        // Wiped, then read again as a stranger would. Whatever can still be read goes too. After three rounds the holes
        // are filled with soft colour alone, in case it was the pattern copied into them that read as words.
        for round in 0..<6 {
            let artwork = PictureWipe.wipe(
                read.front.face, holes: holes.map(read.turn.flat), avoid: reading.printed.map(read.turn.flat),
                isPlain: round >= 3)
            let lines = CardEyes.read(artwork, turn: read.turn)
            let left = CardReader.leftovers(
                in: lines, after: reading, hint: hint, people: CardEyes.people(in: lines), isSure: read.isSure)
            if left.isEmpty {
                let flat = reading.turned(by: read.turn)
                return MadeCard(draft: reading.draft, artwork: artwork, reading: flat, plan: FacePlan(flat))
            }
            holes += left
        }
        return nil
    }
}
