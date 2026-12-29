import SwiftUI

/// A heading, its total, and a card under it.
struct PageSection<Content: View>: View {
    let title: String
    var total: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ViewThatFits {
                HStack(alignment: .firstTextBaseline) {
                    heading
                    Spacer(minLength: 12)
                    totalText
                }
                VStack(alignment: .leading, spacing: 2) {
                    heading
                    totalText
                }
            }
            .padding(.horizontal, 4)
            content
                .pageCard()
        }
    }

    private var heading: some View {
        Text(title)
            .font(.title3.bold())
            .foregroundStyle(Color(.ink))
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder private var totalText: some View {
        if let total {
            PrivateText(total)
                .fontWeight(.semibold)
                .foregroundStyle(Color(.ink))
        }
    }
}

extension View {
    /// The white card behind a group of rows.
    func pageCard() -> some View {
        padding(.horizontal, 16)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.card), in: .rect(cornerRadius: 26))
            .clipShape(.rect(cornerRadius: 26))
    }
}

struct RowLine: View {
    var body: some View {
        Color(.line).frame(height: 1).accessibilityHidden(true)
    }
}
