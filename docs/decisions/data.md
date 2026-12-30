# Decisions: Getting the data

Where the figures come from. The findings and sources are in `docs/research/data-sources.md`. Part of `docs/decisions.md`, the index. Oldest first, add new ones at the end.

## Email is the only source, for now (owner, 29 Dec 2026)

"We will use email for all." Account Aggregators were the first choice until the research; they need a registered company. No iOS Shortcuts: "It should be seamless."

Proposed for gaps: one small manual step each, then calculated forward.

## The first accounts (owner, 29 Dec 2026)

HDFC Bank, ICICI Bank and Wise. HDFC credit cards: Regalia Gold, Millennia and Swiggy.

## History (owner, 29 Dec 2026)

Import everything available. The owner chooses how far back to go.

## How email arrives (proposed, 29 Dec 2026)

One Gmail filter forwards bank and investment emails to a private address. The app never has access to the inbox.

## Reading an email (proposed, 29 Dec 2026)

Fixed parsers, one per bank and email type. What can't be read goes to "Needs review". The on-device model was added the next day: "Apple's on-device model helps read bank emails", below.

## PDF statements (proposed, 29 Dec 2026)

Unlocked and read on the iPhone, so passwords never reach the server. Ask once per statement type and keep the password in the Keychain.

## Later sources (proposed, 29 Dec 2026)

INDmoney's MCP first, Account Aggregator second.

## Apple's on-device model helps read bank emails (owner, 30 Dec 2026)

"Lets do it", to "Reading amounts, shops and dates from bank emails, once we connect Gmail for real". Gmail stays unconnected for now, so this is built and tested on made-up emails.

Proposed: rules read the wording they know, and the model is asked only about the rest. It names the shop and the kind of email. Plain code reads every amount, date and number. What isn't certain is asked about and never counted. How, and the results: `docs/research/reading-emails.md`.
