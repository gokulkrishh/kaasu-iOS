import Foundation

/// The four stars that stand in for a hidden amount, as large as its figures (owner, 30 Dec 2026). A typed asterisk is half
/// as tall as a figure and hangs from its top. All in points, from the font the amount is written in.
nonisolated struct HiddenStars: Equatable {
    /// Where the four stand in the amount's own space.
    enum Place { case leading, centre, trailing }

    static let count = 4
    /// Of the capitals' height. 0.80 looked heavy and 0.60 small.
    static let share = 0.70

    /// One star's ink.
    let width: Double
    let height: Double
    /// How far apart they stand: as figures do.
    let cell: Double
    /// The bottom of the ink above the line the figures stand on, so its middle is the figures' own.
    let rise: Double
    /// The space beside a figure's ink, before it and after it.
    let before: Double
    let after: Double

    /// `inkWidth` and `inkHeight` are the font's asterisk's. `before` and `after` are at the sides of its 0, which is
    /// `cell` wide.
    init(capHeight: Double, inkWidth: Double, inkHeight: Double, cell: Double, before: Double, after: Double) {
        height = capHeight * Self.share
        width = inkHeight > 0 ? inkWidth * height / inkHeight : 0
        rise = (capHeight - height) / 2
        self.cell = cell
        self.before = before
        self.after = after
    }

    /// From the first star's ink to the last one's.
    var span: Double { cell * Double(Self.count - 1) + width }

    /// Where the first star's ink begins in a space `box` wide. The outer ink ends where a figure's would, so in a space
    /// narrower than the stars it is below 0. `scale` is how far the amount was made smaller to fit.
    func start(in box: Double, place: Place, scale: Double = 1) -> Double {
        switch place {
        case .leading: before * scale
        case .centre: (box - span * scale) / 2
        case .trailing: box - (after + span) * scale
        }
    }
}
