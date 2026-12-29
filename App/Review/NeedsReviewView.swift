import SwiftUI

/// Emails the app couldn't finish reading, each with one question and two answers.
struct NeedsReviewView: View {
    @Binding var overview: Overview
    let lock: AppLock

    @State private var isOpen = false
    @State private var naming: ReviewItem?
    @State private var opening: ReviewItem?
    @State private var adding: ReviewItem?
    @State private var typed = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var fold: Fold { Fold(count: overview.reviews.count, isOpen: isOpen) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(ReviewItem.lead(overview.reviews.count))
                    .foregroundStyle(Color(.inkSoft))
                    .padding(.horizontal, 4)
                    .padding(.bottom, 6)
                ForEach(overview.reviews.prefix(fold.shown)) { item in question(item) }
                if fold.hasButton { FoldButton(fold: fold, what: "emails", isOpen: $isOpen) }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
        .background(Color(.page))
        .navigationTitle("Needs review")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) { if lock.isLocked { UnlockBar(lock: lock) } }
        .alert("Who was it paid to?", isPresented: shown($naming), presenting: naming) { item in
            TextField("Shop or person", text: $typed)
            Button("Cancel", role: .cancel) {}
            Button("Add") {
                let name = typed.trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty { answer(item, .named(name)) }
            }
        }
        .alert("Statement password", isPresented: shown($opening), presenting: opening) { item in
            // Never kept or sent. Until there are real statements, there is nothing for it to open.
            SecureField("Password", text: $typed)
            Button("Cancel", role: .cancel) { typed = "" }
            Button("Open") {
                typed = ""
                answer(item, .first)
            }
        } message: { _ in
            Text("This statement is made up, so don't type a real password. Anything opens it.")
        }
        .sheet(item: $adding) { item in
            AddView(overview: $overview, lock: lock) { answer(item, .first) }
        }
    }

    private func question(_ item: ReviewItem) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(item.from) · \(item.date.text(today: overview.today))")
                    .font(.footnote)
                    .foregroundStyle(Color(.inkSoft))
                Group {
                    if item.amount == nil { Text(item.ask) } else { PrivateText(item.ask) }
                }
                .font(.headline)
                .foregroundStyle(Color(.ink))
                .accessibilityAddTraits(.isHeader)
                Text(item.found)
                    .font(.subheadline)
                    .foregroundStyle(Color(.inkSoft))
            }
            GlassEffectContainer(spacing: 8) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) { answers(item) }
                    VStack(spacing: 8) { answers(item) }
                }
            }
        }
        .padding(.vertical, 12)
        .pageCard()
    }

    @ViewBuilder private func answers(_ item: ReviewItem) -> some View {
        answerButton(item.answers.first) { first(item) }
        answerButton(item.answers.second) { answer(item, .second) }
    }

    private func answerButton(_ label: String, action: @escaping () -> Void) -> some View {
        SmallButton(label, isWide: true, action: action)
            // An answer to a question whose amount can't be read would be a guess.
            .disabled(lock.isLocked)
    }

    private func first(_ item: ReviewItem) {
        typed = ""
        switch item.question {
        case .missingName: naming = item
        case .lockedStatement: opening = item
        case .newKind: adding = item
        case .direction, .ownAccount: answer(item, .first)
        }
    }

    private func answer(_ item: ReviewItem, _ answer: ReviewItem.Answer) {
        withAnimation(reduceMotion ? nil : .snappy) { overview.answer(item.id, answer) }
    }

    private func shown(_ item: Binding<ReviewItem?>) -> Binding<Bool> {
        Binding {
            item.wrappedValue != nil
        } set: {
            if !$0 { item.wrappedValue = nil }
        }
    }
}
