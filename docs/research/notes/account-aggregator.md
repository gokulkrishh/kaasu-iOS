# RBI Account Aggregator (AA) framework as a data source

State as of 29 December 2026. "Primary" = RBI, SEBI, ReBIT or Sahamati (the AA self-regulatory body). Vendor sources are flagged. Older facts carry dates. Paise-level fees are exclusive of GST.

## 1. Which financial information types are live in production?

### Takeaway
Live: savings and sole-proprietor current accounts, FD, RD, demat equities/ETFs, mutual funds, NPS (balances/holdings), life/general insurance (incl. a motor schema), GST. Not live: credit cards (absent altogether), loans (absent), PPF and EPF (listed as "Proposed", no provider), US stocks (absent).

### Cited Findings
| Type | Status | Provider / caveat |
|---|---|---|
| Savings, current | Live | Banks. Singly-held savings; some banks also sole-proprietor current accounts |
| FD, RD | Live, patchy | Banks and deposit-taking NBFCs; about 40% of banks per a vendor count (Mar 2026) |
| Equities, ETF, AIF, REIT, InvIT | Live | CDSL, NSDL |
| Mutual funds, SIP | Live | CAMS/KFin registrars and depositories |
| NPS | Live | CAMS, KFin, Protean record-keepers; "NPS (Balance)" |
| Life / general insurance | Live, patchy | Insurers, many on only 1-2 AAs |
| GST (GSTR-1, 3B) | Live | GSTN |
| Government securities | New schema 31 Aug 2026; added to consent templates Dec 2026 | CCIL is the provider; production status not confirmed |
| EPF | **Proposed only** | No provider |
| PPF | **Proposed only** | No provider |
| Credit card | **Absent** | Not in the RBI list or Sahamati table |
| Loans | **Absent** | Not in the RBI list or Sahamati table |
| US stocks | **Absent** | Not in the RBI list |

- Status table, including EPF and PPF as "Proposed / NA / NA". The page footer is dated 15 Dec 2024, so it is old, but it is still the page Sahamati publishes — [Sahamati FI types](https://sahamati.org.in/data-fi-types-available-on-aa/)
- March and October 2026 vendor reviews still report EPF and PPF as proposed with no providers — [CASParser, State of AA 2026](https://casparser.in/blog/state-of-account-aggregator-2026/); [eCorpIT 2026](https://ecorpit.com/account-aggregator-integration-fintech-builders-2026/)
- RBI's own definition of "financial information" (28 Nov 2025 Directions, para 8(9)) lists deposits, securities, MF, insurance, NPS, GST and "any other information as may be specified". It does not name credit cards, loans, EPF or PPF — [RBI Directions 2025](https://www.rbi.org.in/scripts/BS_ViewMasDirections.aspx?id=12936)
- Sahamati FAQ: "Currently only asset based data is available"; other types "likely to be added over time" — [Sahamati FAQ](https://sahamati.org.in/faq/)
- Sahamati's 4 Sep 2026 circular lists the types each provider category must enable. Banks: DEPOSIT, TERM_DEPOSIT, RECURRING_DEPOSIT only. All providers were told to enable every applicable type by 30 Nov 2026 — [Circular, Sep 2026](https://sahamati.org.in/wp-content/uploads/2026/09/Circular-to-FIPs-on-Enabling-all-FI-Types.pdf)
- A live app confirms it in practice (Dec 2026): "Credit cards are not on Account Aggregator yet"; it reads card emails for cards, a credit report for loans, a UAN link for EPF, and manual entry for PPF and FDs (automatic FD sync "in development") — [Fold FAQ](https://fold.money/faq)
- NPS providers and all insurers, list dated 29 May 2026 — [Sahamati non-bank list](https://sahamati.org.in/fi-types-activated-by-non-banking-fips-on-aa/)
- NRE/NRO accounts are not discoverable — [Sahamati bank account types](https://sahamati.org.in/account-types-activated-by-banks-on-aas/)
- FD/RD at about 40% of banks; joint accounts supported by no bank; LIC on one AA only (OneMoney). Vendor count, March 2026 — [CASParser](https://casparser.in/blog/state-of-account-aggregator-2026/)

**Motor insurance**
- The ReBIT general-insurance schema has a MOTOR type and a Vehicle block: make, model, manufacturing year, registration number, RTO, no-claim-bonus %, hypothecation, financer; plus premium, expiry, sumInsured/sumAssured — [ReBIT general insurance schema](https://specifications.rebit.org.in/api_schema/account_aggregator/documentation/general_insurance.html)
- Many general insurers are listed as live — [Sahamati non-bank list](https://sahamati.org.in/fi-types-activated-by-non-banking-fips-on-aa/)

### Inferences
- The motor schema has no field named IDV (insured declared value). `sumInsured` may carry it, which would give an approximate car value once a year. Untested.
- Conflict resolved: some blogs list credit cards, loans or an "EPF pilot" as live. They cite no regulator, and RBI, Sahamati and Fold all point the other way.

### Gaps
- No confirmation of how many insurers actually populate the Vehicle block, or whether banks met the 30 Nov 2026 deadline.
- ReBIT's schema index would not render, so newly published drafts could have been missed.

## 2. Who can legally receive the data (FIU), and are the workarounds legitimate?

### Takeaway
Only an entity registered with and regulated by RBI, SEBI, IRDAI, PFRDA (or Dept of Revenue) can be a Financial Information User (FIU). Unregulated apps and TSPs cannot. But the regulated entity can be **an individual**: several individuals and proprietors are live FIUs as SEBI Registered Investment Advisers (RIA).

### Cited Findings
- FIU "means an entity registered with and regulated by any financial sector regulator" (para 8(12)) — [RBI Directions 2025](https://www.rbi.org.in/scripts/BS_ViewMasDirections.aspx?id=12936)
- FAQ, to a fintech startup not regulated by anyone: "No, you cannot be an FIU or FIP if you are not a regulated entity." Mutual fund distributors (AMFI/ARN) are also not eligible — [Sahamati FAQ](https://sahamati.org.in/faq/)
- TSPs are the "sole unregulated entity" in the flow, but "only regulated FIUs can receive consented encrypted information from the AA"; decryption happens at the FIU's end — [Sahamati FAQ](https://sahamati.org.in/faq/)
- Data may not be used or disclosed by the FIU "except as may be specified in the consent artefact" (para 28) — [RBI Directions 2025](https://www.rbi.org.in/scripts/BS_ViewMasDirections.aspx?id=12936)
- Sahamati's Code of Conduct used to have sections on "Unregulated entities and their Roles" and "LSP Implementation"; both were deprecated in Feb 2024 (v1.2) — [Code of Conduct v2.2.0, 14 Oct 2026](https://sahamati.org.in/wp-content/uploads/2026/10/Code-of-Conduct-For-Sahamati-Members-v2.2.0-Oct-14-2026.pdf)
- Purpose code 102 (spending, budgets) must be "clearly within the scope of their regulatory charter(s)" (CC027, mandatory) — [Code of Conduct v2.2.0](https://sahamati.org.in/wp-content/uploads/2026/10/Code-of-Conduct-For-Sahamati-Members-v2.2.0-Oct-14-2026.pdf)
- Individuals/proprietors listed as RIA FIUs "Live" include Vivek Gupta (Asset Nivesh), Krishna Rath, Rahul Agarwal (Advent Financial), Abhishek Kumar RIA (Sahaj Money), Finwiser (proprietor). By my count of the undated page: 142 RIA rows and 22 Research Analyst rows, incl. an individual, Mangu Venkata Narasinga Rao (Sampadha) — [Sahamati timeline list](https://sahamati.org.in/account-aggregator-timeline/)

**2025-2026 rule changes**
- 28 Nov 2025: RBI reissued the rules as the NBFC-AA Directions 2025, with the FIU definition above — [RBI](https://www.rbi.org.in/scripts/BS_ViewMasDirections.aspx?id=12936)
- 1 Jun 2025: AAs began checking every consent and fetch against fair-use templates in real time; limits are mandatory — [Sahamati FAQ](https://sahamati.org.in/faq/)
- 5 Jun 2026: RBI recognised Sahamati as the self-regulatory organisation — [eCorpIT](https://ecorpit.com/account-aggregator-integration-fintech-builders-2026/)
- 7 Oct 2026: RBI announced AA interoperability (any bank through any AA), expected by 31 Dec 2026 — [MediaNama](https://www.medianama.com/2026/10/223-rbi-account-aggregators-interoperable/). Sahamati's circular says 1 Dec 2026 — [Sahamati circular](https://sahamati.org.in/wp-content/uploads/2026/11/Adoption-of-Interoperability-among-NBFC-Account-Aggregators-–-RBI-announcement-and-publication-of-ReBIT-API-Specifications.pdf)
- 1 Dec 2026: standard fees began (section 5). 1 Feb 2027: stricter fair-use v2.0 checks go live — [Fair-use extension circular](https://sahamati.org.in/wp-content/uploads/2026/11/Circular-on-Extension-of-Fair-Use-Rules-v2.0-adoption-dated-30th-November-2026.pdf)

### Inferences
- "Work under a partner FIU" is legitimate only if the partner is the real FIU: named in the consent, receiving and decrypting the data, and running a use case inside its own licence. A partner that simply forwards raw data to an unregulated developer's server would conflict with para 28 unless the consent artefact covers it. I found no rule that expressly blesses pass-through.
- Being a TSP is legitimate but does not give a developer their own data feed.

### Gaps
- No public Sahamati or RBI ruling on an unregulated app acting as front end for a partner FIU. Needs a written answer from Sahamati or counsel.

## 3. How do we get access? (practical route)

### Takeaway
There is no shortcut for an unregulated app: every route starts with a regulated entity. The cheapest I found is SEBI RIA as an individual (about ₹5,000 in SEBI fees, ₹1 lakh lien-marked deposit, a degree and NISM certification), followed by a TSP contract and Sahamati certification.

### Cited Findings
**Steps** (primary: [Sahamati FIU page](https://sahamati.org.in/financial-information-user-fiu/))
1. Get registered with RBI, SEBI, IRDAI or PFRDA.
2. Build the FIU module, or take one from a TSP.
3. Test on an AA sandbox.
4. Enrol in the UAT Central Registry (services@sahamati.org.in — [Sahamati join page](https://sahamati.org.in/how-to-join-the-account-aggregator-network-to-share-and-access-financial-data/)).
5. Get certified by an empanelled certifier.
6. Be added to the production Central Registry, sign with one or more AAs, launch.

**Who to contact** (sandbox list with support addresses, all on the [Sahamati join page](https://sahamati.org.in/how-to-join-the-account-aggregator-network-to-share-and-access-financial-data/))
- Setu aa@setu.co; Finvu support@cookiejar.co.in; OneMoney support@onemoney.in; Anumati support@perfios-aa.com; INK connect@ink-aa.com; Saafe techsupport@saafe.in; NADL helpdesk@nadl.co.in.

**What a TSP does and asks for**
- Setu: you supply the FIU licence; Setu handles checklists, certification (with Aujas), registry onboarding and the journey demo — [Setu AA docs](https://docs.setu-aa.com/fiu-onboarding)
- Unaport (INK's TSP): AA agreements (two or more AAs recommended), TSP agreement, Sahamati terms, all on ₹500 stamp paper; certificate of incorporation, GST certificate, PAN, cancelled cheque, board resolution, purpose-code confirmation — [Unaport onboarding](https://unacores.github.io/unaport-docs/fiu_onboarding.html)
- Any change to production code technically counts as a new version for re-certification — [Sahamati certification](https://sahamati.org.in/certification/)

**Entity type**
| Entity | Can it be an FIU? |
|---|---|
| Unregistered individual, proprietor, LLP or Pvt Ltd | No |
| Individual or proprietor with SEBI RIA | Yes, live examples exist |
| LLP / Pvt Ltd with SEBI, RBI, IRDAI or PFRDA registration | Yes, the common form |

**Cheapest qualifying registrations** (individual)
| | SEBI RIA | SEBI Research Analyst |
|---|---|---|
| Application + registration fee | ₹2,000 + ₹3,000; then ₹1,000 per 5 years | Same |
| Company/LLP fee | ₹10,000 + ₹15,000 | ₹20,000 + ₹30,000 |
| Qualification | Any graduate degree (or CFA) **plus NISM certification**, or a NISM PG programme | Graduate degree plus NISM, or NISM PG programme |
| Deposit | ₹1 lakh up to 150 clients; ₹2 lakh to 300; ₹5 lakh to 1,000; ₹10 lakh above | Same scale per a secondary source |
| Part-time allowed | Yes, max 75 clients | Yes, max 75 clients |
| Fit for a money dashboard | Better: advisory charter | Weaker: charter is securities research |
- Sources: [SEBI IA Regulations, amended to 25 Nov 2025](https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1785912187595.pdf); [SEBI IA FAQ, Aug 2025](https://www.sebi.gov.in/sebi_data/faqfiles/aug-2025/1755174193178.pdf); [SEBI RA Regulations](https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1785912002778.pdf); RA deposit from a [secondary guide](https://buildwright.co.in/advisers/insights/filing-sebi-ra-or-ia-registration-yourself)
- An individual RIA must convert to a non-individual one above 300 clients or ₹3 crore fees a year — [SEBI IA FAQ](https://www.sebi.gov.in/sebi_data/faqfiles/aug-2025/1755174193178.pdf)
- RIAs/RAs with no other SEBI registration are exempt from SEBI's cyber framework (CSCRF) — [SEBI circular, Apr 2025](https://ncdex.com/public/uploads/circulars/Clarifications%20to%20Cybersecurity%20and%20Cyber%20Resilience%20Framework%20(CSCRF)%20for%20SEBI%20Regulated%20Entities%20REs_1746617418.pdf)

**Sahamati membership (per year):** Category A ₹5 lakh, B ₹1.25 lakh, C ₹25,000. Research Analysts are always C; RIA bands are set by revenue (A above ₹50 crore, B ₹25-50 crore) — [Sahamati fees](https://sahamati.org.in/benefits-fees-of-re-members/)

**Timeline and total cost:** 5-10 months and ₹5-25 lakh+ in year one. Vendor estimate from a company selling an alternative; treat as an upper-side view — [CASParser](https://casparser.in/blog/state-of-account-aggregator-2026/)

**Named apps and how they did it**
- Fold: Lunchbrake Classic Pvt Ltd, itself SEBI RIA INA000018072 and a certified FIU, using Finvu and CAMS Finserv — [Fold FAQ](https://fold.money/faq)
- INDmoney: via Finzoom Investment Advisors Pvt Ltd (RIA); Jupiter: via Amica Financial Services (RIA) — [Sahamati timeline](https://sahamati.org.in/account-aggregator-timeline/)
- JioFinance: a group RIA company is the FIU that supplies the app's data — [JioFinance](https://www.jiofinance.in/finances/)

**What one developer can do now**
- Sandboxes: Finvu issues a 6-month UAT token by email — [Finvu sandbox](https://finvu.github.io/sandbox/finvu_aa_integration.html). Setu offers mock data for all FI types — [Setu AA quickstart](https://docs.setu-aa.com/quickstart). Sandboxes must use dummy data only — [Sahamati](https://sahamati.org.in/how-to-join-the-account-aggregator-network-to-share-and-access-financial-data/)
- Own data: only inside a consumer AA app (section 4).

### Inferences
- A small RIA falls in Category C (₹25,000).
- Rough minimum for an individual RIA before TSP and certifier quotes: ₹5,000 SEBI + ₹1 lakh refundable-type deposit + ₹25,000 membership + exam and supervisory-body fees.
- The examples I found are apps that own, or share a group with, the regulated entity. None is a small unregulated app riding on an unrelated FIU.
- RIA is a real commitment (suitability, records, compliance audit, client agreements), not a formality. Whether every app user counts as an advisory "client", and so whether the 75/300 caps bite, needs SEBI or legal advice.

### Gaps
- Certifier fee, BSE supervisory-body fee for RIAs, and current NISM exam fees: sources missing or conflicting. SEBI approval time: not found.
- Whether Setu, Finvu or others will accept an individual RIA without incorporation papers. Must be asked.

## 4. Can one individual pull and export their own data?

### Takeaway
Partly. A consumer AA app may show your own data and may allow a password-protected manual download, free of AA fees. It must not auto-share, so it cannot feed your own app or server automatically. No individual or developer production plan was found.

### Cited Findings
- Self-use template CT019: purpose "to view your financial position on AA"; up to 45 fetches a month; 13 months (bank) and 10 years (SEBI types); 1-year consent; 7-day data life; data kept on the customer's device — [Sahamati CT019](https://sahamati.org.in/aa-fair-use-template-library/ct019-self-use-consent-on-aa-apps/)
- Downloads, if offered, must be password-protected; "auto-fetch and/or auto-sharing features are strictly disallowed" (CC049, mandatory) — [Code of Conduct v2.2.0](https://sahamati.org.in/wp-content/uploads/2026/10/Code-of-Conduct-For-Sahamati-Members-v2.2.0-Oct-14-2026.pdf)
- No AA, FIP or Sahamati fee for self-use — [Sahamati FAQ](https://sahamati.org.in/faq/)
- "View your financial data" on iPhone: NADL and Saafe. Web/Android: CAMS; web: OMS. "Coming soon": Finvu, OneMoney, Anumati, Protean — [Sahamati app table](https://sahamati.org.in/account-aggregator-apps/). Finvu's own App Store page says it already shows aggregated data, so the table may lag — [Finvu App Store](https://apps.apple.com/in/app/finvu/id6499302887)
- Coming alternative: CDSL/NSDL may add bank data to the e-CAS statement as FIUs (template CT052, 27 Nov 2026): savings, FD, RD, with transactions, up to 5 pulls a month, 2-month range, 12-month consent; no onward sharing by the depository — [CT052](https://sahamati.org.in/consent-template-id-ct052-depositories-ecas-investor-dashboards/)

### Inferences
- If e-CAS with bank data ships, it could reach the user by email monthly and be parsed by the email fallback. RBI's target was 31 Dec 2026; I did not confirm it is live.

### Gaps
- Did not test whether NADL or Saafe offers a download, or its format.

## 5. What does it cost to run?

### Takeaway
Data fees are now public and tiny: about ₹0.20 per account for a 1-day pull and ₹9.60 for a 13-month pull. Fixed costs (registration, TSP, certification) dominate.

### Cited Findings
| Period fetched (per account, per success) | Total fee, lowest-volume tier |
|---|---|
| 1 day, or profile/summary only | ₹0.20 |
| 2-5 days | ₹0.30 |
| 1 week | ₹0.75 |
| 1 month | ₹1.01 |
| 4 months | ₹3.30 |
| 7 months | ₹6.55 |
| 13 months | ₹9.60 |
- FIU pays; failed fetches are free; no direct charge to customers. Covers deposits only (savings, FD, RD, sole-prop current) — [Sahamati schedule of fees](https://sahamati.org.in/schedule-of-fees/)
- Effective 1 Dec 2026 — [Implementation circular](https://sahamati.org.in/wp-content/uploads/2026/12/261201-Economic-Model-Implementation-Circular.pdf). From 1 Jan 2027 the ₹0.20 band becomes 1-2 days — [22 Dec 2026 circular](https://sahamati.org.in/wp-content/uploads/2026/12/261221-Economic-Model-Update-Circular.pdf)
- No standard fee yet for MF, equity, NPS or insurance — [Sahamati FAQ](https://sahamati.org.in/faq/). CASParser's "₹96 for 20 years" is its own extrapolation (10 pulls x ₹9.60) — [CASParser pricing](https://casparser.in/blog/account-aggregator-pricing-2026/)
- Finvu: ₹0.20-2.50 per fetch or ₹3-6 per active user-account (checked Nov 2026 by a third party) — [ProductGrowth](https://productgrowth.in/tools/banking-api/finvu/)
- Setu AA policy: 1 paisa to ₹25 per fetch (dated 6 Feb 2024, predates the rate card) — [Setu AA pricing](https://setu-aa.com/pricing-policy)
- TSP fees are separate and uncapped — [CASParser pricing](https://casparser.in/blog/account-aggregator-pricing-2026/)

### Inferences
- Daily refresh with 1-day pulls: about ₹6 per account per month plus GST. If each pull includes the permitted 7-day overlap, it is billed at the 1-month band (₹1.01), about ₹30 a month.

### Gaps
- No public TSP price for Setu's gateway, Perfios, Digio, Decentro, FinBox or Saafe. Quotes needed.

## 6. Consent terms, history depth and freshness

### Takeaway
For a personal-finance use, bank history is capped at **13 months**; SEBI-type data at 10 years (or 20 for an adviser template). Consent lasts at most 1 year. It is periodic pull, not real-time push. Going further back than the approved range needs a new consent.

### Cited Findings
| Limit | CT008 personal finance | CT004 advisory (RIA) |
|---|---|---|
| Fetches per month | 45 | 31 |
| Bank data range | 13 months | 13 months |
| SEBI data range | 10 years | 20 years |
| Consent validity | 1 year | 1 year |
| Data life | 1 month | 1 month |
| Meant for | Manufacturers/distributors with an advisory element, no fiduciary duty | Advisers with a fiduciary duty |
- Sources: [CT008](https://sahamati.org.in/aa-consent-template-library/consent-template-id-ct008-personal-finance-management/); [CT004](https://sahamati.org.in/aa-consent-template-library/aa-consent-template-id-ct004-wealth-management-and-or-advisory-services/)
- SEBI-type providers return two years per request, so longer history needs several pulls (CT004 above). Sahamati separately says depositories share "up to two years" of history — [Sahamati non-bank list](https://sahamati.org.in/fi-types-activated-by-non-banking-fips-on-aa/)
- Mutual funds: FAQ says data is available from inception, but a two-year cap may come (undated) — [Sahamati FAQ](https://sahamati.org.in/faq/)
- Repeat fetches must be incremental, with a 7-day overlap allowed (mandatory) — [Code of Conduct v2.2.0](https://sahamati.org.in/wp-content/uploads/2026/10/Code-of-Conduct-For-Sahamati-Members-v2.2.0-Oct-14-2026.pdf)
- Each data session's range must match or fall within the range in the consent — [Setu AA docs](https://docs.setu-aa.com/fiu-integration/data-flows/create-data-session)
- "Data life" is how long raw data may be processed; afterwards it may only be archived as law requires (CC017) — [Code of Conduct v2.2.0](https://sahamati.org.in/wp-content/uploads/2026/10/Code-of-Conduct-For-Sahamati-Members-v2.2.0-Oct-14-2026.pdf)
- In practice Fold refreshes bank data once a day, plus 5 (free) or 15 (paid) manual refreshes a month — [Fold FAQ](https://fold.money/faq)
- One lender guide says banks typically return 6-12 months (vendor claim, not bank by bank) — [Precisa 2026](https://precisa.in/blog/account-aggregator-lenders-guide-2026/)

### Inferences
- UX: offer "how far back" choices of 1, 3, 6 or 13 months for banks. Ask for 13 months in the consent at the start, then fetch only what the user picks; widening within 13 months needs no new consent.
- Anything older than 13 months must come from bank statements (PDF/CSV) or email.
- Consent must be renewed yearly; history already derived accumulates in the app. How the 1-month data life applies to a stored ledger is a compliance question to settle with the AA; live apps clearly show longer history.

### Gaps
- No reliable bank-by-bank data on months actually returned.

## 7. Transaction fields, UPI app and payee

### Takeaway
You get amount, date-time, narration, mode (including UPI), balance and usually a reference. There is no field for UPI app or payee VPA. Payee can often be parsed from narration; the paying app usually cannot be known for certain.

### Cited Findings
- Deposit schema v2.0.0. Required: amount, mode, narration, transactionTimestamp, transactionalBalance, txnId, type (credit/debit), valueDate. Optional: reference — [ReBIT deposit v2.0.0](https://specifications.rebit.org.in/api_schema/account_aggregator/documentation/deposit_v2.0.0.html)
- Mode values: CASH, ATM, CARD, UPI, FT, OTHERS (read from v1.2) — [ReBIT deposit v1.2](https://specifications.rebit.org.in/api_schema/account_aggregator/documentation/deposit_v1.2.html)
- v2.0.0 was mandatory from July 2025 — [ReBIT guidelines](https://sahamati.org.in/wp-content/uploads/2025/10/5-Guidelines_Adoption_Deposit_RD_TD_FI_Type_Schema_Version_2.0.0.pdf)
- A public sample shows narration in the form `UPI-<payee>-<VPA>-<RRN>-NA` — [Postman sample](https://documenter.getpostman.com/view/15939114/2s93Jrw4mm) (seen via search summary only)
- NPS schema returns current value, tier holdings, units and NAV, with no transaction list — [ReBIT NPS schema](https://specifications.rebit.org.in/api_schema/account_aggregator/documentation/nps.html)
- Fold shows stock holdings and quantities from AA, but not cost basis or P&L — [Fold FAQ](https://fold.money/faq)

### Inferences
- A VPA in a debit narration is the **payee's**. Its suffix (@ybl, @okaxis) hints at the payee's app, not the app the user paid with. Do not promise "which app you paid from" from AA data; use email or a manual tag.
- Narration formats differ by bank and can be truncated, so per-bank parsing rules are needed.

### Gaps
- The 2018 NPCI narration circular could not be opened (403). No measured share of narrations containing a full VPA.

## 8. Reliability and coverage (2025-2026)

### Takeaway
Broad bank coverage but uneven delivery: one large 2026 dataset shows about 76% of fetches succeed. Formal service levels started only in December 2026.

### Cited Findings
- 111.1 million consent requests, 45.4% approved; 87.1 million fetches, 75.9% success; 95 institutions, Dec 2025-Aug 2026. Finarkein's own traffic, not the whole network — [report coverage](https://www.passionateinmarketing.com/finarkein-report-at-gff-2026-indias-account-aggregator-ecosystem-moves-beyond-rapid-growth-to-focus-on-ai-and-data-reliability/) (read via search summary)
- Minimum provider success rate: 80% from 1 Dec 2026, 90% from 1 Mar 2027, 94% from 1 Jun 2027. Below the threshold, a provider loses that month's fee — [SLA circular](https://sahamati.org.in/wp-content/uploads/2026/10/Sahamati_Circular_Governance_2026-10_01-Dated_-October-14-2026-_-SLA-Roll-out.pdf); [Sahamati FAQ](https://sahamati.org.in/faq/)
- 72 banks live (vendor count, Mar 2026) — [CASParser](https://casparser.in/blog/state-of-account-aggregator-2026/)
- Fold supports 26 banks and says large public-sector banks occasionally stop responding for hours to days (Dec 2026) — [Fold FAQ](https://fold.money/faq)

### Gaps
- Sahamati's health dashboard needs a login; no per-bank success rates obtained.

## 9. Backend needs, family members and joint accounts

### Takeaway
AA needs a server: signed API calls, webhooks, key exchange and decryption. Each adult must consent personally; joint accounts are not available today. AA is read-only by rule.

### Cited Findings
- Flow: create consent, user approves with the AA, webhook, create data session, webhook, fetch, decrypt — [Sahamati join page](https://sahamati.org.in/how-to-join-the-account-aggregator-network-to-share-and-access-financial-data/); [Setu notifications](https://docs.setu-aa.com/fiu-integration/notifications)
- Setu states webhook retries are not yet available, so poll as a backup (page undated) — [Setu notifications](https://docs.setu-aa.com/fiu-integration/notifications)
- Direct Finvu integration: public root endpoint, your public key registered with them, API tokens both ways, `x-jws-signature` header — [Finvu docs](https://finvu.github.io/sandbox/finvu_aa_integration.html)
- Payload encryption: ECDH on Curve25519 with a fresh key and nonce per session — [Setu data session](https://docs.setu-aa.com/fiu-integration/data-flows/create-data-session)
- The AA cannot support transactions (para 14(3)) and cannot keep the data (para 14(7)) — [RBI Directions 2025](https://www.rbi.org.in/scripts/BS_ViewMasDirections.aspx?id=12936)
- Information goes only to "the customer to whom it relates" or an FIU that customer authorises (para 14(5)) — [RBI Directions 2025](https://www.rbi.org.in/scripts/BS_ViewMasDirections.aspx?id=12936)
- Fold links a spouse's or parent's accounts with an OTP from **their** phone; joint accounts are not available through AA — [Fold FAQ](https://fold.money/faq). The schema does have a JOINT holder type — [ReBIT deposit v2.0.0](https://specifications.rebit.org.in/api_schema/account_aggregator/documentation/deposit_v2.0.0.html)
- Fold keeps data only in AWS data centres in India — [Fold FAQ](https://fold.money/faq)

### Inferences
- Model each family member as a separate person with their own consent, expiry and revocation. Plan manual or statement import for joint accounts.
- Sample keys use an explicit-parameter EC encoding rather than the common X25519 form, so Cloudflare Workers' built-in crypto may not read them directly. A TSP that returns decrypted JSON avoids this; prototype early if going direct.
- Workers do not have a fixed outbound IP by default. If an AA or TSP asks for one, plan a small fixed-IP relay.
- Localisation: a text search of the RBI AA Directions and the Sahamati Code of Conduct found no express India-only storage rule for FIUs. Safest choice is still an India region for the database, since a live app does so and contracts may require it.

### Gaps
- No source confirms or denies static-IP allow-listing for FIUs. Ask the TSP.
- SEBI outsourcing/cloud and DPDP cross-border positions for an RIA were not verified.

## 10. Recommendation for (a) personal use and (b) a small published app

### Takeaway
(a) AA cannot feed a personal app today without a registration; use a consumer AA app for viewing, and email/statements for automation. (b) Become a SEBI RIA (individual first, company later) or have a regulated entity act as the true FIU, then contract a TSP.

### Inferences
- Do now: sign up for the Setu and Finvu sandboxes; install NADL or Saafe to see what the user's banks return; email two TSPs and Sahamati the questions below; design the data model so AA, email and manual entries share one ledger.
- Decide next: whether the developer is willing to take the NISM exams and live with RIA duties. This is the gating decision for "AA first".
- Even with AA, still build other sources for credit cards, loans, EPF, PPF, US stocks and joint accounts.
- Questions for TSPs: Do you onboard an individual RIA? Set-up and minimum monthly fees? Certification cost and weeks to go-live? Fixed IP needed? Who decrypts? Any regulated partner willing to be FIU, and on what terms?

### Gaps
- All TSP commercial answers require direct contact; nothing was sent to any provider.
