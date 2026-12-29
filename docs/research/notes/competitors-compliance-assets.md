# Competitors, App Store and legal compliance, and physical-asset valuation (India, state as of 29 December 2026)

Scope note: this file reflects the latest architecture decisions: strictly read-only app, no budgets, data on the developer's own server (Cloudflare Workers + PlanetScale), Sign in with Apple as the only login, single user now, family accounts possible later. It is research, not legal advice. **[LAWYER]** marks points that need one. "Cited Findings" are what sources say; "Inferences" are the researcher's reasoning.

Source-quality note: some pages were read through an extraction tool rather than word by word. Primary texts read directly: DPDP Act 2023, DPDP Rules 2025 (Gazette), CERT-In Directions 2022, SEBI Investment Advisers Regulations (consolidated to 25 Nov 2025), a private-car policy wording on irdai.gov.in, Apple TN3194, Apple guideline footer date. App Store seller, rating and version data come from Apple's public iTunes lookup/search API for the India store, pulled 29 Dec 2026.

## How do current Indian apps get their data, and what do users complain about?

### Takeaway
Every serious automatic Indian tracker on iPhone combines routes, because no single one covers everything. Fold is the closest existing product to this app: Account Aggregator (AA) for banks and demat, Gmail for credit cards, MF Central for funds, manual entry for property and gold. SMS-reading apps are an Android category. Fi has wound down banking, Walnut is now an Amazon-owned lender, and Kuvera has been rebuilt by CRED.

### Cited Findings

**Fold (fold.money): the benchmark**
- Banks sync through AA with OTP consent; Fold does not read SMS or see net-banking passwords. **Credit cards are "not on Account Aggregator yet"**, so Fold reads alert and statement emails from a connected Gmail account, or from other mail providers by auto-forwarding — [Fold FAQ](https://fold.money/faq)
- Mutual funds come from MF Central by OTP; stocks and ETFs from CDSL/NSDL via AA (no cost basis or P&L yet); EPF via UAN; NPS via Protean/KFintech; credit score from Equifax (free) or CIBIL (Plus). PPF, FDs, property, gold and other assets are entered by hand. Insurance is by forwarded policy email or PDF upload — [Fold FAQ](https://fold.money/faq)
- Refresh: bank data once a day; manual refreshes 5 a month (Lite) or 15 (Plus); card transactions "within seconds"; mutual funds every 14 days (Lite) or 5 days (Plus) — [Fold FAQ](https://fold.money/faq)
- Coverage in December 2026: 26 banks and 23 card issuers; Amex on Plus only; joint, corporate and LLP accounts not supported — [Fold FAQ](https://fold.money/faq)
- Pricing: Lite free; Plus ₹999/year; lifetime "Believer" ₹24,999 — [Fold FAQ](https://fold.money/faq). The App Store also lists ₹349 monthly and ₹799 quarterly products, though the FAQ says Plus is yearly only — [App Store](https://apps.apple.com/in/app/fold-money/id1626994334)
- Regulatory position: certified FIU in the AA system, SEBI-registered Investment Adviser (INA000018072), data in AWS India, AES-256, ISO 27001. It says it cannot move money — [Fold FAQ](https://fold.money/faq)
- iOS versus Android: same core app; lock-screen widgets are iPhone only — [Fold FAQ](https://fold.money/faq)
- Fold MCP (Plus/Believer) exposes the user's bank, card, investment and net-worth data to Claude; it cannot move money, but can edit items inside Fold — [Fold MCP](https://fold.money/mcp)
- Status: live, version 2.65.1 on 26 Dec 2026, 4.58 from 1,452 India ratings, seller Lunchbrake Classic Private Limited — [iTunes lookup](https://itunes.apple.com/lookup?id=1626994334&country=in)
- Complaints: Fold's help centre says HDFC data can lag about 12 hours and banks such as ICICI do not share data at weekends — [Fold help](https://help.fold.money/hc/en-us/articles/17258466324498-Why-doesn-t-my-balance-or-transactions-match-with-my-bank-app). A Google Play reviewer reports Gmail sync for card bills not working; Fold replied that bills paid outside Fold must be marked paid manually — [Google Play](https://play.google.com/store/apps/details?id=money.fold.marble&hl=en-US). In 2023 (beta) users complained of few banks and failed fetches — [OfficeChai, Sept 2023](https://officechai.com/startups/fintech-app-fold-money-trolled-appearing-to-scold-a-user-for-reporting-bugs/)

**INDmoney**
- Syncs through depositories and account aggregators; real estate, gold and ESOPs can be added manually; tracking is free — [INDmoney net worth](https://www.indmoney.com/networth)
- An older Money9 article says users can connect Gmail for automatic tracking, limited to whitelisted senders — [Money9](https://www.money9.com/news/digital-money/how-much-do-apps-know-about-your-money-11455.html). Not confirmed in a current INDmoney document.
- The iOS privacy label declares "emails or texts", precise location, contacts and financial info, and identifiers used **to track** the user — [App Store](https://apps.apple.com/in/app/id1450178837)
- Status: 4.71 from 109,817 ratings, v7.2.0 on 27 Dec 2026 — [iTunes lookup](https://itunes.apple.com/lookup?id=1450178837&country=in). An August 2025 reviewer describes 3 to 4 weeks for account creation and generic support — [App Store](https://apps.apple.com/in/app/id1450178837)

**CRED / CRED Money**
- CRED Money launched July 2024 on the AA framework with Finvu as AA partner — [TechCrunch](https://techcrunch.com/2024/07/24/cred-launches-personal-finance-manager-for-indias-affluent/)
- Net-worth view announced 15 Sept 2025 covers mutual funds, stocks, NPS, FDs, digital gold and bank balances; property is not mentioned — [CRED newsroom](https://newsroom.cred.club/the-affluent-can-now-track-and-grow-their-true-net-worth-on-cred/)
- Privacy label includes "emails or texts" and contacts. Reviews complain of a cluttered interface, weak rewards, bot support and privacy (Nov 2025) — [App Store](https://apps.apple.com/in/app/id1428580080). 4.84 from 626,074 ratings, v6.2.0 on 26 Nov 2026 — [iTunes lookup](https://itunes.apple.com/lookup?id=1428580080&country=in)

**Kuvera**
- Owned by CRED since 2024 — [TechCrunch](https://techcrunch.com/2024/02/06/cred-acquires-mutual-fund-startup-kuvera-in-wealth-management-push/). Rebuilt in April 2026 around allocation, review and surplus funds, and still separate from the main CRED app — [YourStory](https://yourstory.com/2026/04/cred-upgrades-its-wealth-management-platform-kuvera)
- Android reviews in May and June 2026 criticise the redesign, including app and web showing different percentages for the same fund — [AppBrain](https://www.appbrain.com/app/kuvera-surplus-mutual-funds/com.gooogle.android.kuvera.app)

**Jupiter**
- Links external bank accounts for a combined balance and tracks 10+ credit cards — [Jupiter Money](https://jupiter.money/money). Its spend view across Jupiter and linked banks **excludes self-transfers** (2023 post) — [Jupiter community](https://community.jupiter.money/t/revamped-spends-tracking-on-jupiter/43196/46)
- Has an RBI prepaid-instrument licence — [Outlook Business](https://www.outlookbusiness.com/corporate/jupiter-receives-rbi-approval-for-prepaid-payment-instrument-license). Live, v26.12.2 on 26 Dec 2026, 4.65 from 55,138 ratings — [iTunes lookup](https://itunes.apple.com/lookup?id=1507748747&country=in)

**Fi (wound down banking)**
- Fi told customers in March 2026 that banking in the Fi app would stop; accounts stay with Federal Bank — [TechCrunch, 11 Mar 2026](https://techcrunch.com/2026/03/11/india-neobank-fi-winds-down-banking-services-on-its-platform). A co-founder left as it moved to B2B — [Inc42](https://inc42.com/buzz/fi-money-cofounder-sumit-gwalani-quits-amid-mounting-financial-struggles/)
- Fi's App Store ID returned no result for India or the US on 29 Dec 2026 — [iTunes lookup](https://itunes.apple.com/lookup?id=1531564767&country=in)

**Axio (formerly Walnut)**
- Amazon completed its purchase of Axio on 4 Sept 2025 after RBI approval; the coverage is about lending — [Business Standard](https://www.business-standard.com/amp/companies/news/amazon-completes-axio-acquisition-secures-direct-lending-license-in-india-125090400781_1.html)
- SMS-parsing and Android only; the listing stresses pay-later, loans and FDs; no cross-device sync — [FinArt comparison](https://finart.app/best-expense-tracker-apps-india/) (**competitor-written**). APKs were still being published in July 2026 — [APKMirror](https://www.apkmirror.com/?p=14961021)
- Name trap: "Axio Money: Expense Tracker" on the India App Store is an unrelated app by an individual seller — [iTunes lookup](https://itunes.apple.com/lookup?id=6780629197&country=in)

**Money Manager (Realbyte): manual**
- Manual entry; SMS help on Android only; light ads — [FinArt comparison](https://finart.app/best-expense-tracker-apps-india/) (competitor-written). 4.75 from 36,888 India ratings; ad-free version ₹99 one-off; both updated 29 Dec 2026 — [iTunes lookup](https://itunes.apple.com/lookup?id=560481810,564730202&country=in)

**New 2025-2026 iPhone-first Indian apps**

| App (seller) | Route on iPhone | First release |
|---|---|---|
| [ZeroTap](https://itunes.apple.com/lookup?id=6826873548&country=in) (MoneyTales EduTech Pvt Ltd) | Shortcuts automation passes bank SMS to the app; 23 banks; card bill payments not counted as spending; unreadable messages go to Review | Nov 2026 |
| [Quilro](https://itunes.apple.com/lookup?id=6831504498&country=in) (individual) | Shortcuts for bank texts; payment-app alerts "iOS 27 and later"; share or paste a message | Nov 2026 |
| [UPI Tracker](https://itunes.apple.com/lookup?id=6775892110&country=in) (individual) | Shortcuts | Jun 2026 |
| [Paytrace](https://itunes.apple.com/lookup?id=6814130407&country=in) (individual) | Share the GPay/PhonePe/Paytm/BHIM confirmation screenshot; read on device | Nov 2026 |
| [Penny](https://itunes.apple.com/lookup?id=6780589851&country=in) (individual) | Offline, manual plus Shortcuts; includes net worth | Jul 2026 |
| [Safebox: Wealth Tracker](https://itunes.apple.com/lookup?id=6753159618&country=in) (Beyondco Technologies Pvt Ltd) | Route not checked | Oct 2025 |

**Platform changes that matter**
- An AA "Financial Information User" is "an entity registered with and regulated by any financial sector regulator" — [RBI AA Directions, 28 Nov 2025](https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=12936)
- RBI announced on 7 Oct 2026 that depositories may add bank-deposit information to the Consolidated Account Statement (CAS) through AAs. One report says from 1 January — [Business Standard](https://www.business-standard.com/industry/banking/your-financial-life-one-statement-rbi-adds-bank-deposits-to-cas-soon-126100701276_1.html); another says by 31 December — [NiftyTrader](https://www.niftytrader.in/markets/rbi-cas-update-bank-deposit-demat-holdings/). It will not automatically cover every account — [Outlook Money](https://www.outlookmoney.com/banking/bank-deposits-may-soon-appear-in-consolidated-account-statements-what-it-means-for-investors)
- RBI said on 4 Dec 2026 it will extend AA to jointly held and legal-entity accounts; draft rules to follow, no date — [Inc42](https://inc42.com/buzz/rbi-to-expand-account-aggregator-framework-to-joint-legal-entity-accounts/)

### Inferences
- The realistic seamless stack matches Fold's: AA for banks and demat, email for cards, manual for land. Fold needed FIU status plus a SEBI registration to do it. An unregistered solo developer cannot be an FIU under the RBI definition.
- Email parsing is not only a fallback: it is the main route for **credit cards** even for a licensed AA app.
- Common complaints are stale balances, missed transactions and cross-selling. A minimal app can win by showing "as of" times, a small review queue, and no selling.
- If bank deposits do appear in CAS, the emailed CAS could become a single document with investments and bank balances. Unproven until a real 2027 CAS is seen.

### Gaps
- No systematic Reddit or review-mining evidence was retrievable; the complaint evidence is anecdotal.
- CRED Money's and INDmoney's current email-reading behaviour is inferred only from privacy labels.
- Fi's App Store removal date is unknown, and an empty lookup is not proof of deliberate removal.

## What do the best global apps do that a minimal app should borrow or avoid?

### Takeaway
Borrow Copilot-style review and polish, Monarch-style automatic asset values, and Kubera's everything-on-one-balance-sheet view. Avoid budgeting systems and high subscription prices. None of these solves Indian data.

### Cited Findings
- Copilot and Monarch returned US listings but nothing for India on 29 Dec 2026: [Copilot India](https://itunes.apple.com/lookup?id=1447330651&country=in), [Monarch India](https://itunes.apple.com/lookup?id=1459319842&country=in). US ratings: Copilot 4.75 (31,417) — [lookup](https://itunes.apple.com/lookup?id=1447330651&country=us); Monarch 4.89 (124,853) — [lookup](https://itunes.apple.com/lookup?id=1459319842&country=us)
- Monarch values vehicles from the VIN through VinAudit, refreshed monthly, and homes through Zillow; both US only. Other assets are manual accounts — [Monarch help](https://help.monarch.com/hc/en-us/articles/4404739126548)
- Kubera combines banks, brokerages, crypto, property and vehicles in one dashboard — [Jean Galea review](https://jeangalea.com/kubera-review). Essentials about $250/year — [Toolradar, checked 20 Dec 2026](https://toolradar.com/tools/kubera.md)
- YNAB: $109/year or $14.99/month, zero-based budgeting; Actual Budget: free and open source, self-hosted — [Beancount comparison](https://beancount.io/compare/copilot-alternatives) (vendor-written). YNAB is on the India store with only 120 ratings — [iTunes lookup](https://itunes.apple.com/lookup?id=1010865877&country=in)
- Monarch Core is $99.99/year and Plus $199.99/year — [CostBench](https://www.costbench.com/compare/copilot-money-vs-monarch-money/)

### Inferences
- **Borrow:** one net-worth number with a history line; automatic values with source and date; transfers and card payments excluded from spending; a short "needs review" list; merchant rules learnt from corrections.
- **Avoid:** budgets (already out of scope), envelope methods, many tabs, social or reward features, and unexplained estimates.

### Gaps
- Kubera's India bank coverage and rupee pricing were not confirmed. Vendor pricing pages were not checked directly.

## Which App Store rules apply, and is an individual developer account acceptable?

### Takeaway
Apple's text says money-management apps "should" come from the financial institution, and apps in regulated fields or needing sensitive user information "should" come from a legal entity. In practice many individuals have expense and net-worth trackers live on the India store, but those seen are mostly manual or on-device. An app holding linked bank and email data on a server is a weaker case. An individual account is fine for personal use; **use a registered company before public launch**.

### Cited Findings

**Who may submit** (guidelines last updated 16 October 2026)
- 3.2.1(viii): apps "used for financial trading, investing, or money management should be submitted by the financial institution performing such services and must have necessary licensing and permissions" where offered — [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- 5.1.1(ix): apps providing services in highly regulated fields "such as banking and financial services", "or that require sensitive user information", "should be submitted by a legal entity that provides the services, and not by an individual developer" — [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- Sole proprietors enrol as individuals and their legal name is shown as seller. Organisations must be legal entities (no trade names or DBAs), need a D-U-N-S number, a working website and a work email on that domain. In India enrolment is only through the Apple Developer app — [Apple enrollment help](https://developer.apple.com/support/enrollment/)
- Individuals with live money apps on the India store, 29 Dec 2026: UPI Tracker, Paytrace, Penny (includes net worth), Quilro — [lookup](https://itunes.apple.com/lookup?id=6775892110,6814130407,6780589851,6831504498&country=in). Windfall, also an individual seller, offers net worth and iCloud sync — [lookup](https://itunes.apple.com/lookup?id=6479275107&country=in)
- In a 2022 Apple forum thread about an app that **moves** money, the only reply (a user, not Apple) said a financial institution would have to submit it — [Apple forum](https://developer.apple.com/forums/thread/704470)

**Accounts and deletion**
- An app with account creation must offer account deletion inside the app. Apps without significant account features must work without login — [Guideline 5.1.1(v)](https://developer.apple.com/app-store/review/guidelines/)
- Deactivation is not enough; the account **and** associated personal data must be deleted. Developers may keep data the law requires but must say so. Support-only deletion flows are not allowed outside highly regulated industries — [Apple account deletion](https://developer.apple.com/support/offering-account-deletion-in-your-app/)
- Sign in with Apple: verify the identity token and authorization code on the server, store the refresh token securely, and call `/auth/revoke` on deletion. This is the only programmatic way to invalidate tokens. If no token is held, still delete the data and direct the user to revoke access manually. Handle the credential-revoked notification and the server-to-server `consent-revoked` event — [Apple TN3194](https://developer.apple.com/documentation/technotes/tn3194-handling-account-deletions-and-revoking-tokens-for-sign-in-with-apple.md)
- Rule 4.8 requires an extra privacy-preserving login only when an app uses a third-party or social login for the primary account — [Guideline 4.8](https://developer.apple.com/app-store/review/guidelines/)
- App Review needs a demo account or, with prior approval, a built-in demo mode — [Guideline 2.1](https://developer.apple.com/app-store/review/guidelines/)

**Privacy labels and AI**
- "Collect" means sending data off the device so that the developer or partners can access it beyond servicing the request in real time. On-device processing is not collection — [Apple privacy details](https://developer.apple.com/app-store/app-privacy-details/)
- Financial categories: Payment Info (card or bank account number), Credit Info (credit score), and Other Financial Info (salary, income, assets, debts) — [Apple privacy details](https://developer.apple.com/app-store/app-privacy-details/)
- Sharing personal data with third parties, "including with third-party AI", needs clear disclosure and explicit permission first — [Guideline 5.1.2(i)](https://developer.apple.com/app-store/review/guidelines/)
- A privacy policy must be linked in App Store Connect and in the app, covering collection, third parties, retention and deletion — [Guideline 5.1.1(i)](https://developer.apple.com/app-store/review/guidelines/)
- 5.1.1(viii) bars apps that compile personal information from sources other than the user without explicit consent — [Guidelines](https://developer.apple.com/app-store/review/guidelines/)

**Encryption**
- Encryption built into the operating system, such as HTTPS through Apple's APIs, is typically exempt from uploading export documents. Declare with `ITSAppUsesNonExemptEncryption`. Some exempt apps may still need a year-end US self-classification report; proprietary encryption is not exempt — [Apple export compliance](https://developer.apple.com/documentation/security/complying-with-encryption-export-regulations)

### Inferences
- **Is a read-only tracker a "regulated financial app"?** Probably not under Indian law merely for displaying the user's own data (see SEBI below). Apple's wording is broader than the law: "money management" and "sensitive user information" both plausibly cover it. The rule says "should", and approvals of individuals show discretion, but survivors do not reveal how many were rejected.
- Expected labels for this design: Financial Info (Other Financial Info; Payment Info if account numbers are kept; Credit Info if a bureau score is kept), Contact Info (name, email), User ID, Emails or Text Messages if mail content reaches the server, and diagnostics. All "linked to you"; none for tracking.
- Sign in with Apple as the only login is consistent with rule 4.8.
- For review, say plainly in the notes: read-only, no payments, no advice, no lending, no referral. Provide a seeded demo account.
- If a hosted AI model parses emails, name it in a separate consent screen before the first call.

### Gaps
- An Apple forum post asked exactly whether a manual, no-bank savings app by an individual falls under 3.2.1(viii); search showed no reply, and the thread could not be opened. No official Apple statement on trackers was found.
- The individual-to-organisation conversion steps for Indian entity types were not confirmed.

## Which Indian data-protection duties apply when financial data sits on the developer's server?

### Takeaway
While the developer stores only their own data, the DPDP Act does not apply (personal-purpose exemption). From the first outside user they are a Data Fiduciary, even as an individual. The main DPDP duties start on **13 May 2027**. Until then the 2011 SPDI Rules and CERT-In Directions are the live rules, and both can reach a sole proprietor. No general law requires this data to stay in India, but hosting in Mumbai is easy and sensible.

### Cited Findings

**Commencement**

| Date | What starts |
|---|---|
| 13 Nov 2025 | Definitions and Data Protection Board provisions; Rules 1, 2, 17-21 |
| 13 Nov 2026 | Rule 4, Consent Manager registration |
| 13 May 2027 | Rules 3, 5-16, 22, 23 and the main duties, rights and penalties in the Act |

- The Rules say Rule 4 starts one year after publication and Rules 3, 5-16, 22 and 23 eighteen months after — [DPDP Rules 2025, Rule 1](https://www.meity.gov.in/static/uploads/2025/11/53450e6e5dc0bfa85ebd78686cadad39.pdf). The day-dates are computed; the tracker flags this — [DPDPRules.org timeline, verified Nov 2026](https://dpdprules.org/timeline)
- A January 2026 proposal to shorten the window (reported as mainly for Significant Data Fiduciaries) had **not** been notified as of October 2026. The Board had no appointed members located by then. A Supreme Court challenge is pending with no stay found — [DPDPRules.org timeline](https://dpdprules.org/timeline)
- The October 2026 Removal of Difficulties Order made wording changes to sections 9 and 10 only, with no new duties — [Consently](https://www.consently.in/blog/dpdp-removal-of-difficulties-order-2026)

**Who is covered**
- The Act does not apply to "personal data processed by an individual for any personal or domestic purpose" (s.3(c)(i)). A Data Fiduciary is any "person" who decides purpose and means, and "person" includes an individual — [DPDP Act 2023](https://www.meity.gov.in/static/uploads/2024/06/2bf1f0e9f04e6fb4f8fef35e82c42aa5.pdf)
- Startup relief (s.17(3)) covers only a DPIIT-recognised private company, partnership or LLP, only if the Government notifies the class, and lifts only some sections (5, 8(3), 8(7), 10, 11) — [DPDP Act 2023](https://www.meity.gov.in/static/uploads/2024/06/2bf1f0e9f04e6fb4f8fef35e82c42aa5.pdf)

**Duties from 13 May 2027** (all from the [DPDP Rules 2025](https://www.meity.gov.in/static/uploads/2025/11/53450e6e5dc0bfa85ebd78686cadad39.pdf) unless noted)

| Duty | Requirement |
|---|---|
| Notice (Rule 3) | Standalone, plain language, itemised data and purposes, links to withdraw consent, exercise rights and complain to the Board. Option of English or an Eighth Schedule language ([Act s.5(3)](https://www.meity.gov.in/static/uploads/2024/06/2bf1f0e9f04e6fb4f8fef35e82c42aa5.pdf)) |
| Consent ([Act s.6](https://www.meity.gov.in/static/uploads/2024/06/2bf1f0e9f04e6fb4f8fef35e82c42aa5.pdf)) | Free, specific, informed, clear action, limited to necessary data; withdrawing as easy as giving; the fiduciary must be able to prove notice and consent |
| Security (Rule 6) | Encryption or masking, access control, access logs with monitoring, backups, processor contract terms, and logs kept one year |
| Breach (Rule 7) | Tell each affected user and the Board without delay; detailed Board report within 72 hours. No size threshold appears in the rule |
| Retention (Rule 8(3)) | Keep personal data, traffic data and processing logs **at least one year** from processing, for Seventh Schedule (State access) purposes, then erase. The rule's illustration applies this even if the user deletes the account |
| Contact and rights (Rules 9, 14) | Publish a contact; answer grievances within 90 days |
| Cross-border (Rule 15; Act s.16) | Allowed, subject to Government orders and any restricted-country list |
| Penalties ([Act Schedule](https://www.meity.gov.in/static/uploads/2024/06/2bf1f0e9f04e6fb4f8fef35e82c42aa5.pdf)) | Up to ₹250 crore for security failures; up to ₹200 crore for failing to report a breach |

**What applies before 13 May 2027**
- Section 43A of the IT Act and the SPDI Rules stay in force until then. "Body corporate" includes a **sole proprietorship** or association engaged in commercial or professional activity — [Taxmann](https://www.taxmann.com/post/blog/spdi-rules-vs-dpdp-act)
- SPDI "sensitive" data includes bank account, credit or debit card and other payment instrument details. Written consent is needed before collection. Transfer abroad is allowed if the recipient gives the same protection and it is needed for a contract or consented to — [SPDI Rules 2011](https://www.wipo.int/wipolex/en/text/494931)
- CERT-In Directions (28 Apr 2022) cover service providers, intermediaries, data centres and bodies corporate: report listed cyber incidents within **6 hours**, keep ICT logs for a rolling **180 days "within the Indian jurisdiction"**, sync clocks to NIC/NPL time sources, name a point of contact — [CERT-In Directions](https://www.cert-in.org.in/PDF/CERT-In_Directions_70B_28.04.2022.pdf). One reading of CERT-In's FAQs allows logs abroad if they can be produced in reasonable time; sources differ — [AZB](https://www.azbpartners.com/bank/cert-in-directions/)

**Localisation**
- RBI's 2018 rule that payment data be stored only in India binds RBI-authorised payment system providers and reaches vendors they engage; responsibility sits with the authorised operators — [RBI FAQ](https://rbi.org.in/scripts/FAQView.aspx?Id=130)
- DPDP Rule 13(4) can restrict transfers of specified data, but only for Significant Data Fiduciaries — [DPDP Rules](https://www.meity.gov.in/static/uploads/2025/11/53450e6e5dc0bfa85ebd78686cadad39.pdf)
- PlanetScale offers AWS Mumbai (`ap-south`); the **default is US East (Ohio)**, and a database's default-branch region cannot be changed later — [PlanetScale regions](https://planetscale.com/docs/plans/regions)
- Cloudflare lists India as a supported Regional Services region; some regions need specific entitlements — [Cloudflare](https://developers.cloudflare.com/data-localization/region-support/)

### Inferences

**Developer as only user versus public launch**

| | Only user (now) | After public launch |
|---|---|---|
| DPDP | Exempt (s.3(c)(i)) | Full Data Fiduciary duties from 13 May 2027 |
| SPDI Rules | Not engaged: own data, no commercial activity | Likely apply until 13 May 2027 if run commercially **[LAWYER]** |
| CERT-In | Very unlikely | Plan to comply **[LAWYER for scope]** |
| Apple deletion, labels, policy | Not needed without App Store release | Required |
| Good practice now | Mumbai region, encryption, minimal data, access logs | Add consent records, deletion, breach plan |

- **Conflict to design for: Rule 8(3) versus Apple deletion.** From May 2027 the Rules appear to require one year's retention even after account deletion, while Apple wants the data deleted unless law requires retention. Workable design: delete from the live product at once, move the minimum legally required records to an encrypted, access-blocked archive that self-erases after a year, and tell the user on the deletion screen. What must be kept is contested enough to need advice. **[LAWYER]**
- Create the PlanetScale database in `ap-south` from day one, since the region is hard to change. Workers run on Cloudflare's global network, so requests may be processed outside India; that is permitted under current general rules but should be disclosed.
- Not a payment system operator and not storing for one, so RBI payment-data localisation should not apply directly. AA partner contracts may impose India-only storage. **[LAWYER / AA contract]**
- Store derived transactions rather than raw emails; encrypt account identifiers at field level; hold Gmail refresh tokens in a separate encrypted store; never log message bodies.
- **Local-only comparison:** on-device storage or the user's private iCloud database would remove most of this. Apple would not treat on-device data as "collected", and the developer would arguably not control the data at all. The trade-off is no server-side email or AA sync. This is an inference; the Act has no explicit local-only exemption.

### Gaps
- Whether CERT-In's Directions bind an unincorporated individual with a free app is not settled by the sources.
- Whether the Data Protection Board was functioning by late December 2026 is unknown.

## Does SEBI or RBI regulate a plain tracker, and what card details are safe to store?

### Takeaway
Showing a user their own holdings, with no recommendation and no fee for advice, falls outside the SEBI adviser definition as written. "What should I buy" features would cross it. Store only issuer, network, last four digits and a nickname; never full number, expiry or CVV.

### Cited Findings
- "Investment advice" means advice on investing in, buying, selling or dealing in securities, or on a portfolio containing securities, for the client's benefit, and it **includes financial planning**. An "investment adviser" is someone in the business of giving it to clients **for consideration**, or who holds themselves out as one. "Consideration" includes non-cash benefits — [SEBI IA Regulations, amended to 25 Nov 2025](https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1785912187595.pdf)
- "Financial planning" includes analysing a client's finances, identifying goals and recommending strategies. Advice given through widely available public media is excluded — [SEBI IA Regulations](https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1785912187595.pdf)
- RBI: from 1 January 2022 no entity in the card transaction or payment chain other than issuers and networks may store actual card data. For tracking or reconciliation, entities may store the **last four digits and the issuer's name** — [RBI circular, 7 Sept 2021](https://rbi.org.in/Scripts/NotificationUser.aspx?Id=12159)

### Inferences
- The circular is addressed to payment system providers and participants, so it does not directly bind a read-only tracker. Following it is still the right limit.
- PCI DSS is a card-industry standard triggered by storing, processing or transmitting full card numbers. Avoid it by **discarding full numbers at parse time**; statement PDFs normally show masked numbers but the parser should still redact. (Background knowledge, not sourced here.)
- Keep wording descriptive: "72% of your assets are in equity" is fine; "you should reduce equity" is not. Referral fees for investment products would weaken the "no consideration" position. **[LAWYER if any insight feature is added]**
- Registering as a SEBI adviser is a route to FIU status (Fold has done it), but brings qualification, compliance and advice duties. The access route is covered by the other notes.

### Gaps
- No SEBI statement specifically on portfolio-tracking apps was found.

## What changes when family members join?

### Takeaway
Build households as separate consenting accounts that share, not one person importing another's data. Exclude under-18 logins at first; let a parent hold a child's asset as their own entry.

### Cited Findings
- A "child" is anyone under 18. Verifiable parental consent is required before processing a child's data. Processing likely to harm a child's well-being, tracking or behavioural monitoring of children, and advertising targeted at them are barred — [DPDP Act s.2(f), s.9](https://www.meity.gov.in/static/uploads/2024/06/2bf1f0e9f04e6fb4f8fef35e82c42aa5.pdf)
- The parent must be checked as an identifiable adult, using identity and age details already held, details given voluntarily, or a token such as one from DigiLocker — [DPDP Rules, Rule 10](https://www.meity.gov.in/static/uploads/2025/11/53450e6e5dc0bfa85ebd78686cadad39.pdf)
- Breaching the children's-data duties can cost up to ₹200 crore — [PIB](https://static.pib.gov.in/WriteReadData/specificdocs/documents/2025/nov/doc20251117695301.pdf)
- Joint bank accounts are not yet shareable through AA; RBI announced the change on 4 Dec 2026 with no date — [Inc42](https://inc42.com/buzz/rbi-to-expand-account-aggregator-framework-to-joint-legal-entity-accounts/)
- Fold supports shared "Spaces": 3 people on Lite, 8 on Plus — [Fold FAQ](https://fold.money/faq)

### Inferences
- **Data model now:** `user`, `household`, `membership(role)`, and on every account or asset an `owner_user_id`, an `ownership_share` and a `visibility` (private, household total only, full). This avoids a later migration.
- Each adult signs in with their own Apple account and connects their own bank or mail. A spouse's credentials or OTP must not be used as consent.
- Leaving a household must end sharing at once and allow the person to delete their data.
- Two members reporting the same joint account must be merged or household net worth double counts.
- A few family members used privately may still be "personal or domestic", but hosting other adults' financial data is a grey area; it ends once strangers can join. **[LAWYER]**
- Kids' spending views could amount to "tracking or behavioural monitoring". Leave them out. **[LAWYER]**

### Gaps
- No source addressed family finance apps under the DPDP Act.

## Car: is the insurance IDV a fair value, and can it be fetched automatically?

### Takeaway
Yes, as a labelled estimate. IDV (Insured Declared Value) resets at each own-damage renewal from the current list price less a fixed age-based cut, so it falls in steps and is negotiable; it is not a resale quote. The best automatic source is the **policy PDF in email**. Between renewals, glide the value down using the same schedule. A third-party-only policy has no IDV.

### Cited Findings

**How IDV is set**
- IDV is "deemed to be the sum insured", fixed at the start of each policy period, based on the **manufacturer's listed selling price of the brand and model at insurance or renewal**, adjusted for depreciation. The schedule applies to total loss claims only — [private-car policy wording on IRDAI's site](https://irdai.gov.in/documents/37343/993134/60_GEN893.pdf/9513384e-0178-d466-f84f-7ffea9cf085b?version=1.1&t=1668236846220&download=true)

| Vehicle age | Depreciation for IDV |
|---|---|
| Up to 6 months | 5% |
| 6 months to 1 year | 15% |
| 1 to 2 years | 20% |
| 2 to 3 years | 30% |
| 3 to 4 years | 40% |
| 4 to 5 years | 50% |
| Over 5 years, or obsolete model | No fixed rate: agreed between insurer and insured |

- Table and the over-5-years rule — [IFFCO Tokio IDV table](https://www.iffcotokio.co.in/content/dam/iffcotokio/iffco-pdf/sites/default/files/IDV-Depreciation-Table.pdf). The same document says IDV may be raised or lowered for usage, location and road conditions with the insured's agreement.
- IRDAI's four-layer motor framework took effect 15 Dec 2026 (circular IRDAI/CIR/MOT/10/2026, 2 Nov 2026). Third-party cover is mandatory and **own-damage cover is optional**; insurers can price own damage freely; policy schedules must show each section separately — [TaxGuru](https://taxguru.in/corporate-law/irdai-mandates-layer-motor-insurance-cover-15-december-2026.html). No source found says the IDV schedule changed.

**Is it market value?**
- Spinny says resale may be higher or lower than IDV — [Spinny](https://www.spinny.com/blog/what-is-idv-in-car-insurance/). Acko says IDV does not directly set resale price, which depends on model, mileage, condition, service history and demand — [Acko](https://www.acko.com/car-insurance/idv-when-selling-car)
- Buyers can choose a higher or lower IDV within the insurer's range, which changes the premium — [Policybazaar](https://www.policybazaar.com/motor-insurance/car-insurance/articles/is-higher-idv-considered-better-in-car-insurance)

**Ways to get it automatically**

| Route | Status, December 2026 | Fit for this app |
|---|---|---|
| Policy PDF by email | Insurers issue policies digitally; Fold already imports insurance by forwarded email or PDF — [Fold FAQ](https://fold.money/faq) | **Best.** Same mail route as cards |
| Account Aggregator | "General Insurance" listed active and live — [Sahamati, table dated Dec 2024](https://sahamati.org.in/data-fi-types-available-on-aa/). Schema covers motor and health, with sum assured and vehicle details; IDV not named — [Sahamati schema note](https://sahamati.org.in/insurance-schema-changes-account-aggregator-ecosystem/) | Good later, if an FIU route exists. Test per insurer |
| DigiLocker | Motor policies appear once the insurer reports them to the Insurance Information Bureau; new ones can take days — [MyMotor](https://www.mymotor.in/blog/digilocker-verified-vehicle-documents-digitally). Requester terms are written for an organisation, with registration from its official domain email — [DigiLocker requester terms, June 2025](https://cf-media.api-setu.in/resources/DigiLocker-Terms-of-User-Requester-june-2025.pdf) | Possible after forming a company |
| e-Insurance Account | From 1 Apr 2024 new policies are issued electronically; repositories include CAMS, whose app is Bima Central — [Ditto](https://joinditto.in/articles/general/bima-central/), [Policybazaar](https://www.policybazaar.com/health-insurance/general-info/articles/5-points-to-know-e-insurance-accounts/) | No third-party API found |
| Bima Sugam | Motor beta live from 15 Dec 2026, new private cars and two-wheelers, 12 insurers — [Inc42](https://inc42.com/buzz/bima-sugam-goes-live-commences-motor-insurance-transactions-in-beta/) | Too new; no third-party read API found |
| Insurance Information Bureau | Acts as the back-end database for DigiLocker and mParivahan — [MyMotor](https://www.mymotor.in/blog/digilocker-verified-vehicle-documents-digitally) | No public developer access found |

**Other car data**
- VAHAN: NIC says private-entity data sharing "was discontinued with effect from 01.10.2026" on ministry directions — [Internet Freedom Foundation](https://internetfreedom.in/who-reads-your-vehicle-record-nic-gave-us-numbers-morth-gave-us-a-generic-webpage/). The August 2025 policy had allowed private authentication services limited access with masking, audits and India-only storage; citizens get limited lookups capped at three a day — [Khaitan & Co](https://www.khaitanco.com/sites/default/files/2025-09/Ergo%20-%20Data%20Sharing%20policy%20-%20MoRTH%20-%2016%20Septemeber%202025.pdf)
- Orange Book Value (Droom) offers an enterprise API and widget; inputs are make, model, trim, year and kilometres — [OBV enterprise](https://orangebookvalue.com/enterprise). Price not published in what was found. CarDekho has a free web valuation tool — [CarDekho](https://www.cardekho.com/used-car-valuation)

### Inferences
- **Recommended car value logic**
  1. Start: on-road price paid is the cash outflow. Asset value on day one is the ex-showroom price or the first IDV; road tax, registration and insurance are expenses because they cannot be resold.
  2. On each policy email: read insurer, policy number, registration number, period, own-damage flag and IDV. Set value = IDV, source = "Insurance IDV", date = policy start.
  3. Between renewals: move smoothly toward the next expected IDV. Ratio for the year = (1 − next slab) ÷ (1 − current slab): **0.875** (20%→30%), **0.857** (30%→40%), **0.833** (40%→50%). Value at month m = IDV × ratio^(m/12). Example: ₹7.00 lakh IDV at the 30% slab is about ₹6.48 lakh after six months.
  4. After 5 years: use each renewal's agreed IDV; between renewals assume about 12-15% a year. That rate is an assumption, not a regulatory figure.
  5. No own-damage cover or no policy found for 13+ months: keep gliding and mark "estimate, last confirmed [date]".
- Display "≈ ₹6.5 L, est. from insurance IDV, Mar 2026". Allow an optional sale-quote override.
- IDV bias: because it uses today's list price and a fixed schedule, it can understate models that hold value and overstate weak or high-mileage ones. Buyers who choose a low IDV to cut the premium make it worse.
- Do not rely on "RC lookup" resellers: official private access was cut in October 2026, and using a grey-market feed carries legal risk.

### Gaps
- No study quantifying the IDV-to-resale gap in India was found.
- The full text of the November 2026 IRDAI circular was not read; confirm it leaves the schedule unchanged.
- Whether AA general-insurance responses actually populate IDV needs a live test.

## Land: should the app show a current value, and which one?

### Takeaway
Default to **purchase price (all-in cost), labelled "at cost"**, and count that in net worth. Offer government guideline value and a manual estimate as optional extras, never as the headline. House price indices are not suitable for land.

### Cited Findings
- **Guideline value** has different names: ready reckoner/ASR in Maharashtra (IGR e-ASR portal), guidance value in Karnataka, market value in Telangana and Andhra Pradesh — [IndiaPost.org explainer](https://indiapost.org/circle-rate-guideline-value-ready-reckoner) (not a government site)
- **Revisions are political and irregular.** Maharashtra froze rates for 2026-27 after considering a 12-14% rise — [Lokmat Times](https://www.lokmattimes.com/national/maha-govt-rejected-12-to-14-pc-rise-in-circle-rates-amid-west-asia-conflict-minister-bawankule/amp). Telangana raised values from 5 June 2026, by 50-100% for farmland and open plots in some areas — [GKToday](https://www.gktoday.in/telangana-revises-land-market-values-from-5-june-2026/). Karnataka last revised on 1 Oct 2023 — [Star of Mysore](https://starofmysore.com/?p=489663) — and in November 2026 was still deciding on an increase — [New Kerala](https://www.newkerala.com/news/a/amid-backlash-over-price-hike-ktaka-govt-likely-639.htm)
- **No usable API found.** The one data.gov.in dataset found (Solapur circle rates) says its API does not exist — [data.gov.in](https://ap.data.gov.in/resource/circle-rate-details-solapur-city)
- Stamp-duty value is a statutory yardstick, not conclusive proof of market value, according to an ITAT Ahmedabad order — [TaxGuru](https://taxguru.in/income-tax/agricultural-lands-higher-stamp-na-conversion-cannot-trigger-section-56-2-itat-ahmedabad.html) (secondary summary)
- **RBI House Price Index**: quarterly, 18 cities, base 2022-23, from registration data; +5.5% year on year in Q2 2026-27 — [RBI, 30 Nov 2026](https://www.rbi.org.in/Scripts/BS_PressReleaseDisplay.aspx?prid=64079)
- **NHB RESIDEX**: 50-city composite; March 2026 quarter +4.5% year on year — [NHB release](https://www.nhb.org.in/wp-content/uploads/2026/06/National-Press-Release-RESIDEX-Mar26-Hindi.pdf). A copy of NHB's booklet describes Land Price Indices as something it "will" offer, suggesting land is not in the housing index — [Scribd copy](https://www.scribd.com/document/433133020/NHB-RESIDEX-Booklet-pdf) (weak source)

### Inferences

| Option | Automatic? | Honest? | Verdict |
|---|---|---|---|
| Purchase price | Yes, once entered | Yes: a known fact, usually out of date | **Default** |
| Guideline value | No API; look-up by survey number or locality | Official but steps suddenly and is not a market price | Optional second line, dated |
| RBI HPI / RESIDEX | Data available | No: city housing, not a specific plot | Do not use |
| Manual estimate | No | Only if dated and labelled as the user's own | Optional; prompt at most yearly |

- **All-in cost** = price + stamp duty + registration + brokerage + legal fees + later improvements. Keep the parts separate. Unlike a car's road tax, these are capitalised here because "at cost" is meant to answer "what did I put in". A stricter view expenses them; pick one and state it.
- **Net worth display:** headline includes land at cost. Below it: "Includes land at cost ₹X (bought Mar 2021). Market value may differ." Also show **liquid net worth** (bank + investments − card dues − short-term loans), which avoids the land question altogether.
- If the user enters an estimate, let them choose whether it feeds the headline, and show the unrealised gain separately, never as income.
- A 50-100% overnight guideline revision, as in Telangana, would make net worth jump with no real change. That alone rules it out as the default.

### Gaps
- No reliable study of the guideline-to-market gap was found. RBI's treatment of plots within its index was not confirmed.

## Gold: price feeds and Sovereign Gold Bonds

### Takeaway
Gold is easy to value daily from weight × purity × an INR price feed. Sovereign Gold Bonds (SGBs) are no longer issued but still need support, and their tax treatment changed in April 2026.

### Cited Findings
- Metals.dev has an endpoint for LBMA, LME, MCX and **IBJA** prices — [API listing](https://apis.io/apis/metals-dev/metals-dev-authority-api/). Free plan 100 requests a month; $1.79/month for 2,000 — [Metals.dev pricing](https://metals.dev/pricing)
- RBI prices SGB redemption at the simple average of IBJA 999-purity closing prices over the previous three business days; early redemption opens after year five on interest dates. The 19 Oct 2026 redemption was ₹14,614 per unit (SGB 2020-21 Series VII) — [RBI, 16 Oct 2026](https://rbi.org.in/Scripts/BS_PressReleaseDisplay.aspx?prid=63822)
- The last SGB tranche was February 2024 and issuance remains stopped — [Jiraaf](https://www.jiraaf.com/blogs/sovereign-gold-bonds)
- From 1 April 2026 the capital-gains exemption applies only to bonds bought at primary issue **and** held to maturity — [NISM blog](https://www.nism.ac.in/blog/how-budget-2026-changes-sovereign-gold-bond-sgb-taxation)

### Inferences
- One server-side fetch a day (about 30 calls a month) fits the free plan and can serve all users, subject to licence terms.
- Value jewellery at metal value only; making charges and GST are sunk costs.
- For SGBs, prefer the exchange price from the demat or CAS feed, and show units × IBJA price as a cross-check.

### Gaps
- Metals.dev's redistribution and commercial terms were not confirmed. No official IBJA API was found.

## Loans, EMIs and card dues: where do balances come from?

### Takeaway
No single feed gives all loan balances. Use the lender's statement email as the anchor, calculate the balance between statements from the amortisation schedule, and match EMIs in the bank feed. Treat a credit report as a periodic check that nothing is missing.

### Cited Findings
- **Account Aggregator:** Sahamati's list of data types does not include loans or credit cards — [Sahamati, table dated Dec 2024](https://sahamati.org.in/data-fi-types-available-on-aa/). Fold confirms cards are not on AA as of December 2026 — [Fold FAQ](https://fold.money/faq). One 2026 article quotes the Finance Ministry describing AA data as including "loans", which appears to be general wording — [Business Standard](https://www.business-standard.com/finance/news/account-aggregator-ecosystem-driving-credit-access-says-finance-ministry-125090200268_1.html)
- **Credit bureau (individual):** each of the four bureaus must give one free full report per calendar year on request — [RBI, 1 Sept 2016](https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=10590)
- **Bureau freshness:** lenders now report on the 9th, 16th, 23rd and last day of each month — [RBI Credit Information Companies Directions 2025](https://www.rbi.org.in/Scripts/BS_ViewMasterDirections.aspx?id=12926)
- **Bureau API access:** non-bank companies can qualify as a "specified user" only on conditions including about ₹2 crore net worth, Indian ownership and control, and CISA-audited systems — [Law.asia](https://law.asia/specified-users-cicra/); criteria summarised from RBI's January 2022 release — [Cyril Amarchand](https://corporate.cyrilamarchandblogs.com/2022/01/fig-paper-no-9-rbi-press-release-on-specified-users-new-year-relief-for-fintech-companies/)

### Inferences

| Source | Gives | Weakness | Use |
|---|---|---|---|
| Lender statement or interest certificate (email PDF) | Exact outstanding | Often yearly; passwords; formats vary | **Anchor** |
| Amortisation calculation | Balance any day | Drifts after rate resets, prepayments, moratoria | **Between anchors** |
| EMI in bank feed (NACH/ECS debit) | Proof of payment and date | No principal/interest split | Trigger |
| Bureau report | Finds every loan and card, with balances | Direct API out of reach for a solo developer; lagged | Quarterly user-imported check |
| Card statement and alert emails | Total due, due date, spends | EMI conversions, refunds | **Main card source** |

- Formula: EMI = P·r·(1+r)^n ÷ ((1+r)^n − 1), interest = opening balance × r, principal = EMI − interest. Example: ₹5,00,000 at 9% for 60 months gives EMI ₹10,379.18; the first month is ₹3,750.00 interest and ₹6,629.18 principal.
- Floating-rate home loans reset, so re-anchor at each statement and show "calculated" until then.
- **Card due** has two figures: last statement due (what is payable) and current outstanding (statement plus later spends minus payments). Net worth should use current outstanding.
- As the app is read-only, show due dates but no pay button or payment deep link.

### Gaps
- Whether any AA carries loan accounts in late 2026 could not be settled; ask an AA or technology provider directly.

## How should large purchases, loans and card payments be recorded without double counting?

### Takeaway
Use double-entry underneath a simple interface. Every event moves value between accounts, and only true consumption is an expense. A car is an asset on purchase and its falling value is the cost over time. Loan principal and card bill payments are never expenses.

### Cited Findings
- GnuCash's guide: a credit card bill payment "really is not an expense"; it is a transfer from bank (asset) to card (liability). Each purchase is recorded as an expense when charged — [GnuCash guide, card payments](https://code.gnucash.org/docs/C/gnucash-guide/cc-enterpay1.html)
- GnuCash models a car with the car under fixed assets, the loan under liabilities, and loan interest and fees under expenses — [GnuCash car loan](https://code.gnucash.org/docs/C/gnucash-guide/loans_CarLoan.html)
- A refund reduces the expense; it is not income — [GnuCash guide, card charges](https://code.gnucash.org/docs/C/gnucash-guide/cc-entercharge1.html)
- Comparable apps behave this way: ZeroTap does not count card bill payments as spending and nets off refunds — [App Store data](https://itunes.apple.com/lookup?id=6826873548&country=in); Jupiter excludes self-transfers — [Jupiter community](https://community.jupiter.money/t/revamped-spends-tracking-on-jupiter/43196/46)

### Inferences

**Rule:** net worth = assets − liabilities. Spending = expense entries only. "Cash out" is a separate view.

| Event | Entry | Counts as spending? | Net worth effect |
|---|---|---|---|
| UPI or debit spend ₹500 | Bank −500; Expense +500 | Yes | −500 |
| Card spend ₹2,000 | Card due +2,000; Expense +2,000 | Yes, on purchase date | −2,000 |
| Card bill paid ₹2,000 | Bank −2,000; Card due −2,000 | **No** | 0 |
| Card interest or late fee | Card due +; Expense + | Yes | − |
| Transfer between own accounts, SIP, FD | Asset − ; Asset + | No | 0 |
| Buy land ₹40 L + ₹3 L duty and fees, cash | Bank −43 L; Land +43 L (at cost) | No | 0 |
| Buy car: on-road ₹12 L, ex-showroom ₹10 L, loan ₹8 L | Bank −4 L; Loan +8 L; Car +10 L; Expense (tax, registration, insurance) 2 L | Only ₹2 L | −2 L |
| Car EMI ₹10,379 (₹3,750 interest) | Bank −10,379; Loan −6,629; Expense +3,750 | Only interest | −3,750 |
| Car value falls ₹1.2 L in a year | Car −1.2 L; "Value change" 1.2 L | No: shown separately | −1.2 L |
| Sell car for ₹5 L, book ₹4.8 L | Bank +5 L; Car −4.8 L; Gain 0.2 L | No | +0.2 L |
| Phone, furniture, holiday | Expense (default) | Yes | − |

- **Interface wording:** when a debit over a threshold arrives, ask once: "Spending, or something you own?" If owned: car, land, gold or other. If a new loan was disbursed around the same date, offer to link it.
- **Both views, no double count:** the expense page can list the car as a "Big purchase" tile (₹12 L, of which ₹10 L became an asset) and leave it out of the monthly spending total.
- **Duplicate evidence:** the same payment can arrive from a bank feed, a card email and a merchant receipt. Match on amount, date within about 3 days, last four digits and UPI reference; keep one transaction with several sources.
- **Transfer matching:** a bank debit to the card issuer and a card credit for the same amount become one transfer. If only the bank side is seen, still classify it as a card payment, not spending.
- **UPI on RuPay credit cards** posts to the card, not the bank. Treat it as card spending. (Background knowledge, not sourced here.)
- **Foreign currency:** store original amount, currency and rate used. Fix the rate at transaction time for expenses; revalue US holdings daily and show the currency effect as value change, not income.

### Gaps
- Indian personal-tax treatment (cost basis, indexation, loan interest deductions) is outside this brief. An accountant should confirm before any tax feature.
