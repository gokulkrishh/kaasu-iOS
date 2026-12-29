# kaasu

காசு: Tamil for coins or cash.

A very simple iOS app that shows cards, bank accounts, expenses, investments and the things you own on one page. It is read-only and never moves money.

**Status:** planning. There is no app code yet.

## Read these first

| Document | What it holds |
|---|---|
| [Decisions](docs/decisions.md) | What has been decided, and what is only proposed |
| [Do's and don'ts](docs/dos-and-donts.md) | Rules for data, privacy, AI, design and animation |
| [Research report](docs/research/data-sources.md) | How to get each kind of data, costs, build phases and open questions |
| [Research notes](docs/research/notes) | Detailed findings with sources |

## Planned stack

- iOS app in SwiftUI, with Metal for a few effects
- Cloudflare Workers, with PlanetScale Postgres in Mumbai
- Sign in with Apple only
- Email as the only data source for now
