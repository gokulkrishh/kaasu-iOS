import SwiftUI

/// The way into Settings, at the top right of the main page and of the Connect Gmail page. It was three dots with a
/// menu of Settings and Sign out, until the owner took Sign out off it (30 Dec 2026: "remove signout from dddot ddot
/// dot meny and keep only settings icon"). A menu of one thing is a button, so a tap opens Settings, and Sign out is
/// in Settings only. It is one view so that the two pages have the same button in the same place, and it stands still
/// as one page follows the other. Each page gives it its glass, and shows Settings itself.
struct SettingsButton: View {
    let action: () -> Void

    /// As wide as the eye beside it on the main page, and as tall as that page's glass.
    static let size = CGSize(width: 46, height: 44)

    var body: some View {
        Button(action: action) {
            Image(systemName: "gearshape")
                .frame(width: Self.size.width, height: Self.size.height)
                .contentShape(.rect)
        }
        .accessibilityLabel("Settings")
    }
}
