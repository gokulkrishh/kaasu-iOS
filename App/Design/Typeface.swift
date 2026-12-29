import SwiftUI
import UIKit

/// kaasu's typeface (owner, 29 Dec 2026): Geist, and Anek Tamil for the Tamil word, which Geist doesn't have. A font
/// that isn't Apple's own control comes from here, so a change of typeface is a change in this file, in `Info.plist`
/// and in `App/Resources/Fonts`.
enum Typeface: String, CaseIterable {
    case regular = "Geist-Regular"
    case medium = "Geist-Medium"
    case semibold = "Geist-SemiBold"
    case bold = "Geist-Bold"
    /// For காசு only.
    case tamil = "AnekTamil-Bold"
    /// For the line under காசு, as `regular` is for the line under kaasu.
    case tamilRegular = "AnekTamil-Regular"

    /// A size that grows with the text size setting, as `style` does.
    func font(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom(rawValue, size: size, relativeTo: style)
    }

    /// A size the view has already scaled itself.
    func font(fixed size: CGFloat) -> Font { .custom(rawValue, fixedSize: size) }

    /// A font file left out of the app would quietly draw as Apple's font. A debug build stops here instead.
    static func checkInstalled() {
        for face in allCases {
            assert(UIFont(name: face.rawValue, size: 12) != nil, "\(face.rawValue) is not in the app")
        }
    }
}
