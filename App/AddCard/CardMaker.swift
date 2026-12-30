import CoreGraphics

/// The card kaasu made from two pictures: what it is, and its face, drawn from what the front's photo shows.
nonisolated struct MadeCard: Equatable, Sendable {
    var draft: CardDraft
    var artwork: CardPixels
    var reading: CardReading
    var plan: FacePlan
    /// The bank's words whose letters couldn't be told from the picture behind them. They are set in kaasu's type.
    var typeset: [PrintedLine]
    var backTone: SIMD3<Double>
}

/// From two pictures to a card. The work is done away from the main thread, and the pictures are let go when it ends.
nonisolated enum CardMaker {
    /// What the front looks like the right way up, for the animation to start from, and everything read on both sides.
    struct Read: Sendable {
        var front: CardSide
        var frontLines: [PrintedLine]
        var backLines: [PrintedLine]
        var turn: CardTurn
        /// Mastercard's circles are on the front.
        var hasMastercard: Bool
        /// The network's mark, found on a closer look when nothing else says which it is.
        var mark: CreditCard.Network?
        /// Credit or debit, found on a closer look when the words read so far don't say it.
        var kind: CreditCard.Kind?
        /// The card's own colour on its back, if a picture was taken of it.
        var backTone: SIMD3<Double>?
    }

    @concurrent static func read(front: CardSide, back: CardSide?) async -> Read {
        var front = front
        let seen = CardEyes.read(front)
        var turn = seen.turn
        if turn == .half {
            // Taken upside down. From here on it is the right way up.
            front.face = front.face.turnedOver
            front.fine = front.fine.turnedOver
            front.frames = front.frames.map(\.turnedOver)
            turn = .none
        }
        // The number is looked for closely on the back only when the front hasn't given it.
        let isMissing = CardNumber.find(in: seen.lines)?.lastFour == nil
        let seenBack = back.map { CardEyes.read($0, looksClosely: isMissing) }
        let backLines = seenBack?.lines ?? []
        let hasMastercard = Mastercard.find(in: front.face) != nil
        var mark: CreditCard.Network?
        if !hasMastercard, !CardReader.knowsNetwork(front: seen.lines, back: backLines) {
            mark = CardEyes.mark(on: front, turn: turn) ?? back.flatMap { CardEyes.mark(on: $0, turn: .none) }
        }
        var kind: CreditCard.Kind?
        if !CardReader.knowsKind(front: seen.lines, back: backLines) {
            kind = CardEyes.kind(front: front, turn: turn, back: back, backTurn: seenBack?.turn ?? CardTurn.none)
        }
        return Read(
            front: front, frontLines: seen.lines, backLines: backLines, turn: turn, hasMastercard: hasMastercard,
            mark: mark, kind: kind, backTone: back?.face.backTone)
    }

    /// The drawn card is read again as a stranger would. Whatever could still be private is drawn without: first the
    /// pattern, which is the only thing drawn without knowing what it is, then the words themselves.
    ///
    /// `said` are words the owner typed for the bank and the card. A bank kaasu doesn't know looks like a person's name
    /// until then, and is left out.
    @concurrent static func make(_ read: Read, hint: CardHint?, said: Set<String> = []) async -> MadeCard {
        let front = read.front
        let reading = CardReader.read(
            front: read.frontLines, back: read.backLines, hint: hint,
            hasMastercard: read.hasMastercard, mark: read.mark, seenKind: read.kind, said: said)
        let flat = reading.turned(by: read.turn)
        // The upright boxes stay beside the flat ones, since the drawn card is read upright too.
        var words = zip(reading.kept, flat.kept).map { (upright: $0, flat: $1) }
        // A stray mark, such as the contactless sign read as ")))", isn't a word. kaasu has its own drawing of it.
        words.removeAll { $0.flat.words.joined().count <= 2 }
        var hasPattern = true
        while true {
            let drawn = CardDrawing.draw(
                CardDrawing.Scan(
                    photo: front.face, fine: front.fine, words: words.map(\.flat.box), bank: flat.bankBox,
                    secrets: flat.secrets, unsure: flat.unsure, frames: front.frames),
                hasPattern: hasPattern)
            let left = CardReader.leftovers(in: CardEyes.read(drawn.face, turn: read.turn), after: reading)
            if left.isEmpty || (!hasPattern && words.isEmpty) {
                let typeset = read.turn == .none ? words.map(\.flat).filter { drawn.missing.contains($0.box) } : []
                return MadeCard(
                    draft: reading.draft, artwork: drawn.face, reading: flat,
                    plan: FacePlan(flat, marks: drawn.marks), typeset: typeset,
                    backTone: read.backTone ?? drawn.face.backTone)
            }
            if hasPattern {
                hasPattern = false
            } else {
                let kept = words.filter { word in !left.contains { $0.intersects(word.upright.box) } }
                // What was read is under none of the words: then none of them is drawn.
                words = kept.count < words.count ? kept : []
            }
        }
    }
}
