# Investments and retirement holdings: data routes for an India personal finance iOS app

Checked on 29 Dec 2026 (public pages only; no personal account or connected account tool was opened). "Verified" = read on the cited page. Items under "Inferences" are my reasoning. Rates, prices and API behaviour can change; dates are given where the source gives them.

## Overall ranking: which route for which instrument?

### Takeaway
For personal use, two official INDmoney routes cover nearly everything: the INDstocks/INDmoney API (Indian demat shares, plus US stocks since 26 Nov 2026) and the INDmoney MCP server (net worth across stocks, MFs, US stocks, EPF, NPS, PPF, FDs). For a published app, the safest base is user-supplied CAS PDFs parsed on the device, plus manual entry with calculated balances for PPF, EPF and FDs. INDmoney's general terms are personal and non-commercial, and Account Aggregator access needs a regulated entity.

### Cited Findings
Ranking (A = automation, R = reliability; the ratings are my judgement, the facts behind them are cited in the sections below).

| Instrument | Best for personal use | Best for a published app | Fallback |
|---|---|---|---|
| Indian stocks (INDmoney demat) | 1. INDstocks API `/portfolio/holdings` (A high, R high; daily token). 2. INDmoney MCP | 1. NSDL/CDSL eCAS PDF import, parsed on device (A medium, monthly). 2. Account Aggregator through a regulated partner | Manual entry by ISIN |
| US stocks (INDmoney) | 1. INDmoney Global Stocks API `/v1/portfolio` + `/v1/wallet` (A high). 2. INDmoney MCP | User types ticker and quantity, app prices it with a licensed feed. Each user using their own INDmoney API token is only possible with INDmoney's written permission | INDmoney US stock report |
| Mutual funds | 1. INDmoney MCP. 2. CAMS/KFintech CAS PDF + AMFI NAV | 1. CAMS/KFintech CAS PDF import on device. 2. MFCentral OTP import through a gateway (smallcase) or casparser.in | eCAS PDF |
| NPS | 1. INDmoney MCP if NPS is linked there. 2. Units from CRA statement x NPS Trust NAV | 1. eCAS with NPS opted in. 2. CRA statement units x NAV | Account Aggregator (via regulated partner) |
| EPF | 1. INDmoney MCP if linked. 2. Manual balance + monthly calculation | Manual passbook figures or user-imported passbook PDF + calculation | EPFO WhatsApp/SMS balance typed in |
| PPF | Deposit ledger + official interest rule | Same | INDmoney MCP lists PPF as a type |
| FDs | Principal/rate/date + accrual formula | Same; Account Aggregator through a regulated partner; possibly eCAS from Jan 2027 | INDmoney MCP lists FDs |

### Inferences
- "Holdings source" and "price source" should be separate layers. Holdings change rarely (monthly import is fine); prices change daily and can be fetched by ISIN / scheme code / ticker.
- Every balance should carry an "as of" date and a source label (synced, imported, calculated, typed).
- Credential scraping (storing a UAN/CRA/net-banking password and driving the portal) is not recommended for any instrument here: see the EPF and INDmoney sections. It is fragile and against official advice or terms.
- Broker order-capable tokens are sensitive: the INDstocks token that reads holdings can also place orders. Keep it in the iOS Keychain on the device; never put it on a shared server.

### Gaps
- None of the routes was tested with a live account.

## INDmoney / INDstocks: what official programmatic access exists?

### Takeaway
There are two official, free routes. The trading API returns Indian demat equity holdings and, since 26 Nov 2026, US stock holdings and USD wallet; it does not cover mutual funds. The MCP server covers almost every asset class, is OAuth-based and technically reachable by any MCP client, but INDmoney documents it for AI assistants and I found no permission for use inside a third-party published app.

### Cited Findings
**MCP server**
- Endpoint `https://mcp.indmoney.com/mcp`; OAuth 2.1 with PKCE; user signs in on INDmoney's page (mobile, OTP, MPIN) and approves a consent screen; tokens are short-lived and rotated; free for INDmoney customers — [INDmoney MCP](https://www.indmoney.com/mcp)
- Asset coverage named on the page: Indian stocks, mutual funds, US stocks, bonds, EPF, NPS, savings, FDs, crypto, real estate, PMS, AIF, liabilities; "Supports 16 asset types from Indian stocks to PPF to real estate" — [INDmoney MCP](https://www.indmoney.com/mcp)
- The page lists 14 tools, including `networth_snapshot`, `networth_allocation_breakdown`, `networth_holdings`, `mf_sips`, `get_us_stocks_details` — [INDmoney MCP](https://www.indmoney.com/mcp)
- The page says it cannot place trades, transfer money, redeem or change settings — [INDmoney MCP](https://www.indmoney.com/mcp)
- Rate limits are per user but no numbers are published; live data is limited to 10 instruments per call; every tool call is logged — [INDmoney MCP](https://www.indmoney.com/mcp)
- Holdings linked from outside brokers show, but invested amount may be "unknown"; US stocks held outside INDmoney do not show — [INDmoney MCP](https://www.indmoney.com/mcp)
- On other clients: "Any AI tool that supports MCP can connect. As of now, that primarily means Claude." — [INDmoney MCP](https://www.indmoney.com/mcp)
- The live OAuth metadata (fetched 29 Dec 2026) advertises a dynamic client registration endpoint (`/register`), scopes `portfolio:read`, `market:read`, `insights:write`, grants `authorization_code` and `refresh_token`, PKCE S256, and only `client_secret_post` / `client_secret_basic` client authentication — [OAuth metadata](https://mcp.indmoney.com/.well-known/oauth-authorization-server)

**Trading API (INDstocks / "INDmoney API Suite")**
- API access is free; brokerage is a flat Rs 10 per order (an older search snippet said Rs 5; the current FAQ says Rs 10) — [API FAQ](https://api-docs.indstocks.com/faq)
- `GET https://api.indstocks.com/portfolio/holdings` returns symbol, ISIN, total quantity, T1 and DP quantities and average price for demat equity; no current value, so combine with quotes — [Portfolio docs](https://api-docs.indstocks.com/portfolio_funds/)
- US stocks: "Global Stocks APIs" launched 26 Nov 2026 — [Changelog](https://api-docs.indstocks.com/changelog/)
- `GET https://api.indmoney.com/global/v1/portfolio` returns symbol, quantity, average price (USD), invested amount; 10 rows per page, 10 calls per minute; `GET /v1/wallet` returns USD balances — [Global portfolio docs](https://api-docs.indstocks.com/global/portfolio-wallet/)
- Global APIs need only an INDmoney US stocks account: no Indian stocks account, static IP or "API undertaking" — [Global overview](https://api-docs.indstocks.com/global/)
- Mutual funds are not in the endpoint list — [API overview](https://api-docs.indstocks.com/api-overview)
- Token expires at 07:00 IST the next day, whenever it was created. It can be generated on the website, or by `POST https://api.indmoney.com/generate/token` with Client ID, MPIN and a TOTP code. A new token cancels the old one; the same token works for Indian and Global APIs — [Users/Auth docs](https://api-docs.indstocks.com/Users/), [Global authentication](https://api-docs.indstocks.com/global/authentication/)
- Static IP is required only for placing, modifying and cancelling orders (NSE circular NSE/INVG/67858, 5 May 2025). Read-only endpoints do not need it; the docs name quotes, historical data, order book, profile and funds — [Users docs](https://api-docs.indstocks.com/Users/), [FAQ](https://api-docs.indstocks.com/faq)
- Rate limits: quote APIs 5 per second and 100,000 per day; "non-trading" APIs 15 per second and 100,000 per day — [Conventions](https://api-docs.indstocks.com/conventions/)

**Terms and exports**
- INDmoney's general terms: "limited licence to use the INDmoney Platform for your personal and non-commercial use"; no copying, republishing or distribution of information from the platform without written permission; no reverse engineering — [Terms of Services](https://www.indmoney.com/terms-of-services)
- Exports: Tax Centre has a Download Report menu with a Tax P&L report, plus Holding Statement (stocks and MF units held in the linked demat, by financial year), dividend report, and reports for US stocks and mutual funds — [Tickertape guide, Sep 2026](https://www.tickertape.in/blog/indmoney-demat-holding-statement-download/)
- An unofficial `indmoney-mcp-python` project exists that uses browser automation rather than OAuth — [glama listing](https://glama.ai/mcp/servers/VIckys-AI-Stuffs/indmoney-mcp-python)

### Inferences
- Can an iOS app be an MCP OAuth client? Technically yes: registration and refresh are advertised, and MCP is plain JSON-RPC over HTTPS. Two cautions: (1) the server advertises only client-secret authentication, so a purely public native client may be refused, though a per-install registered client would hold its own secret; (2) which redirect URIs it accepts (custom scheme, universal link) is unknown. I did not register a client.
- Personal use by the account holder looks low-risk. For a published app, get written permission from INDmoney (support@indmoney.com), because the general terms are non-commercial and Apple can ask for proof of permission (see last section).
- The unofficial browser-automation project should be avoided: it handles login credentials and likely conflicts with the terms.
- TOTP automation means storing MPIN + TOTP secret, enough to trade. A daily manual token paste, or on-device Keychain storage behind Face ID, is safer.
- The MCP tool list may be wider than the public page. The coordinator's session exposes tool names such as `us_stocks_wallet_balance`, `indian_stocks_orders`, `us_stocks_dividends`; I saw only the names and did not call them.

### Gaps
- No MCP-specific or API-specific terms ("API undertaking" text) were found publicly.
- The static IP rule for `/portfolio/holdings` specifically is not named, only "read-only endpoints".
- File format (PDF/Excel/CSV) of the INDmoney reports is not confirmed.
- How fresh EPF, NPS, PPF and FD values are inside INDmoney, and how they get there, is not documented on the MCP page.

## Consolidated Account Statement (CAS)

### Takeaway
CAS is the best legitimate, broker-independent source for a published app. The depository eCAS covers demat holdings plus mutual funds, and NPS if the user opts in; it arrives by email as a password-protected PDF. It can be parsed on device, but a Swift parser has to be written or ported.

### Cited Findings
**Depository eCAS (NSDL/CDSL)**
- Covers holdings and transactions in demat accounts at both NSDL and CDSL, plus MF units in statement-of-account form, consolidated by PAN — [Multibagg summary, Sep 2026](https://www.multibagg.ai/market-pulse/articles/sebi-cas-consultation-timeline-changes-cmtz4kyc7000z2ys5nftqqp7y); both-depository coverage also stated by [CASParser docs](https://casparser.in/docs/guides/cdsl-fetch.md)
- Monthly if there was any transaction, by the 12th for e-CAS; if none, half-yearly, by 18 April and 18 October — [Business Standard, 15 Feb 2025](https://www.business-standard.com/markets/news/sebi-revises-timelines-for-issuance-of-consolidated-account-statements-125021501008_1.html); circular [SEBI/HO/MRD/PoD1/CIR/P/2025/16, 14 Feb 2025](https://www.sebi.gov.in/legal/circulars/feb-2025/revised-timelines-for-issuance-of-consolidated-account-statement-cas-by-depositories_91927.html)
- Email has been the default dispatch mode since 1 Aug 2024 — [Business Standard, Jul 2024](https://www.business-standard.com/markets/news/sebi-mandates-email-as-default-mode-for-dispatching-cas-by-depositories-124070200607_1.html)
- NSDL e-CAS is a digitally signed PDF; password is the PAN of the first/sole holder in capitals; previous 12 months can be viewed on the NSDL CAS site — [NSDL FAQ](https://investor.nsdl.com/portal/en/kb/articles/faqs-on-cas-26-10-2023), confirmed by [Geojit](https://support.geojit.com/support/solutions/articles/89000007569-what-is-the-password-to-open-my-cas-)
- CDSL's password is also the PAN — [CASParser parsing guide](https://casparser.in/docs/guides/parsing.md)
- NPS can be included on consent, given on the CRA website; fee 10 paise per email statement, Re 1 per physical — [PFRDA circular PFRDA/2023/26/Sup-CRA/07, 10 Aug 2023](https://www.npscra.proteantech.in/download/Circular-Inclusion%20of%20NPS%20SoT%20in%20CAS.pdf)
- Coming: RBI expects bank deposit information to be added to CAS through Account Aggregators by 31 Dec 2026, starting with banks already connected — [The Policy Edge](https://www.policyedge.in/p/rbi-plans-to-let-customers-use-any-account-aggregator-to-share-financial-data), [5paisa, Oct 2026](https://www.5paisa.com/blog/bank-deposits-investments-consolidated-statement-january)
- The enabling consent template for depositories' eCAS and investor dashboards (CT052) was published 27 Nov 2026 — [Sahamati newsletter, 28 Dec 2026](https://sahamati.org.in/november-december26-edition-varta-the-sahamati-newsletter/)
- Adding insurance is only a proposal (SEBI wrote to IRDAI, reported 15 Oct 2026) — [CAalley](https://caalley.com/news-updates/indian-news/sebi-writes-to-irdai-to-include-insurance-data-in-consolidated-statement)

**CAMS/KFintech CAS and MFCentral**
- CAMS or KFintech "mailback" CAS covers all mutual funds across both registrars; Detailed variant has full transaction history; KFintech uses a password the user sets at request time — [CASParser generator guide](https://casparser.in/docs/guides/cas-generator.md), [parsing guide](https://casparser.in/docs/guides/parsing.md)
- MFCentral has CAS summary and detailed APIs, used by smallcase Gateway: user enters PAN and mobile/email, gets an MFCentral OTP, and holdings arrive at the partner's webhook — [smallcase docs, updated Apr 2026](https://developers.gateway.smallcase.com/reference/create-transaction-mf-holdings-import-copy.md)

**Parsers**
- `casparser` (Python, MIT) v1.5.1, released 24 Dec 2026: parses CAMS, KFintech, NSDL and CDSL PDFs to JSON/CSV. It rejects re-printed PDFs and does not support MFCentral statements. Since v1.0 it uses pypdfium2 (Apache/BSD), so no GPL/AGPL dependency. It publishes JSON Schemas and flags schemes that do not reconcile — [PyPI](https://pypi.org/project/casparser/)
- A Rust `cas-parser` crate also exists (v0.2.0) — [docs.rs](https://docs.rs/crate/cas-parser/0.2.0/features)
- casparser.in (a separate hosted service) pricing on 29 Dec 2026: Free 10 credits/month; Lite Rs 999/month for 50 credits (CAMS/KFintech only by API); Pro Rs 3,500/month for 200 credits (adds NSDL/CDSL, Gmail inbox, CDSL OTP fetch); Ultra Rs 10,500/month for 750. One parse = 1 credit — [Pricing](https://casparser.in/pricing)
- Its output schema includes demat equities, bonds, government securities, AIFs, demat MFs, MF folios, insurance and NPS — [Response schema](https://casparser.in/docs/learn/response-schema.md)
- It says PDFs are deleted immediately after parsing and hosting is in India; SOC 2 and ISO 27001 are "planned" — [Security](https://casparser.in/docs/resources/security.md)
- Its CDSL OTP fetch returns up to 6 monthly eCAS PDFs but relies on "automated captcha solving" of CDSL's portal; NSDL has no equivalent — [CDSL fetch guide](https://casparser.in/docs/guides/cdsl-fetch.md)
- Apple PDFKit can open a password-protected PDF on device: `PDFDocument.unlock(withPassword:)`, iOS 11+ — [Apple docs](https://developer.apple.com/documentation/pdfkit/pdfdocument/unlock(withpassword:))

### Inferences
- On-device Swift parsing is feasible: unlock with PDFKit, extract text with positions, then port casparser's rules (MIT licence allows it with attribution). Budget for several layouts and for breakage when issuers change templates; use casparser's JSON Schema and "units must reconcile" check as the test harness.
- Best iOS flow: share-sheet import from Mail. It needs no inbox permission and keeps PAN and PDFs on the phone.
- SGBs held in demat should appear in eCAS as government securities; SGBs held in RBI certificate/bank form should not. I did not find an official line confirming either.
- The captcha-solving CDSL fetch is a terms-of-use risk for a published app. Avoid it.
- US stocks, PPF and EPF are not in CAS.

### Gaps
- MFCentral direct API onboarding terms and price are not public; I found only partner use.
- SEBI circular text itself was not machine-readable here; dates come from Business Standard.
- Whether deposit data will actually appear in January 2027 statements is not yet observable. "By 31 December 2026" was the RBI's expectation.
- CDSL's own site blocked automated reading.

## US stocks bought through INDmoney

### Takeaway
INDmoney Global (IFSC) Pvt Ltd in GIFT City is the introducing broker; the US side is Alpaca Securities LLC or DriveWealth LLC. A direct, official holdings API has existed since 26 Nov 2026, but it is INDmoney's, not the US custodian's.

### Cited Findings
- INDmoney names Alpaca Securities LLC and DriveWealth LLC (SEC/FINRA), and GTN Europe (UK FCA), as clearing institutions — [US stocks FAQ](https://indmoney.com/us-stocks-faq)
- INDmoney Global is an IFSCA-registered broker-dealer acting as introducing broker — [Terms](https://www.indmoney.com/terms-of-services)
- Two account structures exist. Under the "Consolidated Account" structure, INDmoney Global does not open an account in the investor's name with the overseas broker; it keeps a sub-ledger in the investor's name — [Mandatory disclosures](https://www.indmoney.com/page/mandatory-disclosures)
- INDmoney commits to providing statements, trade confirmations and tax reports electronically through the platform or by email — [Consolidated Account terms](https://www.indmoney.com/page/consolidated-account-terms)
- Holdings and wallet API: see the INDmoney section — [Global portfolio docs](https://api-docs.indstocks.com/global/portfolio-wallet/)

### Inferences
- Alpaca and DriveWealth have APIs for their partners, but an INDmoney customer should not expect direct credentials there, especially under the consolidated structure.
- Current value = quantity x US quote x USD/INR. INDmoney's Global quotes endpoint can price it for personal use.

### Gaps
- Which structure and which US broker applies to a given account can only be read from that account's own statements.
- Content and format of the US account statement were not found publicly.

## NPS

### Takeaway
There is no public NPS API for individuals. Units from the CRA statement (or eCAS with NPS opted in) times the free daily NPS Trust NAV gives an accurate value. NPS is a defined Account Aggregator data type, but only regulated entities can receive that data.

### Cited Findings
- Three CRAs: Protean, KFin Technologies, CAMS — [Sahamati](https://sahamati.org.in/cras-as-fips-under-account-aggregator/)
- PFRDA made CRAs Financial Information Providers in Sept 2022 and set out their role in March 2023, including real-time data — [Sahamati](https://sahamati.org.in/cras-as-fips-under-account-aggregator/)
- "Balances under the National Pension System (NPS)" is listed financial information, and Central Recordkeeping Agencies are listed providers, in RBI's AA Directions — [RBI Account Aggregator Directions, 2025 (the 2016 version is marked withdrawn, Dec 2025)](https://www.rbi.org.in/scripts/BS_ViewMasDirections.aspx?id=12936)
- Statement routes: CRA login with PRAN; UMANG email; DigiLocker (search PFRDA, choose CRA) — [HDFC Bank](https://www.hdfcbank.com/personal/resources/learning-centre/invest/how-to-access-your-nps-statement), [ClearTax](https://cleartax.in/s/nps-statement-download)
- Transaction statement is a PDF; one state-government guide says Excel or PDF — [Assam finance SOP](https://doatfinance.assam.gov.in/sites/default/files/swf_utility_folder/departments/dat_finance_uneecopscloud_com_oid_71/menu/document/SOP%20-%20%20Statement%20of%20Transaction%20and%20Statement%20of%20Holdings.pdf)
- NPS statement can be added to eCAS by consent (see CAS section) — [PFRDA circular](https://www.npscra.proteantech.in/download/Circular-Inclusion%20of%20NPS%20SoT%20in%20CAS.pdf)
- NAV: NPS Trust serves a tab-separated file without login, with date, pension fund manager, scheme ID, scheme name and NAV. On 29 Dec 2026 it carried NAVs dated 28 Dec 2026 — [NPS Trust NAV file](https://npstrust.org.in/nav-report-excel)

### Inferences
- Store units per scheme ID (for example, separate E, C and G schemes per tier), then multiply by that day's NAV. New contributions need a fresh statement or manual entry.
- Match on scheme ID, not name: the file has separate "DIRECT" and "GS" variants with slightly different NAVs.

### Gaps
- Exact PDF password rule is inconsistent across sources; follow the CRA's email.
- Whether all three CRAs are live on Account Aggregators in Dec 2026 is not confirmed.
- No explicit reuse licence for the NPS Trust NAV file was found.

## EPF

### Takeaway
There is no official third-party API for EPF, and I found no evidence that EPFO is live on Account Aggregator. Use a typed or imported passbook balance and calculate forward. The latest declared rate is 8.25% for FY 2025-26.

### Cited Findings
- Rate 8.25% for FY 2025-26, credited to about 34 crore accounts by 15 July 2026 — [Business Today, 16 Jul 2026](https://www.businesstoday.in/personal-finance/news/story/first-time-ever-by-july-15-epfo-credits-8-25-interest-to-34-crore-accounts-ahead-of-schedule-543335-2026-07-16)
- The EPF Scheme 2026 replaced the 1952 scheme from 29 June 2026. Under paragraph 42, opening balance earns 12 months' interest; a new credit earns interest from the first day of the month after it is credited; withdrawn sums earn interest up to the end of the month before withdrawal; total rounded to the nearest rupee — [Upstox](https://upstox.com/news/personal-finance/latest-updates/new-epf-scheme-2026-how-provident-fund-interest-will-be-credited-by-epfo/article-196228/)
- Balance by missed call to 9966044425, or SMS `EPFOHO UAN <LAN>` to 7738299899 — [EPFO passbook portal](https://passbook.epfindia.gov.in/MemberPassBook/Login)
- WhatsApp service launched 1 Nov 2026 (+91 8796441800): balance, passbook details, last five transactions — [eGov magazine](https://egov.eletsonline.com/?p=107365)
- DigiLocker gives PF balance and passbook; at launch (Aug 2025) it was Android-only, with iPhone users told to use UMANG — [Angel One](https://www.angelone.in/news/personal-finance/epfo-on-digilocker-check-pf-balance-download-uan-card-and-ppo-anytime)
- EPFO cautions against engaging third-party companies or agents for EPFO services, because it may expose financial data — [PIB, June 2025](https://pib.gov.in/PressReleasePage.aspx?PRID=2136592); it also tells members not to share UAN, password or OTP — [Ujjivan SFB summary](https://www.ujjivansfb.bank.in/banking-blogs/personal-finance/protect-epf-account-from-online-fraud)
- RBI's AA Directions do not name EPFO as a provider or EPF as an information type, though RBI may add others — [RBI Directions](https://www.rbi.org.in/scripts/BS_ViewMasDirections.aspx?id=12936)

### Inferences
- Formula: monthly interest = opening balance of the month x annual rate / 12, summed over the year and credited at year end. Show it as "accrued, not yet credited".
- Vendors that sell "EPF passbook by UAN + OTP" APIs work by logging in as the member. That conflicts with EPFO's advice; do not use it in a published app.
- An iOS app cannot read SMS or WhatsApp replies automatically. The user can paste the text for parsing.

### Gaps
- FY 2026-27 rate: no declaration found.
- Whether DigiLocker EPF documents now work on iPhone was not confirmed.
- EPFO 3.0: no third-party data API found in the coverage read.

## PPF

### Takeaway
No feed exists that a solo developer can use. Keep a deposit ledger and calculate: the rule is simple and official. The rate is 7.1% for Oct-Dec 2026. Jan-Mar 2027 was not announced in anything I found as of 29 Dec 2026.

### Cited Findings
- Oct-Dec 2026 (Q3 FY27) rate 7.1%, unchanged — [Business Today, 30 Sep 2026](https://www.businesstoday.in/personal-finance/story/small-savings-scheme-interest-rates-unchanged-for-q3-fy27-check-ppf-scss-ssy-rates-558892-2026-09-30)
- Jan-Mar 2027: still awaited; expected around 31 Dec 2026 — [Upstox](https://upstox.com/news/personal-finance/investing/small-savings-schemes-6-things-ppf-nsc-scss-kvp-and-post-office-deposit-investors-should-know-going-into-2027/article-205589/), [Billcut](https://www.billcut.com/blogs/small-savings-interest-rate/)
- Rule (PPF Scheme 2019, para 7): interest for a calendar month is on the lowest balance between the close of the fifth day and the end of the month; credited at the end of each year — [Scheme text, TaxGuru](https://taxguru.in/income-tax/public-provident-fund-scheme-2019.html)
- PPF is not among the information types listed in RBI's AA Directions (bank deposits are defined as fixed, savings, recurring and current) — [RBI Directions](https://www.rbi.org.in/scripts/BS_ViewMasDirections.aspx?id=12936)
- INDmoney's MCP page names PPF as a supported asset type — [INDmoney MCP](https://www.indmoney.com/mcp)

### Inferences
- Algorithm: for each month, base = min(balance at close of the 5th, every later balance in that month); interest += base x rate / 12, using the rate in force that quarter; on 31 March add the year's total to the balance. A deposit on or before the 5th counts for that month; after the 5th it starts next month.
- Ship the quarterly rate table as remote config so a change does not need an app update. Let the user correct the yearly credited interest from the passbook, which absorbs rounding differences.

### Gaps
- No official machine-readable rate feed found. Recheck the finance ministry notice after 31 Dec 2026.
- Rounding method inside banks is not stated in the text read.

## Fixed deposits

### Takeaway
Manual entry plus a formula is accurate enough and needs no permission. Automated FD data exists only through Account Aggregator (regulated recipients), or possibly the expanded CAS from January 2027.

### Cited Findings
- Fixed and recurring deposits are listed financial information under AA — [RBI Directions](https://www.rbi.org.in/scripts/BS_ViewMasDirections.aspx?id=12936)
- A Financial Information User must be "registered with and regulated by any financial sector regulator" — [RBI Directions](https://www.rbi.org.in/scripts/BS_ViewMasDirections.aspx?id=12936)
- Example bank rule (HDFC): over 6 months, interest is calculated quarterly and, for reinvestment, added to principal; 6 months or less earns simple interest counted in days — [HDFC Bank](https://hdfcbank.com/personal/save/deposits/fixed-deposit-interest-rate)
- RBI defines reinvestment deposits as ones where interest is reinvested at the same contracted rate until maturity — [RBI Deposit Directions 2025, updated 1 Oct 2026](https://www.rbi.org.in/Scripts/BS_ViewMasDirections.aspx?id=13157)
- Bank deposits in CAS: see CAS section — [The Policy Edge](https://www.policyedge.in/p/rbi-plans-to-let-customers-use-any-account-aggregator-to-share-financial-data)

### Inferences
- Cumulative FD: value = P x (1 + r/4)^(completed quarters), plus simple interest on the broken period. Payout FD: value = P, with interest shown as income. Short FD: P x (1 + r x days/365).
- Capture: bank, principal, rate, start and maturity dates, payout type, TDS flag. Offer an override for the maturity amount printed on the FD advice, and calibrate to it.
- The shown value is accrued value, not what an early withdrawal would pay.

### Gaps
- Compounding frequency and day count vary by bank; only HDFC's page was read.

## Price feeds to revalue holdings daily

### Takeaway
For personal use, free sources cover everything. For a published app, NSE data costs at least Rs 1 lakh a year even for end-of-day prices, US quote vendors' free tiers bar public display, and AMFI's site terms are personal and non-commercial, so MF NAV reuse needs clearance too.

### Cited Findings
| Feed | What it gives | Personal use | Display in a published app |
|---|---|---|---|
| AMFI `NAVAll.txt` | Scheme code, ISINs, name, plan, NAV, date for all funds. 28 Dec 2026 NAVs present on 29 Dec — [file](https://www.amfiindia.com/spages/NAVAll.txt) | Yes | Not granted by site terms: "personal and non-commercial use only", no public display without written agreement — [AMFI terms](https://www.amfiindia.com/terms-of-use) |
| mfapi.in | JSON, history, no key, refreshed 6 times a day — [site](https://www.mfapi.in/) | Yes | No licence text found. Unofficial. One scheme returned a 24 Dec NAV on 29 Dec |
| NPS Trust | Daily NPS NAV file — [file](https://npstrust.org.in/nav-report-excel) | Yes | No reuse terms found |
| NSE | EOD capital market data Rs 1,00,000 a year per medium; 15-minute-delayed 1-minute snapshot Rs 1,20,000; real-time snapshot on a free mobile app Rs 23,45,000. Website and app are separate media; taxes extra — [NSE pricing effective 1 Apr 2026](https://nsearchives.nseindia.com//web/mediaattachment/2026-03/NSE_Pricing_file_-_Domestic_clients_20260309171343.pdf) | Use broker API quotes | Paid licence |
| INDstocks quotes | Indian and US quotes with the user's own token — [overview](https://api-docs.indstocks.com/api-overview), [global](https://api-docs.indstocks.com/global/) | Yes | Not addressed in the docs; ask |
| Twelve Data | Free Basic: 8 credits a minute, 800 a day — [pricing](https://twelvedata.com/pricing) | Yes | Basic is "not licensed for commercial use"; external display needs a redistribution add-on or agreement — [terms](https://twelvedata.com/terms) |
| Alpha Vantage | 25 requests a day free — [support](https://www.alphavantage.co/support/) | Yes | Personal, non-commercial unless agreed in writing — [terms](https://www.alphavantage.co/terms_of_service/) |
| Finnhub | US quotes | Yes | No redistribution, including derived results, without approval — [terms](https://finnhub.io/terms-of-service) |
| EODHD | EOD prices | Yes | Listed plans are personal use only; commercial by quote — [EODHD](https://eodhd.com/financial-apis/commercial-vs-personal-license-use) |
| Frankfurter | USD/INR reference rate, no key, open source, self-hostable; 93.5 for 28 Dec 2026; has an FBIL provider — [site](https://frankfurter.dev/), [FBIL provider](https://frankfurter.dev/providers/fbil/) | Yes | API is free; terms of the underlying FBIL rate not found |
| gold-api.com | XAU spot in USD, free up to 6 requests a second — [site](https://gold-api.com/) | Yes | "Commercial use of the API is always permitted", including mobile apps — [terms](https://gold-api.com/terms) |

### Inferences
- For a published v1, avoid exchange licences: show the user's own last imported value from CAS, MF and NPS NAVs (after clearance), and gold and FX. Add stock prices only when revenue covers a licence, or through a vendor whose contract includes NSE/BSE and US display rights.
- Keep personal-build price sources behind a protocol so they can be swapped before App Store release.
- International gold spot x USD/INR is not the Indian retail price (import duty, GST, local premium are missing). Label it as indicative.

### Gaps
- BSE data pricing and FBIL redistribution terms were not found.
- US exchange display fees through each vendor were not priced.

## Rules that decide what a published app can do

### Takeaway
A solo developer cannot receive Account Aggregator data directly, and Apple expects finance apps to come from a legal entity with permission for each third-party source. On-device import plus manual entry avoids most of this.

### Cited Findings
- AA data can go only to entities regulated by RBI, SEBI, IRDAI, PFRDA or the Department of Revenue — [RBI Directions](https://www.rbi.org.in/scripts/BS_ViewMasDirections.aspx?id=12936)
- RBI interoperability: customers will be able to use any one AA for all their data, expected by 31 Dec 2026 — [The Policy Edge](https://www.policyedge.in/p/rbi-plans-to-let-customers-use-any-account-aggregator-to-share-financial-data); experience guidelines published 18 Nov 2026 — [Sahamati](https://sahamati.org.in/november-december26-edition-varta-the-sahamati-newsletter/)
- Apple 5.2.2: an app using a third-party service must be specifically permitted under that service's terms, with authorisation provided on request — [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- Apple 5.1.1(ix): apps in highly regulated fields such as financial services, or needing sensitive user information, should be submitted by a legal entity, not an individual developer; 3.2.1(viii) says money-management apps should come from the institution performing the service with the needed licences — [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)

### Inferences
- Plan for a company Apple Developer account before launch. A tracker that only stores what the user imports has a better case than one that connects accounts, but review outcome is not predictable.
- Suggested order: (1) personal build with the INDstocks and Global APIs, optionally MCP; (2) on-device CAS import; (3) PPF/EPF/FD calculators; (4) for launch, drop INDmoney connections unless permitted, clear price licences, then consider a regulated partner for AA.

### Gaps
- Indian legal advice on whether a pure tracker needs any registration was not researched here.
