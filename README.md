<div align="center">

<img src="App/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="112" alt="kaasu's app icon: three cards in a tan leather wallet">

# kaasu

**காசு**, Tamil for coins or cash.

A quiet iPhone app that shows what you spent and what your cards are owed, in one leather wallet.

<img src="docs/media/kaasu.gif" width="320" alt="A film of kaasu: cards fall into a leather wallet, the wallet opens on the main page, a swipe goes from one card's page to the next, and a brass coin rolls in on the page of a card with no spending">

</div>

> [!NOTE]
> **This is a demo.** Every amount, card number and shop visit in it is made up. Gmail isn't connected, there is no server, and no bank is involved. It is no longer being developed. See [what is real](#what-is-real).

## What it does

| Home | Wallet open | A card | Search |
|:---:|:---:|:---:|:---:|
| <img src="docs/media/home.webp" width="200" alt="Home: the closed wallet, spent today, this week and this month, and recent activity"> | <img src="docs/media/wallet-open.webp" width="200" alt="Home with the wallet open: three cards standing out of it, and what is due on each"> | <img src="docs/media/card.webp" width="200" alt="A card's page: the card, what is due, what was spent, and its activity by month"> | <img src="docs/media/search.webp" width="200" alt="Searching a card's activity for shopping over 2000"> |

- **Three numbers.** Spent today, this week and this month. No budgets, no charts to read.
- **A wallet you can open.** Tap it and the cards rise, with what is due on each. The light on the leather and its stitches moves as the wallet turns.
- **A page for each card.** Swipe between cards, and the figures roll over to the next one. Activity is by month, with sort and filter.
- **Search in plain words.** "Shopping over 2000", "petrol in November", "last 7 days". Plain rules read them, on the iPhone.
- **Add a card with the camera.** It is read and redrawn on the iPhone, with the number, name and dates wiped off the picture.
- **Hide amounts.** One tap turns every figure into asterisks.
- **Read-only.** kaasu never pays or moves money.

### Scanning a card

<img src="docs/media/scan.webp" width="560" alt="Two made-up cards. On the left as photographed, with a number and a name. On the right as kaasu keeps them, with both gone">

Left, two made-up cards as the camera sees them. Right, what kaasu keeps. The photos are never saved, and only the last four digits of the number are. On a patterned card you can still see where the number was.

## What is real

| Part | State |
|---|---|
| Screens, animations, haptics | Real |
| Cards, amounts and activity | Made up (`App/Core/SampleData.swift`), with the day fixed at 29 December 2026 |
| Connect Gmail | A sample. The slider works, but nothing signs in to Google and no mail is read |
| Reading bank emails | Written and tested on made-up emails. Nothing in the app calls it yet |
| Sign in with Apple | Real, and it stays on the iPhone. kaasu asks for no name or email |
| Adding a card | Real, with the camera. Everything happens on the iPhone |
| Server | Not started |

The app has no analytics, no third-party code and no cloud AI. Where it uses a language model, for shops its rules don't know and for a scanned card's words, it is Apple's own on the iPhone. An iPhone without Apple Intelligence uses the rules alone.

## Build it

You need:

- A Mac with **Xcode 27.2 or later**. It was last compiled with 27.3.
- [XcodeGen](https://github.com/yonaskolb/XcodeGen). The Xcode project is made from `project.yml` and is never committed.
- Apple's Metal Toolchain, which Xcode downloads separately.
- An iPhone or a Simulator with **iOS 26 or later**.

```sh
git clone https://github.com/gokulkrishh/kaasu-iOS.git
cd kaasu-iOS
brew install xcodegen
xcodebuild -downloadComponent MetalToolchain
xcodegen generate
open Kaasu.xcodeproj
```

Pick an iPhone Simulator and press Run. Run `xcodegen generate` again after pulling, or after adding a file.

### Skip the sign-in

Sign in with Apple needs an Apple Account on the Simulator. A Debug build can start on the main page instead. In Xcode, add these under Product, Scheme, Edit Scheme, Run, Arguments:

```
-signedIn -mailConnected
```

Or from Terminal, with one Simulator open:

```sh
xcodebuild build -project Kaasu.xcodeproj -scheme Kaasu \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath build CODE_SIGNING_ALLOWED=NO
xcrun simctl install booted build/Build/Products/Debug-iphonesimulator/Kaasu.app
xcrun simctl launch booted com.gokulkrishh.kaasu -signedIn -mailConnected
```

| Argument | What it does |
|---|---|
| `-signedIn` | Starts signed in, on Connect Gmail |
| `-mailConnected` | With `-signedIn`, starts on the main page |
| `-openWallet` | The wallet starts open |
| `-sampleCard` | Opens add card with a made-up card, since the Simulator has no camera |
| `-skipSplash` | Leaves out the opening animation |
| `-mailOutcome failed` | How connecting Gmail ends: `failed`, `cancelled` or `permissionMissing` |

A Release build ignores all of them.

### On your own iPhone

In `project.yml`, change `DEVELOPMENT_TEAM` to your team and both `PRODUCT_BUNDLE_IDENTIFIER` values to your own, then run `xcodegen generate`. Sign in with Apple needs a paid Apple Developer membership. Without one, take `CODE_SIGN_ENTITLEMENTS` out of `project.yml` and start the app with the arguments above.

## Test it

The logic in `App/Core` imports Foundation only, so its tests need no Simulator and also run on Linux with Swift 6.2:

```sh
swift test
```

The style check, on a Mac:

```sh
xcrun swift-format lint --strict -r App Tests
```

## How it is made

SwiftUI and Swift 6 with strict concurrency, on the main actor by default. Liquid Glass for the buttons, Metal for the leather, the coin and the soft edges, Vision and Foundation Models for scanned cards. No packages.

| Folder | What it holds |
|---|---|
| `App/Core` | The logic: money, days, search, reading emails, wiping a scanned card |
| `App/Design` | Shared parts and Metal shaders |
| `App/Home`, `App/Card`, `App/AddCard`, `App/Mail` | One folder for each part of the app |
| `Tests` | Tests of the logic |
| `scripts/art` | How the leather, the icon and the coin are drawn |
| `docs` | Every decision and why |

| Read | For |
|---|---|
| [Product](docs/PRODUCT.md) | What kaasu is, and what it isn't |
| [Decisions](docs/decisions.md) | Why things are the way they are, by area |
| [Design](docs/design.md) | The look and the measurements |
| [Progress](docs/progress.md) | Where each part stands |
| [Do's and don'ts](docs/dos-and-donts.md) | The rules for data, privacy and AI |
| [Research](docs/research/data-sources.md) | How money data can be read in India, and what each way costs |

kaasu is built with [Claude Code](https://claude.com/claude-code). [AGENTS.md](AGENTS.md) holds the rules it works by.

## Licence

The code is under the [MIT licence](LICENSE).

- **Fonts:** Geist and Anek Tamil are under the SIL Open Font License. Their licences are in `App/Resources/Fonts`.
- **Not covered:** the names, logos and card designs of HDFC Bank, Swiggy, Visa, Mastercard, RuPay, Gmail and any other company belong to their owners. They are here only to show what the app would look like, and the MIT licence gives no right to use them.

kaasu is a personal project. It is not made, approved or sponsored by any bank, card network, Google or Apple.
