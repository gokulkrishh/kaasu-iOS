# Wise, ICICI/HDFC email detail, and email coverage by item (state as of 29 December 2026)

**Labels.** [P] primary page (Wise, bank, RBI, PFRDA). [C] public parser code or its author's notes: shows an email exists for that author, not for every customer. [S] press, blog or search summary. Public web only; no inbox or account was opened. Scope was widened mid-task: email is now the single data source for everything, so the coverage table comes first.

## Email coverage by item: what does email alone give?

### Takeaway
Email works well for card spends, HDFC UPI, Indian demat and mutual fund holdings, and card/bank statements. It is **not enough** for EPF or for PPF balances, is unproven for INDmoney US holdings and for loan balances, and needs a one-time opt-in for NPS. Those need a typed starting balance plus calculation.

### Cited Findings

**Summary table.** "Unverified" means no source was found, not that the email does not exist.

| Item | Emails that exist | Sender | Frequency | Body or PDF | Password | Fields | Still missing after email |
|---|---|---|---|---|---|---|---|
| **HDFC FD** | (a) FD advice, on request [P1]. (b) "Combined Email Statement" with a term-deposit summary [C1]. Opening, renewal, maturity, interest emails: unverified | (b) hdfcbanksmartstatement@hdfcbank.bank.in (older: .net). (a) unverified | (a) per request (b) monthly | (a) format unverified (b) PDF | (b) Customer ID [C1] | (a) amount, tenure, rate, maturity value and date [P1] | Whether this customer gets the combined version; an HDFC form says email registration covers only savings/current [P2] |
| **ICICI FD** | Account e-statement can show balance of FDs *linked to the savings account*, and an FD interest/TDS summary (user-uploaded samples) [S1]. Advice, renewal, maturity emails: unverified | estatement@icici.bank.in [C2] | Monthly | PDF | See ICICI section | FD balance; one sample shows maturity date | FDs not linked to that account; rate and terms |
| **PPF (HDFC, ICICI, other)** | None found specific to PPF. Transfer from savings shows as a normal bank debit | – | – | – | – | Deposit amount via the debit only | **Balance and yearly interest.** Needs opening balance + formula |
| **EPF** | None found from EPFO. Channels found are SMS, missed call, WhatsApp (since 1 Nov 2026), portal [S2]. Employer payslip email: depends on employer, unverified | – | – | – | – | – | **Everything.** Needs typed or uploaded passbook + formula |
| **NPS** | (a) Yearly transaction statement by email if opted in [P3]. (b) NPS inside the depository eCAS, after consent on the CRA site [P4]. Per-contribution email: unverified | (b) NSDL-CAS@nsdl.co.in [C3]; (a) unverified | (a) yearly, as of 31 March (b) with eCAS | PDF | (b) PAN (a) sources conflict | Units/transactions; price from NPS Trust NAV file | Contributions between statements. One source says NPS data appears only in NSDL's CAS [C3] |
| **Indian stocks and demat MFs** | (a) eCAS [see existing notes]. (b) Contract note within 24 h of a trade [P5] | (a) eCAS@cdslstatement.com or NSDL-CAS@nsdl.co.in [C3]. (b) INDmoney's sender: unverified | (a) monthly if any transaction, by the 12th; otherwise half-yearly (b) per trade | PDF | (a) PAN in capitals (b) INDmoney's rule unverified | (a) ISIN, quantity, value (b) price, quantity, charges | Average cost is not in the eCAS; build it from contract notes or type it |
| **Mutual funds (all folios)** | CAMS/KFintech CAS. Detailed version (full history) is sent on request | donotreply@camsonline.com, samfS@kfintech.com [C3] | On request (monthly per [C3]) | PDF | Set by the user when requesting | Folio, units, NAV, full transactions | The request step is manual |
| **US stocks via INDmoney** | Terms let INDmoney deliver confirmations, tax statements and notices "through the Platform, by e-mail or by any other electronic means" [P6]. So **email is not promised**. Actual emails: unverified | Unverified. No INDmoney, Alpaca or DriveWealth sender in public parsers searched | Unverified | Unverified | Unverified | Unverified | **Treat full holdings as not available by email** until a real one is seen |
| **Loans (HDFC, ICICI)** | EMI leaves the bank account, so the debit alert or statement line shows it. HDFC emails interest certificate, repayment schedule, balance confirmation **on request** [S3]. Regular loan statement emails: unverified | Unverified | On request | PDF (inferred) | Unverified | EMI amount and date from the debit | Outstanding principal; needs one schedule upload, then calculation |
| **Car insurance** | Policy copy emailed after purchase or renewal: Bajaj, Digit, Zurich Kotak say so [S4] | Per insurer, unverified | Yearly | PDF attachment or link | Unverified | Insurer, policy no., registration, period, IDV (see competitors_compliance_assets.md) | No IDV if only third-party cover is bought; value between renewals is an estimate |
| **Wise** | Emails when money is received and when paid out, and on problems [P7]. Card and balance alerts can be switched on for email [P8] | noreply@wise.com [C4] | Per event | Body; field layout unverified | None | Amount likely; fee, rate, balance unverified | Balance per currency, conversions, backfill: use a yearly CSV |
| **HDFC savings** | UPI and account alerts; monthly combined statement | alerts@hdfcbank.bank.in; hdfcbanksmartstatement@hdfcbank.bank.in | Per event; monthly | Body; PDF | Customer ID [C1] | Payee UPI ID, name, reference, amount; statement adds running balance | – |
| **ICICI savings** | iMobile payment emails; monthly e-statement | customernotification@icici.bank.in; estatement@icici.bank.in | Per event; monthly | Body; PDF | See ICICI section | See ICICI section | UPI paid through other apps, until the January rule works |
| **HDFC credit card** | Spend alerts; monthly statement | alerts@hdfcbank.bank.in; Emailstatements.cards@hdfcbank.bank.in | Per event; monthly | Body; PDF | Sources conflict | Statement email body has **no amounts** [C5] | Amount due needs the PDF |

Sources for the codes:
- [P1] FD/RD advice is "sent to your registered Email ID" after an OTP request and "confirms … deposit amount, tenure, interest rate, maturity value, and maturity date" — [HDFC FD/RD advice](https://www.hdfc.bank.in/fixed-deposit/services/issuance-of-fd-and-rd-advice)
- [P2] Customers on the combined statement who register "shall receive separate Email Statements for only Savings and Current accounts" — [HDFC form, undated, looks old](https://v.hdfcbank.com/content/dam/hdfc-aem-microsites/common-pdfs/pdf/email_statements.pdf). Another HDFC page, for NRIs, says Imperia, Preferred and Classic customers can get combined email statements for all accounts — [HDFC NRI](https://www.hdfc.bank.in/nri-banking/ways-to-bank/email-statements)
- [C1] The combined statement "Bundles a Savings + Term Deposit summary into one PDF"; password is the Customer ID, "confirmed against a real statement"; rows show narration, withdrawal, deposit, closing balance and a reference — [finos-public parser](https://github.com/DroidNinja/finos-public/blob/HEAD/parsers/hdfc_combined_statement_pdf.py). Sender confirmed as `.bank.in` on that author's real mail — [notes](https://github.com/DroidNinja/finos-public/blob/HEAD/docs/ctx/email.md)
- [C2] [life_os parser](https://github.com/ajmalrasi/life_os/blob/HEAD/backend/app/services/statement_parsers/bank_accounts.py), [seed.py](https://github.com/akhilnarang/financial-dashboard/blob/master/scripts/seed.py)
- [C3] [CASParser reference](https://github.com/CASParser/agent-toolkit/blob/HEAD/skills/casparser/references/cas-types.md)
- [C4] A transactional sender, seen in several public repos, e.g. [SpamAssassin allow-list](https://github.com/apache/spamassassin/blob/HEAD/rules/60_welcomelist_auth.cf)
- [C5] "Nothing numeric. Only the card name"; the attachment filename gives the statement date and last card digits. ICICI's card statement email also has no amounts, only the due date — [ledgerline notes, read from the author's inbox 12 Dec 2026](https://github.com/iayusshh/ledgerline/blob/HEAD/docs/research-v2.md)
- [P3] The site offers "Opt for an Email Annual Transaction Statement"; the statement is as of 31 March; an emailed copy can also be requested by phone IVR — [Protean CRA](https://www.npscra.proteantech.in/all-faq-service-request.php). KFintech sends a statement by email when requested; the PRAN opens it — [Zerodha](https://support.zerodha.com/category/mutual-funds/nps/manage-nps/articles/sot-for-nps)
- [P4] Statement is shared yearly "either physically or through email"; adding NPS to CAS is by consent — [PFRDA circular, Aug 2023](https://www.axis.bank.in/docs/default-source/default-document-library/investment/national-pension-scheme-nps/simplified-and-secured-way-to-stay-informed-on-nps-investments.pdf)
- [P5] Contract notes within 24 hours of execution; statement of accounts for funds and securities monthly — [Investor Charter for Stock Brokers](https://taxguru.in/wp-content/uploads/2025/02/Investor-Charter-for-Stock-Brokers.pdf)
- [P6] Clause 11.1 — [INDmoney Global customer terms](https://www.indmoney.com/page/customer-account-terms)
- [P7] [Wise: how we notify you](https://wise.com/help/articles/2553293/how-do-you-notify-me-about-a-transfer) · [P8] [Wise notifications](https://wise.com/help/articles/2952327/how-do-i-manage-my-notifications)
- [S1] Search summary of samples on Scribd, e.g. [one](https://www.scribd.com/document/853577363/ICICI-bank-statement-1); page text could not be read directly
- [S2] [Business Today, 7 Dec 2026](https://www.businesstoday.in/personal-finance/story/epfo-makes-checking-your-pf-balance-and-latest-5-transactions-easier-just-send-h-to-this-whatsapp-number-571606-2026-12-07); SMS/missed call in investments_and_retirement.md
- [S3] Search summary of [HDFC interest certificate](https://www.hdfc.bank.in/xpressway/insta-services/interest-certificate) and [provisional statement](https://portal.hdfc.bank.in/loanapps/provisional-interest-certificate)
- [S4] Search summary of [Bajaj](https://www.bajajallianz.com/motor-insurance.html), [Digit](https://www.godigit.com/motor-insurance/renew-motor-insurance-policy), [Zurich Kotak](https://www.zurichkotak.com/motor-insurance/two-wheeler-insurance/two-wheeler-insurance-policy-renewal)
- CAS timing, passwords, PPF and EPF formulas: already sourced in investments_and_retirement.md. US stocks, PPF and EPF are not in CAS.
- Bank deposits may be added to CAS (RBI expected by 31 Dec 2026). That could later fill the FD gap; not yet observable. Source in the same file.

### Inferences
- **Where email is not enough:** EPF (nothing), PPF balance and interest, loan outstanding, US holdings (assume no), Wise balances and conversions, FD terms if no advice was requested, land value (no email source). Plan a small "opening balance" form for these and calculate forward.
- Email shows events only from the date alerts began. Holdings need a statement or a typed start.
- One-time set-up that raises coverage: register HDFC and ICICI e-statements, request one FD advice per deposit, opt in to NPS email statement and NPS-in-CAS, request one detailed CAMS/KFintech CAS, turn on Wise card and balance emails.
- If the developer later relaxes "email only", INDmoney's own holdings API is the clean fix for US stocks.

### Gaps
- FD opening/maturity, PPF, loan and INDmoney emails: only the developer's own inbox can settle these. A search by sender and subject over one year would answer most rows.

## Wise: can the app read the account automatically?

### Takeaway
Not dependably. Wise now documents personal API tokens for **business accounts only**, limited to payouts, and blocks statements by API except in six countries, none of them India. OAuth needs a partnership and open banking needs a regulated firm. Use Wise emails plus a CSV statement export.

### Cited Findings
**Personal API tokens**
- [P] "Create and use a personal token with a Wise business account." Tokens "are limited to" quotes, recipients, creating transfers, batch groups and tracking transfer events — [Wise personal API tokens](https://docs.wise.com/guides/developer/auth-and-security/personal-api-token)
- [P] Funding transfers and retrieving balance statements "are not supported except for accounts based in the US, Canada, Australia, New Zealand, Singapore, and Malaysia" — same page
- [P] Conflict inside Wise's own pages: a help article says anyone with 2-step verification can create a token in Settings, though its go-live step points to the business account — [Wise help](https://wise.com/help/articles/2958107/getting-started-with-the-api). The API reference describes the token as for "individual personal or small business users" — [API reference](https://docs.wise.com/api-reference)
- [P] Not read-only by nature: the documented purpose is drafting transfers. The token has an editable "access level" — [SMB payouts guide](https://docs.wise.com/guides/product/send-money/use-cases/payouts-smbs). It stays active until revoked.

**Endpoints (all list PersonalToken in the reference, but the guide above excludes them)**

| Endpoint | Returns | Status for a personal token |
|---|---|---|
| `GET /profiles/{id}/balances` | Per currency: available, reserved, cash, total worth | Listed in [reference](https://docs.wise.com/api-reference/balance/balancelist); outside the guide's allowed list. **Untested** |
| `GET /profiles/{id}/activities` | Title, primary and secondary amount as text, status, dates; no fee or rate | Same: [reference](https://docs.wise.com/api-reference/activity/activitylist). **Untested** |
| `GET /transfers` | Source/target currency and value, rate, status | [Reference](https://docs.wise.com/api-reference/standard-transfer/transferlist). Transfers only |
| `GET …/balance-statements/{id}/statement.json` | Everything, with running balance | **Blocked** outside the six countries; max 469 days per call — [reference](https://docs.wise.com/api-reference/balance-statement/balancestatementget) |

**SCA and residence**
- [P] Statements need strong customer authentication for profiles registered outside US, AU, NZ, SG, CA, MY, once every 90 days. The rule is by registration country, so India and Europe are both affected — same statement reference
- [P] An SCA-protected call returns 403 — [SCA guide](https://docs.wise.com/guides/developer/auth-and-security/sca-and-2fa). The old "Personal Token SCA" page is labelled "No longer supported" in search and now returns 404 — [old URL](https://docs.wise.com/api-docs/guides/strong-customer-authentication-2fa/personal-token-sca)

**OAuth, open banking, webhooks**
- [P] OAuth "requires a partnership agreement and mTLS setup" — [Security and access](https://docs.wise.com/guides/developer/auth-and-security)
- [P] Open Banking API is for regulated third-party providers in the UK directory or with an eIDAS certificate — [Open Banking](https://docs.wise.com/guides/developer/open-banking)
- [P] `balances#update` would be ideal (amount, currency, balance after, reference) — [event](https://docs.wise.com/api-reference/webhook-event/eventbalancesupdate). But the profile subscription endpoint lists only the OAuth user token — [reference](https://docs.wise.com/api-reference/webhook/webhookprofilesubscriptioncreate). The SMB guide says personal-token businesses can use profile webhooks for transfer status; nothing found says so for balances.

**If the account is registered in India**
- [P] Residents can hold money only "when travelling overseas", via the Wise Travel Card: 40+ currencies, not INR; usable abroad only — [where you can hold](https://wise.com/help/articles/2813542/where-do-i-need-to-live-to-hold-money-with-wise), [travel card](https://wise.com/help/articles/1Kthw8UbEl3E5k7jYtdUOx/wise-travel-card-in-india)
- [P] The card is a prepaid forex card issued by Vaho Forex — [card terms](https://wise.com/in/legal/card-supplement-agreement)
- [P] Sending abroad is offered. Receiving client payments is a Wise Business feature: auto-converted to INR and paid to an Indian bank, with an e-FIRC by email — [How Wise works in India](https://wise.com/in/blog/how-does-wise-work), [Indian businesses](https://wise.com/help/articles/71lNXW0Ls3gEFhUH8PtodV/receiving-payments-for-indian-businesses)
- [S] Competitor Winvesta says Wise told India personal customers that holding, receiving and cards end from 5 April 2026 — [Winvesta](https://www.winvesta.in/blog/businesses/wise-vs-winvesta-which-is-actually-better-for-indian-freelancers-in-2026). **No Wise notice found**; the travel card page suggests a later, separate product.

**If registered elsewhere**
- [P] Full balances and card in most listed countries. API statements work only for business accounts in the six countries.

**Exports**
- [P] Statements per currency or jar, up to 365 days per file; several files for longer. Web: PDF, XLSX, CSV, MT940, QIF, CAMT.053. App: PDF, CSV, XLSX — [Wise statements](https://wise.com/help/articles/2736049/how-do-i-download-a-statement). No overall history limit is stated.
- [P] Web-only transaction list, CSV or PDF, up to 365 days — [transaction history](https://wise.com/help/articles/2489458/how-do-i-download-a-list-of-my-transfers)

**Statement fields** [P, statement reference]

| Need | Field |
|---|---|
| Native amount, currency | `amount.value`, `amount.currency` (negative = debit) |
| Fee | `totalFees` |
| Card spend abroad | `details.amount` (original), `exchangeDetails.rate`, `details.merchant` |
| Conversion | `details.type = CONVERSION`, `sourceAmount`, `targetAmount`, `fee`, `rate` |
| Balance after, unique ID | `runningBalance`, `referenceNumber` |

### Inferences
- **Conversion between two Wise balances:** one transfer with two legs, joined by `referenceNumber`. Spending = the fee only.
- **Wise → HDFC/ICICI:** match the Wise debit to a bank credit on target INR amount (source minus fee, times rate), within about 3 working days. Mark both as transfer; only the fee is spending. If only one side is seen, ask.
- **Bank → Wise load (India card):** same rule; fee, GST and any TCS are separate lines. TCS is a tax credit, not spending.
- Store native amount and currency as the truth; convert to INR for display.
- Even if a token happened to work, one that can draft transfers conflicts with the read-only rule unless its access level is truly read-only.

### Gaps
- Account country and type (personal or business) are unknown and decide everything here.
- No real Wise email sample was found, so card, conversion and fee fields in email are unconfirmed.
- CSV column names were not verified.

## ICICI Bank: how well does email capture transactions?

### Takeaway
Until January 2027, only UPI payments made **inside iMobile** are proven to trigger an email. Payments from Google Pay, PhonePe and similar are unproven. ICICI says it will email all electronic transactions; the monthly e-statement is the safety net.

### Cited Findings
- [C] Real email, 6 Dec 2026, from customernotification@icici.bank.in, subject "Alert for transaction through ICICI Bank iMobile": "You have successfully made a UPI payment of ₹1,000 using the iMobile app to <NAME>. The payment was initiated from your ICICI bank account XXXXXXXX1234 through transaction ID 1113XXXXXXXX on Dec 06, 2026 at 09:44 PM." The ID matches the UPI reference in the bank's SMS — [budgetify notes](https://github.com/Yolo-cell-hash/budgetify-email-engine/blob/HEAD/notes/email-alert-formats.md). A second project parses the same wording — [Tabby](https://github.com/krishnavadlamudi5/Tabby/blob/HEAD/server/finance/services/ingest/parsers/icici.ts)

| Field | iMobile UPI email | Generic account alert |
|---|---|---|
| Amount, account digits | Yes | Yes |
| Payee | Name (UPI ID assumed only if no name) | In "Info:" narration |
| UPI reference | Yes | Sometimes in narration |
| Date / time | Both | Date only |
| Balance | No | No |

- [C] The same notes cite a Reddit report that ICICI may email UPI payments only when made in its own app; "a UPI payment made in another app" is listed as not yet seen.
- [C] Generic alert: "Your ICICI Bank Account XX… has been credited/debited with INR … on 30-Jun-26. Info: <narration>" — [icici.py](https://github.com/akhilnarang/bank-email-parser/blob/master/bank_email_parser/parsers/icici.py). It is not proven to fire for every UPI debit.
- [C] Senders to allow: customernotification@, credit_cards@, cards@, services@, estatement@ on icici.bank.in, plus older icicibank.com versions — [jhapi](https://github.com/dasAbhijit/jhapi/blob/HEAD/src/core/parsers/index.ts), [seed.py](https://github.com/akhilnarang/financial-dashboard/blob/master/scripts/seed.py). Both ICICI domains publish DMARC reject (checked 29 Nov 2026) — budgetify notes.

**January 2027**
- [S] From 7 January 2027 SMS stops for electronic transactions of ₹500 or less; email alerts for all amounts — [Outlook Money, quoting the bank's notice](https://www.outlookmoney.com/banking/icici-bank-to-stop-sms-alerts-for-these-transactions-from-january-7). [C] Customer SMS: "Email alerts will continue for all amounts" — budgetify notes. ICICI's own web notice was not found.
- Fees: RBI bars charging for these SMS alerts (same Outlook article; rule detail in expense_capture_ios.md). ICICI's older 15 paise per SMS fee still appeared in search summaries of its charges pages. No email fee found.
- Switching on: update the email in iMobile → Services → Update Personal Details → Update E-mail ID (same article). No separate ICICI email-alert switch or email threshold was confirmed.

**E-statement**
- [P] Register in iMobile or Net Banking; "password-protected"; on-demand PDF or Excel can be downloaded or emailed — [ICICI statements](https://www.icici.bank.in/personal-banking/accounts/savings-account/statements)
- [C] Sender estatement@icici.bank.in, subject like "ICICI Bank Statement from October 01, 2026 to October 31, 2026", i.e. monthly — [mailsort-ai test data](https://github.com/sdhanush13/mailsort-ai/blob/HEAD/tests/unit/services/gmail/test_organize.py)
- [S] Password: guides disagree (first 4 letters of name + DDMM is most common; others say DDMMYYYY or an account-number form) — [ClearTax](https://cleartax.in/s/icici-bank-statement-password), [Lemonn](https://lemonn.co.in/blog/banking/icici-bank-account-statement-download-password-methods-guide/). The ICICI pages read do not state the rule.
- [C] Deposit/withdrawal columns lose their labels in text extraction; one parser infers direction from the balance change — [life_os](https://github.com/ajmalrasi/life_os/blob/HEAD/backend/app/services/statement_parsers/bank_accounts.py)

### Inferences
- Treat ICICI alerts as partial until a Google Pay/PhonePe payment is seen by email in January. Use the statement to add misses, flagged as late.
- For past history, request statements by email; alerts cannot be backfilled.

### Gaps
- Whether ICICI statement UPI lines carry both payee and reference was not confirmed from a readable sample. Likely (its alerts use `UPI/<ref>/<name>`), but check a real one.

## HDFC Bank: current senders and card statement format

### Takeaway
HDFC is the strongest bank for email. Alerts for accounts, UPI and cards come from one address, alerts@hdfcbank.bank.in; statements come separately as PDFs.

### Cited Findings
- [C] One author counted 1,319 HDFC alerts in their own Gmail, covering UPI debits and credits of any amount — [budgetify notes](https://github.com/Yolo-cell-hash/budgetify-email-engine/blob/HEAD/notes/email-alert-formats.md)
- [C] Alerts: alerts@hdfcbank.bank.in (older: alerts@hdfcbank.net), including credit card and RuPay-card UPI — [finos notes](https://github.com/DroidNinja/finos-public/blob/HEAD/docs/ctx/email.md)
- [C] UPI subject contains "You have done a UPI txn" after an emoji; match the text, not the start — [hisaab](https://github.com/PriyanshGupta/hisaab/blob/HEAD/src/hisaab/parsing/seed/README.md)
- [C] Card statement: Emailstatements.cards@hdfcbank.bank.in, monthly, subject "Your HDFC Bank - <Card> HDFC Bank Credit Card Statement - December-2026"; PDF attached, no amounts in the body — [ledgerline](https://github.com/iayusshh/ledgerline/blob/HEAD/docs/research-v2.md). Older `.net` addresses also need allowing — [CardKeep](https://github.com/santdas36/CardKeep/blob/HEAD/app/src/main/java/app/cardkeep/domain/Issuers.kt)
- [C/S] Card PDF password conflicts: name + DDMM ([prosper-mint](https://github.com/yashash-pugalia/prosper-mint/blob/HEAD/src/lib/institutions.ts)) or name + last 4 card digits ([ClearTax](https://cleartax.in/s/hdfc-bank-statement-password))
- Marketing uses other subdomains, e.g. information@mailers.hdfcbank.bank.in; exclude them — [LifeOs-Inbox](https://github.com/Srimi1/LifeOs-Inbox/blob/HEAD/eval/run.ts)

### Inferences
- Ask the user for each PDF password once, following the hint in the email; do not hard-code a formula.

### Gaps
- No HDFC page listing its official sender addresses was found.
