# iOS design, Liquid Glass and platform surfaces for a one-page finance app

Researched 29 December 2026. Apple HIG, SwiftUI and support pages were read directly on that date; their content can change. Current OS is iOS 27 (iOS 27.3 shipped 14 December 2026 — [MacRumors](https://www.macrumors.com/2026/06/10/how-liquid-glass-is-changing-in-ios-27/), sidebar news item). "Inferences" are the researcher's own recommendations, not Apple rules.

## 1. What is the state of Liquid Glass, which SwiftUI APIs matter, and where should glass be used or avoided?

### Takeaway
Liquid Glass is now effectively mandatory: iOS 27 refined it, added a user transparency slider, and removed the opt-out for apps built with the iOS 27 SDK. Apple's central rule fits a minimal finance app well: glass is for navigation and controls only, so balances, cards, lists and charts belong on plain, opaque or standard-material content surfaces.

### Cited Findings

**What changed in iOS 27 (WWDC26, June 2026)**
- Apple says it tuned Liquid Glass to diffuse complex content behind it more effectively, and added a darkened edge and brighter specular highlights. A new Settings slider runs from "ultra clear to fully tinted". Apps already using Liquid Glass get this without recompiling — [WWDC26 Platforms State of the Union](https://developer.apple.com/videos/play/wwdc2026/102/)
- When content scrolls under floating bars, a uniform toolbar now appears across the top to keep text legible. It is automatic for standard toolbars and adjustable with the existing scroll edge effect APIs — [MacRumors, 10 June 2026](https://www.macrumors.com/2026/06/10/how-liquid-glass-is-changing-in-ios-27/)
- A designer blog, working from the first beta, reports that the default scroll edge effect became a harder blur with a border, dark-mode glass became lighter, and prominent buttons gained better label contrast — [Design for Native, 10 June 2026](https://designfornative.com/what-designers-need-to-know-about-ios-27/) (secondary source, beta 1; re-check on the shipping OS)
- The opt-out key `UIDesignRequiresCompatibility` is ignored when building for iOS 27 or later — [Apple documentation](https://developer.apple.com/documentation/bundleresources/information-property-list/uidesignrequirescompatibility)
- From April 2027, App Store uploads must be built with the iOS 27 SDK and target iOS 15 or later — [Apple, Submit your apps](https://developer.apple.com/ios/submit/). The current rule, since 28 April 2026, is the iOS 26 SDK — [Upcoming requirements](https://developer.apple.com/news/upcoming-requirements/)
- iPhone apps rebuilt with the latest SDK are automatically opted in to resizing (iPhone Mirroring, iPad) — [WWDC26 State of the Union](https://developer.apple.com/videos/play/wwdc2026/102/). September 2026 SwiftUI updates also added APIs for the foldable iPhone Duo: hinge state, reserved regions and arrangement views — [SwiftUI updates](https://developer.apple.com/documentation/updates/swiftui)

**Where Apple says NOT to use glass**
- "Don't use Liquid Glass in the content layer." Use standard materials there instead. The exception is transient interactive controls such as sliders and toggles — [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- "Use Liquid Glass effects sparingly"; limit custom glass to the most important functional elements — [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- Avoid "overcrowding or layering Liquid Glass elements on top of each other" — [Adopting Liquid Glass](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass)
- Use the clear variant only over visually rich backgrounds such as photos and video. Use regular where there is significant text. Over bright content, Apple suggests a 35% dark dimming layer behind clear glass — [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- Remove custom backgrounds from bars, sheets and popovers; they interfere with system glass and scroll edge effects — [Adopting Liquid Glass](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass)
- Apply colour to glass sparingly, for status indicators or primary actions, and put it on the background rather than the symbol or text — [HIG Color](https://developer.apple.com/design/human-interface-guidelines/color)

**Where glass belongs**
- It is a distinct functional layer for controls and navigation (tab bars, toolbars, sidebars) floating above content — [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- Standard bars, sheets, popovers and controls adopt it automatically, and adapt to Reduce Transparency, Increase Contrast, Reduce Motion and the user's preferred look. Custom elements must be tested against those settings — [Adopting Liquid Glass](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass)

**SwiftUI APIs**

| API | Since | Purpose |
|---|---|---|
| [`glassEffect(_:in:)`](https://developer.apple.com/documentation/swiftui/applying-liquid-glass-to-custom-views) | iOS 26 | Glass on a custom view; default is regular glass in a capsule; supports `.tint` and `.interactive()` |
| [`GlassEffectContainer`](https://developer.apple.com/documentation/swiftui/glasseffectcontainer) | iOS 26 | Groups several glass views for performance, blending and morphing |
| [`.buttonStyle(.glass)` / `.glassProminent`](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass) | iOS 26 | Preferred over hand-made glass buttons |
| [`tabBarMinimizeBehavior(_:)`](https://developer.apple.com/documentation/swiftui/view/tabbarminimizebehavior(_:)) | iOS 26 | Shrinks the tab bar on scroll |
| [`tabViewBottomAccessory(content:)`](https://developer.apple.com/documentation/swiftui/view/tabviewbottomaccessory(content:)) | iOS 26 | View above the tab bar; moves inline when the bar collapses |
| [`scrollEdgeEffectStyle(_:for:)`](https://developer.apple.com/documentation/swiftui/scrolledgeeffectstyle) | iOS 26 | `.automatic`, `.hard`, `.soft` |
| [`ToolbarSpacer`](https://developer.apple.com/documentation/updates/swiftui) | iOS 26 | Separates toolbar groups |
| [`toolbarMinimizationBehavior(_:for:)`](https://developer.apple.com/documentation/swiftui/view/toolbarminimizationbehavior(_:for:)) | iOS 27 | Navigation bar minimises on scroll |
| [`visibilityPriority`, `ToolbarOverflowMenu`, `topBarPinnedTrailing`](https://developer.apple.com/documentation/updates/swiftui) | June 2026 | Controls what stays visible as width shrinks |
| [Prominent tab role](https://developer.apple.com/documentation/swiftui/tabrole/prominent) | iOS 27 | One visually prominent trailing tab |
| [`swipeActionsContainer()`, `reorderable()`](https://developer.apple.com/documentation/updates/swiftui) | June 2026 | Swipe actions and reordering outside `List` |

- HIG says to prefer the automatic scroll edge style, and that edge effects are not decorative — [HIG Scroll views](https://developer.apple.com/design/human-interface-guidelines/scroll-views)
- HIG: use a tab bar "to support navigation, not to provide actions"; use a toolbar for actions — [HIG Tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars)
- HIG Toolbars: at most three groups, one prominent primary action on the trailing side, titles under 15 characters, and do not use the app name as a title — [HIG Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars)

### Inferences
- Build with standard SwiftUI bars, sheets and buttons and write almost no custom glass. That gives the "latest" look with the least work and inherits accessibility behaviour.
- Do not put balances on glass cards, however common that is in concept art. It contradicts the content-layer rule, and the user slider means the developer cannot control how transparent glass will look.
- "Add expense" should be a toolbar action, not a tab. A prominent tab used as an add button would conflict with the tab bar rule.
- Avoid fixed widths; the layout must survive resizing and iPhone Duo.

### Gaps
- No full list of HIG changes between September and December 2026 was found (the HIG "what's new" address tried returned 404).

## 2. What does the HIG say about charts, lists, typography for figures, sensitive data, widgets and empty states?

### Takeaway
The guidance favours few charts, a plain-language summary above each, lists for detail, system text styles, and hiding sensitive values wherever others may see them.

### Cited Findings

**Charts**
- "Not every collection of data needs to be displayed in a chart"; use a list or table when you only need to provide data. Keep charts simple and reveal detail gradually — [HIG Charting data](https://developer.apple.com/design/human-interface-guidelines/charting-data)
- Prefer common chart types. Bars suit category comparison and sums per period; lines suit change over time. Bar charts can work well with a zero lower bound — [HIG Charts](https://developer.apple.com/design/human-interface-guidelines/charts)
- Summarise the main message in text, keep axis labels short, and provide accessibility labels — [HIG Charts](https://developer.apple.com/design/human-interface-guidelines/charts)

**Lists and layout**
- Rows are well suited to scannable text; keep item text succinct; use a disclosure indicator for drill-down and an info button only for more information about a row — [HIG Lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables)
- In the new design, lists have taller rows, more padding and larger section corner radii, and section headers use title-style capitalisation instead of all capitals — [Adopting Liquid Glass](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass)

**Typography and colour**
- iOS default text size is 17 pt and minimum is 11 pt. Avoid Ultralight, Thin and Light weights. Use built-in text styles to get Dynamic Type — [HIG Typography](https://developer.apple.com/design/human-interface-guidelines/typography)
- SwiftUI has [`monospacedDigit()`](https://developer.apple.com/documentation/swiftui/view/monospaceddigit()) for fixed-width digits and [`contentTransition(.numericText(value:))`](https://developer.apple.com/documentation/swiftui/contenttransition/numerictext(value:)) (iOS 17+) for animated number changes
- Do not rely solely on colour to convey information; add text or glyphs. The meaning of red differs between cultures — [HIG Color](https://developer.apple.com/design/human-interface-guidelines/color)
- The HIG lists a 4.5:1 minimum contrast ratio — [HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)

**Sensitive data**
- The app-switcher snapshot "must not contain any sensitive user information"; remove it when entering the background — [Apple, Preparing your UI to run in the background](https://developer.apple.com/documentation/uikit/preparing-your-ui-to-run-in-the-background)

**Widgets**
- Consider showing when the data was last updated if people may look more often than you can refresh. Show content quickly "without hiding stale data behind placeholder content" — [HIG Widgets](https://developer.apple.com/design/human-interface-guidelines/widgets)
- Small widgets typically show a single piece of information; avoid text under 11 pt; support light, dark, clear and tinted appearances — [HIG Widgets](https://developer.apple.com/design/human-interface-guidelines/widgets)

**Empty states, loading, data entry, motion**
- Give clear next steps on blank screens — [HIG Writing](https://developer.apple.com/design/human-interface-guidelines/writing). SwiftUI's [`ContentUnavailableView`](https://developer.apple.com/documentation/swiftui/contentunavailableview) (iOS 17+) is the standard component
- Show something as soon as possible while loading — [HIG Loading](https://developer.apple.com/design/human-interface-guidelines/loading)
- Get information from the system where possible and prefill sensible defaults — [HIG Entering data](https://developer.apple.com/design/human-interface-guidelines/entering-data)
- Generally avoid adding motion to frequent interactions — [HIG Motion](https://developer.apple.com/design/human-interface-guidelines/motion)

### Inferences
- One small chart on the main page is enough (monthly spend bars or a net worth line), with a sentence above it such as "₹12,400 less than last month".
- Right-align amounts, use monospaced digits, and make the headline figure the only large number on the page.
- Mark direction with a sign or arrow as well as colour.

### Gaps
- The HIG pages read contain no rule specific to formatting money or tabular figures.

## 3. Which platform surfaces fit, and what minimum iOS version is sensible?

### Takeaway
Best fits, in order: Face ID lock with app-switcher redaction, an "Add expense" App Intent (Siri, Shortcuts, Action button, Control Center), then one or two privacy-aware widgets. Live Activities are a poor fit. Target iOS 26 minimum for the App Store and build with the iOS 27 SDK; for personal use alone, iOS 27 only is simplest.

### Cited Findings

**Adoption figures**

| Source | Date | Figures |
|---|---|---|
| [Apple App Store](https://developer.apple.com/support/app-store/) | 7 June 2026 | iPhones from the last four years: iOS 26 86%, iOS 18 11%, earlier 3%. All iPhones: 79%, 14%, 7% |
| [TelemetryDeck](https://telemetrydeck.com/survey/apple/iOS/majorSystemVersions/) | End November 2026 | iOS 27 60.67%, iOS 26 32.18%, iOS 18 5.43%. Skews American/European and indie; includes iPad |
| [StatCounter, India](https://gs.statcounter.com/ios-version-market-share/mobile/india) | November 2026 | iOS 27.2 22.07%, 26.6 21.47%, 27.0 17.51%, 26.5 9.74%, 18.7 5.9%, 26.7 3.4% (web traffic, top minor versions only) |

- Apple had not published iOS 27 adoption at the time of research; its page still showed June 2026 data — [Apple App Store](https://developer.apple.com/support/app-store/)
- Capgo lists iOS 27 at 35.9% (data to 26 December 2026), which conflicts with TelemetryDeck — [Capgo](https://capgo.app/ios-distribution-chart/) (seen only in a search summary; method unclear)

**Surfaces**

| Surface | Verified capability or limit | Fit (inference) |
|---|---|---|
| Face ID in app | LocalAuthentication; needs `NSFaceIDUsageDescription` — [Apple](https://developer.apple.com/documentation/localauthentication/logging-a-user-into-your-app-with-face-id-or-touch-id) | Essential |
| System app lock | Users can require Face ID for downloaded apps; content is then kept out of notification previews, search and Siri suggestions — [Apple Support](https://support.apple.com/guide/iphone/lock-or-hide-an-app-iph00f208d05/ios) | Free fallback for v1 |
| `privacySensitive()` | Marks views that are redacted **when a privacy redaction reason is applied** — [Apple](https://developer.apple.com/documentation/swiftui/view/privacysensitive(_:)) | Essential in widgets |
| Widgets | Typically 40–70 refreshes per day for a frequently viewed widget, roughly every 15–60 minutes — [WidgetKit](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date). Users can hide sensitive values on the Lock Screen; whole-widget Data Protection is available — [WidgetKit](https://developer.apple.com/documentation/widgetkit/creating-a-widget-extension) | Good: month spend, next card due |
| Controls | Buttons or toggles for Control Center, Lock Screen and Action button — [HIG Controls](https://developer.apple.com/design/human-interface-guidelines/controls) | Good: "Add expense" |
| App Intents and Siri | iOS 27 adds app schemas, `UndoableIntent` and long-running intents. The December 2026 Siri AI **Developer Preview** adds custom tools and per-entity authentication policies — [App Intents updates](https://developer.apple.com/documentation/updates/appintents) | Good; do not depend on the preview |
| Live Activities | For events with a defined start and end, up to eight hours; avoid sensitive information — [HIG Live Activities](https://developer.apple.com/design/human-interface-guidelines/live-activities) | Poor |
| Foundation Models (on device) | iOS 26+; the iOS 27 model follows instructions better, accepts images and works with a Vision OCR tool — [Apple updates](https://developer.apple.com/documentation/updates/foundationmodels). Needs iPhone 15 Pro, iPhone 16 or later — [Apple Support](https://support.apple.com/en-us/121115). Availability must be checked at run time — [Apple](https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel) | Useful but optional: categorising, reading receipts and statements |
| FinanceKit | Apps must be distributed on the US or UK App Store — [Apple FinanceKit](https://developer.apple.com/financekit/). Also needs an organisation-level developer account and an Apple-approved entitlement — [documentation](https://developer.apple.com/documentation/financekit) | **Not usable for Indian accounts** |

### Inferences
- iOS 26 + iOS 27 covers about 93% in TelemetryDeck's sample. Supporting iOS 18 would add about 5 points but require a second, non-glass design.
- Use `if #available(iOS 27, *)` for toolbar minimising and the prominent tab role; nothing essential here needs iOS 27.
- `privacySensitive()` alone does not hide content in the app switcher. The app must cover or redact itself when the scene becomes inactive.
- On-device AI output should be a suggestion the user confirms, never a silent change to an amount.

### Gaps
- No India-specific figures from Apple. Apple's current list of Apple Intelligence languages was not checked line by line for Indian languages.

## 4. How should the app show freshness and trust when balances are live, estimated or manual?

### Takeaway
Show provenance per account rather than once per page. Established apps put a relative or absolute "last updated" line under each account and flag broken connections separately. No source reviewed offers a complete live/estimated/manual labelling system, so the scheme below is a proposal.

### Cited Findings
- ANZ Plus shows "Last shared at 10:05 pm AEDT" under every external account, beside its balance — [Mobbin](https://mobbin.com/screens/453cc41e-f034-4c62-867b-1be5e2740aa6)
- Lloyds shows a status badge per connection ("Active", "Reconfirm"), the first-connected date and "Data last updated on 04 Jul 2026 at 17:41" — [Mobbin](https://mobbin.com/screens/c0a6d47a-dc78-4b5c-8933-a7faae2a7611). This is a close analogue for consent-based Indian account data
- Wealthfront groups accounts under "Up to date — no action needed" with "3 hours ago", and offers "Track real estate" and "Add account manually" beside linking — [Mobbin](https://mobbin.com/screens/8970f849-c032-4126-85a2-dd1906961593)
- Chime shows "Synced 16 minutes ago" — [Mobbin](https://mobbin.com/screens/c9faebd2-88f7-4eae-82e7-a06958b1ecea)
- Origin confirms a refresh with a brief "Accounts synced" message — [Mobbin](https://mobbin.com/screens/0cd80488-8890-4593-ba39-2d5e50e3b341)
- Copilot Money's manual accounts cover cards, bank accounts, investments, loans, real estate and cash. Today's balance is editable, but historic balances cannot be imported — [Copilot help](https://help.copilot.money/en/articles/10682991-understanding-manual-accounts)
- Monarch values property via Zillow and vehicles via VinAudit for US members only; otherwise values are updated by hand — [Monarch help](https://help.monarch.com/hc/en-us/articles/4404739126548) (seen in a search summary; the page blocked direct access)

### Inferences
Proposed states, each with text and a glyph, never colour alone:

| State | Row caption example | Typical source |
|---|---|---|
| Synced | "Updated 2 h ago" | Aggregator or API |
| Estimated | "≈ ₹4.2L · from 14 Dec statement + SMS" | Balance calculated from last known value plus alerts |
| Manual | "You entered · 3 Nov" | PPF, land, car |
| Needs attention | "Last updated 12 Dec · Reconnect" | Expired consent or failed sync |

- Synced is the normal case, so keep it quiet. Draw attention only to stale or broken accounts.
- Prefix any total that includes estimates with "≈" and let a tap explain it: "₹X synced, ₹Y estimated, ₹Z entered by you".
- Set the staleness threshold by asset type: hours for bank balances, one trading day for stocks and mutual fund values, months for EPF, a year for land.
- Never replace an old value with a blank or zero on sync failure; keep the value and its date.
- Store source, as-of date and confidence with every balance from day one. It is hard to add later.

### Gaps
- No research was found measuring how such labels affect trust.

## 5. Which finance apps are recognised for minimal design, and what works on a single page?

### Takeaway
Copilot Money is the only finance app found on the Apple Design Awards pages checked for 2024–2026. The most transferable model is its Accounts screen: one headline number, one small chart, then collapsible groups with subtotals.

### Cited Findings
- Copilot Money was a 2024 Apple Design Award finalist in Innovation — [Apple Design Awards 2024](https://developer.apple.com/design/awards/2024/)
- A keyword check of the [2025](https://developer.apple.com/design/awards/2025/) and [2026](https://developer.apple.com/design/awards/) pages found no finance app
- Tide Guide, a 2026 winner, is a useful non-finance reference: Apple credits it with integrating the new design and Liquid Glass around rich charts — [Apple Design Awards 2026](https://developer.apple.com/design/awards/)

**Observed screens (dates of capture vary; some may predate current versions)**
- **Copilot Money:** net worth and small chart with range picker, then collapsible Credit cards, Depository and Investments groups, each with a subtotal and "Add"; cards appear as small card art — [Mobbin](https://mobbin.com/screens/a08a18eb-1466-4e3a-9061-feb895695153)
- **Quicken:** net worth split into Banking, Property & Debt and Investments, with recent spending below — [Mobbin](https://mobbin.com/screens/c64ce941-0c91-4a50-9c99-3f43992c05df)
- **Cash App:** one large balance with a hide toggle, a few plain white cards and a three-item icon-only floating bar — [Mobbin](https://mobbin.com/screens/a94b5872-01a9-4cc6-a8ed-b838dfc3b1ef)
- **Monzo:** two summary tiles ("Total this month", "Still to pay") above a payment calendar — [Mobbin](https://mobbin.com/screens/acb0b2d4-d563-44f7-be73-dc0029ba63ba)
- **Apple Card:** launched with merchant names and locations in place of raw descriptors, colour-coded categories, and weekly and monthly summaries — [Apple Newsroom, 2019](https://www.apple.com/newsroom/2019/03/introducing-apple-card-a-new-kind-of-credit-card-created-by-apple/). Its activity view offers week, month and year, and states how much more or less was spent than in the previous period — [Apple Support](https://support.apple.com/en-us/102329)

### Inferences
**Proposed starting information architecture: one scrolling page, no tab bar in version 1**

1. **Header:** net worth (or cash available, user's choice), hide toggle, one line on change and freshness.
2. **Cards:** outstanding, due date, compact card art.
3. **Bank accounts:** balance and freshness per account.
4. **Spending this month:** total, comparison sentence, small bar chart, five latest expenses with payment app (such as the UPI app) as secondary text, "See all".
5. **Investments:** one row per type (Indian stocks, US stocks, mutual funds, NPS, PPF, EPF, FDs) with value and freshness.
6. **Things you own:** land, cars and other large purchases.

- Bottom toolbar: Search and one prominent Add button. Tapping a row pushes to detail. Adding uses a half-height sheet with amount first and date and category prefilled.
- Groups are collapsible and reorderable, and empty groups shrink to a single "Add" row, so seven investment types do not make the page long.
- Treat land and cars as both a purchase and an asset. Exclude them from "spending this month" by default (with a visible toggle), or one purchase will swamp every chart.
- Count credit card spending when the purchase happens and treat the bill payment as a transfer, to avoid double counting.
- Add tabs only if the page proves too long. Two or three (Overview, Activity, Investments) would then be the natural split.

### Gaps
- Revolut and CRED overview screens were not examined; only their motion entries on 60fps.design were seen. "Excellent design" beyond the Apple award is a matter of opinion.

## 6. Indian number formatting, abbreviations and hiding amounts

### Takeaway
Use Foundation's currency formatter with the `en_IN` locale; it should give lakh/crore grouping and "L"/"Cr" abbreviations without custom code. Confirm on a device, because this was tested with the same class of locale data, not in Swift.

### Cited Findings
- Compact notation on currency styles, `.notation(.compactName)`, needs iOS 18 or later — [Apple, Decimal currency notation](https://developer.apple.com/documentation/foundation/decimal/formatstyle/currency/notation(_:)), [Notation options](https://developer.apple.com/documentation/foundation/numberformatstyleconfiguration/notation)
- Researcher's own test on 29 December 2026 using Node.js `Intl.NumberFormat` (ICU 78.3, CLDR 48), INR, compact with two decimals. No web source:

| Value | `en-IN` full | `en-IN` compact | `hi-IN` compact | `en-US` compact |
|---|---|---|---|---|
| 99,999 | ₹99,999.00 | ₹1.00L | ₹1.00 लाख | ₹100.00K |
| 1,23,456.50 | ₹1,23,456.50 | ₹1.23L | ₹1.23 लाख | ₹123.46K |
| 1,23,45,678 | ₹1,23,45,678.00 | ₹1.23Cr | ₹1.23 क॰ | ₹12.35M |
| 1,23,45,67,890 | ₹1,23,45,67,890.00 | ₹123.46Cr | ₹1.23 अ॰ | ₹1.23B |

**Hiding amounts: observed patterns**
- Starling: press the balance to hide it, tap to reveal — [Mobbin](https://mobbin.com/screens/c0bd14a5-8813-433b-aa36-ff129752b438)
- Neo Financial: eye icon labelled "Private mode" replaces every balance with a neutral bar — [Mobbin](https://mobbin.com/screens/f3319897-2b2d-43cf-87a8-9e14fd662f37)
- Binance: masks amounts with asterisks but leaves the allocation donut visible — [Mobbin](https://mobbin.com/screens/6bb6bb66-887a-4f78-8ff1-7a882f376c51)
- QuestMobile: hides total equity but still shows "Down $844.75" — [Mobbin](https://mobbin.com/screens/d03e06c6-d3fe-4534-b2c1-528aa99ec9a5)

### Inferences
- Set the locale explicitly (`Locale(identifier: "en_IN")`) for rupees. A phone set to US English would otherwise show K/M/B.
- Use compact form only for headlines, widgets and chart axes; show exact rupees in rows and details. Drop paise except in transaction detail. Note that rounding turns ₹99,999 into ₹1.00L.
- Show US stocks in rupees with the dollar value and exchange-rate date beneath.
- Hiding must cover everything that reveals amounts: changes, chart axes, widgets and VoiceOver labels. QuestMobile's leaked change figure is the mistake to avoid.
- Use `Decimal` or integer paise for money, never floating point.

### Gaps
- Swift output not verified; no Swift toolchain was available.

## 7. What does 60fps.design offer, and which motion patterns are relevant?

### Takeaway
60fps.design is a curated library of recorded iOS interactions with a finance category that includes several Indian apps. For a minimal app, only four or five patterns are worth borrowing.

### Cited Findings
- On 29 December 2026 the site listed 2,222 shots, 509 apps, 209 motion entries and 243 snippets, filterable by gesture, pattern, effect and element, including Ticker, Show/Hide, Graph, Counter, Empty State and Liquid Glass — [60fps finance category](https://60fps.design/apps/category/finance)
- The finance category includes Apple Wallet, Stocks, Cash App, Revolut, Wise, CRED, Fi Money, Jupiter, Kuvera, PhonePe, Slice, Smallcase, Navi and WintWealth — [60fps finance category](https://60fps.design/apps/category/finance)
- PRO costs $15 a month or $150 a year — [Pricing](https://60fps.design/pricing). The MCP server is a separate plan at $29 a month or $69 a quarter per seat, with shot search, motion breakdowns and SwiftUI code — [60fps MCP](https://60fps.design/mcp)

**Relevant documented patterns**

| Pattern | Reference | Use here (inference) |
|---|---|---|
| Hide balances with crossfade to shimmering asterisks | [Family stealth mode](https://60fps.design/shots/family-stealth-mode-shimmer-effect-interaction) | Hide toggle |
| Digits and commas slide as the user types | [Family number input](https://60fps.design/shots/family-number-input-commas-shift-place-interaction) | Add expense, with lakh grouping |
| Scrub a graph; value and arrow update | [Family graph scrubbing](https://60fps.design/shots/family-scrubbing-graph-arrow-direction-up-down-interaction) | Investment detail |
| Line morphs and stats tick on range change | [Family price charts](https://60fps.design/shots/family-fluid-price-charts-animation) | Week, month, year switch |
| Card expands into a full screen and back | [Family card to screen](https://60fps.design/shots/family-wallet-card-morph-to-screen-transition) | Card to detail |
| Transaction rows expand and collapse in a preview | [Revolut transactions](https://60fps.design/shots/revolut-number-of-transactions-interaction) | Recent expenses preview |

### Inferences
- Most can be approximated with system features: `.contentTransition(.numericText())`, navigation zoom transitions, Swift Charts selection and standard springs.
- Skip the 3D cards, video intros and reward animations associated with CRED. They work against "simple and minimal" and Apple's advice to avoid motion on frequent interactions.
- Respect Reduce Motion for all of these.

### Gaps
- Shots were identified from page descriptions, not watched. Exact timings and springs were not captured. The paid MCP was not used.
