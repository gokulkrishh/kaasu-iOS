import SwiftUI

/// The three dots at the top right of the main page and of the Connect Gmail page (owner, 30 Dec 2026): Settings, then
/// Sign out, with no line between them. It is one view so that the two pages have the same menu behind the same dots
/// in the same place, and the dots stand still as one page follows the other. Each page gives it its glass, and shows
/// what its two buttons ask for.
struct MoreMenu: View {
    let settings: () -> Void
    /// The page asks first.
    let signOut: () -> Void

    /// As wide as the eye beside it on the main page, and as tall as that page's glass.
    static let size = CGSize(width: 46, height: 44)

    var body: some View {
        Menu {
            Button("Settings", systemImage: "gearshape", action: settings)
            Button("Sign out", systemImage: "rectangle.portrait.and.arrow.right", role: .destructive, action: signOut)
        } label: {
            Image(systemName: "ellipsis")
                .frame(width: Self.size.width, height: Self.size.height)
                .contentShape(.rect)
        }
        .accessibilityLabel("More")
    }
}
