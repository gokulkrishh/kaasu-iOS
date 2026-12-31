# kaasu

காசு, Tamil for coins or cash. A very simple, read-only iPhone app that shows one person's cards, bank accounts, spending, investments, things they own and loans on one page. For one owner in India, for now.

## How the work goes

- **Start here:** `docs/PRODUCT.md` (what kaasu is), `docs/decisions/working.md` (how the owner works), `docs/progress.md` (where things stand). `docs/decisions.md` indexes the decisions by area: open only the area you're changing.
- **Record every decision** (owner, 29 Dec 2026) in its area's file and the index, in the same commit as the change. Update `progress.md` when a screen is done. This follows the owner's Uplink iPhone app (`gokulkrishh/getuplink-ios-app`).
- **Ask before going against the owner.** A section marked "(owner, date)" is the owner's decision. One marked "(proposed, date)" is a recommendation that can still change.
- **UI is approved before it is built.** New screens go on the design canvas first (`docs/design.md`). Read "What the owner has corrected" there before any UI work.
- **Follow Apple's HIG**, and say where a choice departs from it, and why.
- **Commit and push to `main`** without a pull request, except from the Claude project, where work ends in a pull request the owner merges (owner, 29 Dec 2026). Never delete files without the owner's yes.

## Rules that matter most

- Never send the owner's financial data to a cloud AI, and never add one to the app.
- Never open the live database, the owner's inbox or their INDmoney account with AI tools. Use made-up data.
- Never commit real emails, statements, account details, amounts or secret keys. Test samples must have every name, number and amount changed.
- The app is read-only: build no payment, transfer or order feature.
- Create the PlanetScale database in Mumbai (`ap-south`). Its region cannot be changed later.
- Keep it simple: one page, no budgets.
- Never print a secret: no `.env*`, `.p8`, key or token value in a command, a log or a reply.

The full list, with what is only proposed: `docs/dos-and-donts.md`.

## Platform

- **iOS 26.0 and later, iPhone only**, built with the iOS 27 SDK. Guard anything newer than 26 with `if #available`.
- SwiftUI, Swift 6 with strict concurrency, main actor by default. `@Observable`, never `ObservableObject`. No third-party UI libraries.
- **System components first.** Liquid Glass on every button (`SmallButton`, `UnlockBar`), never on cards, lists or figures. Sign in with Apple is Apple's own button.
- Colours and pictures live in the asset catalog, each colour with a dark version. Icons are SF Symbols.
- **Type is Geist**, with Anek Tamil for காசு (`Typeface`, owner, 29 Dec 2026). Apple's own controls keep Apple's font.
- `project.yml` is the project. `xcodegen generate` writes `Kaasu.xcodeproj`, which is never committed.
- `App/Core` is the logic and imports Foundation only, so its tests run anywhere. `App/Design` holds shared parts and the Metal shaders. Each feature has its own folder.

## Every screen

- **Every amount goes through `PrivateText`**, so it is hidden while locked. That includes an amount inside a sentence, and a chart's shape.
- **Every figure says where it came from and when.** "≈" marks a calculated or estimated one.
- **Lists show 3 items**, then "Show 4 more" (`FoldingRows`). A month on a card's page shows 5. Home shows the 5 latest spends, with no "Show more" (owner, 30 Dec 2026).
- **Dark only, for now** (owner, 29 Dec 2026). The colours keep their light versions. Check the largest text size too. VoiceOver reads figures as words. Reduce Motion replaces movement with a fade.
- Rupees are written the Indian way: ₹64,59,170 (`Money`).
- Words are plain, short and calm. No hype, no exclamation marks.

## Checks

```sh
swift test
xcrun swift-format lint --strict -r App Tests
xcodegen generate
xcodebuild build -project Kaasu.xcodeproj -scheme Kaasu -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO
```

`swift test` also runs on Linux, in a cloud session. The screens can only be compiled on a Mac or in Xcode Cloud. `.github/workflows/checks.yml` runs all four on GitHub's Mac, by hand only, once the account's billing allows it.

**Xcode Cloud makes the TestFlight builds** (`docs/xcode-cloud.md`). Its 25 free hours a month are shared with the owner's other app: never buy or suggest more, and start a build only when the owner says to upload.
