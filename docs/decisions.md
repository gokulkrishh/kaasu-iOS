# Decisions

Last updated 29 December 2026.

**[You]** is the owner's decision. **[Proposed]** is a recommendation that can still change. Nothing has been built or tested yet.

| Area | Decision | Status |
|---|---|---|
| Repo name | kaasu (காசு, Tamil for coins or cash) | [You]; also the app's working name, App Store availability not checked [Proposed] |
| Product | Simple one-page iOS app, strictly read-only, no budgets | [You] |
| Source | Email is the only source for all data, for now | [You] |
| Gaps in email | One small manual step each, then calculated forward | [Proposed] |
| First accounts | HDFC Bank, ICICI Bank, Wise; HDFC credit cards: Regalia Gold, Millennia, Swiggy | [You] |
| How email arrives | One Gmail filter forwarding to a private address; no inbox access | [Proposed] |
| Set-up | Seamless; no iOS Shortcuts required | [You] |
| History | Import all available; the user chooses how far back | [You] |
| AI | Financial data never reaches a cloud AI | [You] |
| Parsing | Fixed parsers per bank and email type; unreadable mail goes to "Needs review" | [Proposed] |
| Categories | Automatic | [You] |
| Category order | Corrections, merchant list, rules, Apple's on-device model, then one tap | [Proposed] |
| PDF passwords | Ask once per statement type; keep them in the iPhone Keychain | [Proposed] |
| Development data | Redacted samples and a test database; no AI tools on live data | [Proposed] |
| Server | Cloudflare with PlanetScale | [You] |
| Database | Postgres, created in Mumbai from the start | [Proposed] |
| Login | Sign in with Apple only | [You] |
| Privacy lock | Amounts blurred until Face ID, on by default from sign-up | [You] |
| Lock strength | Token and data key released only after Face ID; passcode fallback | [Proposed] |
| Currency | Rupees first; US holdings keep dollars with live conversion | [You] |
| Car | Current value from the insurance policy | [You]; labelled an estimate [Proposed] |
| Land | Show purchase price and estimated value | [You] |
| Land in net worth | Purchase price by default | [Proposed] |
| Large purchases | Count in that month's spending | [You]; shown as a separate part of the total [Proposed] |
| Card bills and own transfers | Never counted as spending | [Proposed] |
| Loans and card dues | Included | [You] |
| Family | Not in version 1; the data model must allow it | [You] |
| Design | Latest Apple guidelines with Liquid Glass | [You]; glass on controls only [Proposed] |
| Cards | A wallet that opens into a rising stack | [You]; total dues readable while closed [Proposed] |
| Main screen | One scrolling page: net worth, wallet, bank accounts, spending this month, investments, things you own, loans. No tab bar; Search and Add float at the bottom. [Design](https://claude.ai/artifact/L1TNCk2EkgsKT9QpmVMLRy), made-up data only | [Proposed] |
| Wallet look | Worn brown leather | [You]; rubbed edges, visible stitching and காசு pressed into the leather [Proposed] |
| Card look | Each card looks like the bank's real card | [You]; nothing drawn over the card face, so dues are listed on the wallet when it opens [Proposed] |
| Accent colour | Blue, not red or green | [You]; shade `#2456C7` [Proposed] |
| UPI app unknown | The expense row shows a small "Which app?" button instead of guessing | [Proposed] |
| Animation | Metal for a few high-quality effects, including cards and banks | [You]; Reduce Motion version for each [Proposed] |
| Minimum version | iOS 26, built with the iOS 27 SDK | [Proposed] |
| Later upgrades | INDmoney MCP first, Account Aggregator second | [Proposed] |
| Company | None at present | [You]; form one before the App Store [Proposed] |
| Car bought on a loan | Full price counts in the purchase month; later EMIs count only the interest | [Proposed] |
| PDF statements | Unlocked and read on the iPhone, so passwords never reach the server | [Proposed] |

The reasons are in the [research report](research/data-sources.md). The working rules are in [dos-and-donts.md](dos-and-donts.md).

## Still to find out

1. Which bank, investment, insurance and loan emails actually arrive. The owner checks their own inbox, not with an AI tool.
2. Whether bank alerts survive Gmail forwarding with their sender check intact.
3. Whether ICICI emails UPI payments made in Google Pay or PhonePe, tested after 7 January 2027.
4. Which country the Wise account is registered in, and whether it is personal or business.

The full list, with the test for each, is in the report under "Open questions".
