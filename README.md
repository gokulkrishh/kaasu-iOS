# kaasu

காசு: Tamil for coins or cash.

A very simple iPhone app that shows cards, bank accounts, spending, investments and the things you own on one page. It is read-only and never moves money.

**Status:** the first version of the app shows the main screen with made-up data. Nothing is connected to a real account yet. See [progress](docs/progress.md).

## Run it

You need a Mac with Xcode 27.2 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```sh
brew install xcodegen
xcodegen generate
open Kaasu.xcodeproj
```

The Xcode project is made from `project.yml` and is never committed. Run `xcodegen generate` again after pulling or adding files.

## Read these first

| Document | What it holds |
|---|---|
| [Product](docs/PRODUCT.md) | What kaasu is, and what it isn't |
| [Progress](docs/progress.md) | Where each part stands, and what is still open |
| [Decisions](docs/decisions.md) | The index of every decision, by area |
| [Do's and don'ts](docs/dos-and-donts.md) | Rules for data, privacy, AI, design and animation |
| [Design](docs/design.md) | The look, the measurements, and what the owner has corrected |
| [Xcode Cloud](docs/xcode-cloud.md) | How a build gets to TestFlight |
| [Research report](docs/research/data-sources.md) | How to get each kind of data, costs, build phases |

How the work goes: [AGENTS.md](AGENTS.md).
