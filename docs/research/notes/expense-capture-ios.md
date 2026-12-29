# Automatic expense capture on iOS in India (state as of 29 December 2026)

**Scope note.** The developer ruled out iOS Shortcuts (set-up must be seamless), wants Account Aggregator (AA) first and email as fallback, and will have a server. These notes concentrate on what bank emails contain, whether the UPI app can be identified, statements, de-duplication, and iOS limits. AA itself and the email backend (forwarding, Gmail verification) belong to other researchers.

**Evidence labels.** [P] primary (Apple, RBI, Google, bank). [C] public parser source code: sample wording the author says is synthetic or observed, so good evidence that an email type exists, weak evidence that every customer gets it. [S] press, blog, or a page seen only through a search summary. Nothing was tested on a device or inbox.

## 1. Ranked capture routes

### Takeaway
With Shortcuts excluded, the only seamless routes are AA and bank alert email. Email's legal footing improves sharply on 1 January 2027. Statements reconcile; quick manual entry covers cash and misses.

### Cited Findings
- Ratings are my judgement; evidence is in the sections named.

| Rank | Route | User set-up | Latency | Coverage | Shows UPI app? | Privacy | App Store | Effort |
|---|---|---|---|---|---|---|---|---|
| – | Account Aggregator (developer's first choice) | Consent once per bank | See AA notes | Bank accounts | Only through narration text | Regulated consent | See AA notes | See AA notes |
| 1 | Bank/card alert email (s.2, 3) | Connect or forward mailbox once; email registered at each bank | Bank send time + polling | Cards strong today; bank-account UPI uneven today, mandatory from 1 Jan 2027 | Rarely | Server sees bank mail | Fine | Medium: per-bank templates, ongoing upkeep |
| 2 | Statement PDFs by email or upload (s.5) | Password per issuer | Monthly | Most complete | Partly; UPI-app statements: yes | Server or device | Fine | Medium to high |
| 3 | Screenshot/share sheet with OCR (s.9) | None | One gesture | Any app with a success screen | Yes, usually visible | On device | Fine | Low to medium |
| 4 | Manual entry: widget, Siri, Action button (s.9) | None | Seconds | Everything incl. cash | User picks | On device | Fine | Low |
| 5 | Apple Pay Wallet trigger (s.8) | Needs Shortcuts | Near-instant | Axis Visa/Mastercard credit cards at launch | n/a | On device | Fine | Low; excluded by the no-Shortcuts rule |
| 6 | BBPS bill fetch (s.8) | Link card | Monthly | Bill total only | No | Partner sees data | Fine | High |
| ✗ | FinanceKit, SMS filter, direct SMS or notification reading, UPI history API (s.7, 8) | | | Not possible in India / on iOS | | | | |

### Inferences
- Email and AA complement each other: email gives near-real-time card spends and merchant names; AA gives account completeness.

### Gaps
- No published capture-rate figures for any route.

## 2. The RBI rule that changes email and SMS on 1 January 2027

### Takeaway
From 1 January 2027 banks must email an alert for every electronic transaction, of any value, if they hold an email address. SMS becomes optional at ₹500 or less. This is the strongest argument for email over SMS.

### Cited Findings
- [P] Commercial Banks – Responsible Business Conduct, Third Amendment Directions, 2026 (24 June 2026), for transactions "on or after January 1, 2027":
  - 76D: SMS mandatory above ₹500; up to ₹500 by bank policy, free of charge.
  - 76E: "A bank shall send email alerts for all EBTs, wherever email address is provided by the customer."
  - 76F: alerts "shall contain relevant details … such as account / card number, amount, date, time, transaction channel, beneficiary / point of transaction, etc." Push is additional only.
  - 76C: banks must verify the customer's mobile number and email; ATM cash withdrawals are carved out of that contact-details paragraph.
  — [RBI notification 13543](https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=13543)
- [S] A compliance vendor reads ATM withdrawals as outside the alerting requirement — [Fyno](https://www.fyno.io/blog/rbi-transaction-alert-rules-2027/)
- [S] Announced SMS cut-offs, with email continuing for all amounts:

| Bank | From | SMS stops for | Source |
|---|---|---|---|
| HDFC | 1 Jan 2027 | UPI of ₹500 or less | [Outlook Money](https://www.outlookmoney.com/banking/bank-sms-alerts-to-change-from-january-2027-what-customers-need-to-know) |
| ICICI | 7 Jan 2027 | All electronic transactions of ₹500 or less | same |
| Axis | 15 Jan 2027 | Electronic transactions of ₹500 or less | [Upstox (Hindi)](https://upstox.com/hindi/news/personal-finance/latest-updates/axis-bank-to-stop-sms-alerts-for-transactions-up-to-rs-500-from-january-15-2027/article-205170/), [customer notice on DesiDime](https://www.desidime.com/discussions/effective-15-01-27-sms-alerts-for-2210774?post_id=11706046) (search summary) |
| Canara | 1 Jan 2027 | Debits up to ₹200, credits up to ₹500 | [Gizbot](https://www.gizbot.com/news/hdfc-icici-canara-bank-stop-sms-alerts-upi-payments-rs-500-january-2027-130341.html) |

- [S] Kotak says real-time app notifications will continue for all amounts — [NewsBytes](https://www.newsbytesapp.com/news/business/kotak-mahindra-bank-assures-transaction-alerts-for-all-amounts/story) (search summary). SBI's own date and threshold were not found.

### Inferences
- 76F requires the channel (UPI, card) and beneficiary, not the name of the UPI app and not a reference number.
- The directions cited cover commercial banks. SBI Card and OneCard are issued through non-bank companies, so check which RBI directions bind them.
- "Required" is not "working": expect uneven roll-out in early 2027.

### Gaps
- Whether UPI Lite payments must be emailed is not established. Splitkaro says they get no SMS of their own — [Splitkaro](https://www.splitkaro.com/upi-expense-tracker).

## 3. Bank alert emails: who sends what

### Takeaway
Card-spend emails are well evidenced for all six large banks. UPI debits from bank accounts are well evidenced only for HDFC; Kotak's sample covers payments made in the Kotak811 app; SBI savings, Axis savings and IDFC First UPI emails are unproven before the 2027 rule.

### Cited Findings
- Main source: `bank-email-parser` (18 banks) and the sender list in its sister project — [parsers](https://github.com/akhilnarang/bank-email-parser), [sender list, seed.py](https://github.com/akhilnarang/financial-dashboard/blob/master/scripts/seed.py). "–" means no template in that library, not proof that no email exists.

| Bank | UPI debit (account) | Card spend | NEFT/IMPS/RTGS | Credits | Reversal/refund | Transaction sender(s) |
|---|---|---|---|---|---|---|
| HDFC | Yes, plus RuPay credit card UPI | Credit and debit card | Yes | UPI, NEFT, fund transfer | Card | alerts@hdfcbank.bank.in |
| ICICI | Only a generic account debit/credit alert with narration | Credit card | Yes, and net banking | Generic account alert | Card | credit_cards@icicibank.com, credit_cards@icici.bank.in, customernotification@icici.bank.in |
| SBI / SBI Card | – | SBI Card (INR, foreign, e-mandate, declined); SBI debit card | – | NEFT credit | – | onlinesbicard@sbicard.com |
| Axis | – | Credit card | NEFT is a stub "awaiting sample email" | – | Card | alerts@axis.bank.in |
| Kotak | Yes, wording "through the Kotak811 App" | Credit and debit card | NACH debit | UPI, IMPS, NEFT | Card, UPI | BankAlerts@kotak.com, no-reply@kotak.com, nach.alerts@kotak.bank.in |
| IDFC First | – | Credit card | RTGS/NEFT/IMPS with new balance | Same | Card | transaction.alerts@idfcfirstbank.com, noreply@idfcfirstbank.com |
| IndusInd | Yes, account alert carries a UPI narration | Credit and debit card | NEFT | Yes | – | transactionalert@indusind.com |

- Also covered by the library: AU, Bank of Baroda, Bank of Maharashtra, Equitas, HSBC, Jupiter, OneCard, Slice, Union Bank, Yes Bank, Revolut.
- [S] Independent support for the SBI gap: one developer reports "SBI savings and debit alerts do not appear to arrive by email" — [personal-finance-tracker](https://github.com/ashwin-portfolio/personal-finance-tracker). A set-up guide lists SBI as email statements only, with a ₹5,000 default alert threshold — [HelloNumero](https://hellonumero.com/bank-email-alerts/india).

**Fields per template** [C, same library]

| Email | Amount | Last digits | Payee/merchant | UPI ID | Reference | Date / time | Balance |
|---|---|---|---|---|---|---|---|
| HDFC UPI debit | ✓ | account 4 | ✓ | ✓ payee | ✓ UPI ref | date | no |
| HDFC UPI credit | ✓ | ✓ | ✓ sender | ✓ sender | ✓ | date | no |
| HDFC card spend | ✓ | ✓ | ✓ | no | authorisation code in 2026 wording | both | no |
| HDFC RuPay card UPI | ✓ | card 4 | sometimes | ✓ payee | ✓ | date | no |
| HDFC NEFT debit | ✓ | ✓ | payee nickname | no | none | none | no |
| ICICI credit card | ✓ + currency | ✓ | ✓ "Info:" | no | none | both | available limit |
| ICICI account alert | ✓ | ✓ | narration text | maybe in narration | maybe in narration | date | no |
| SBI Card spend | ✓ | ✓ | ✓ | no | none | date | no |
| SBI debit card | ✓ | ✓ | ✓ | no | ✓ | both | no |
| Axis credit card | ✓ | ✓ | ✓ | no | none | both | available limit |
| Kotak811 UPI | ✓ | none | ✓ | ✓ | ✓ | date | no |
| IDFC First card | ✓ + currency | ✓ | ✓ | no | none | date, sometimes time | available limit |
| IDFC First account | ✓ | ✓ | ✓ | no | ✓ | both | ✓ |
| IndusInd account (UPI) | ✓ | ✓ | first 4 letters of name | last 15 characters | ✓ | none in template | in one of two layouts |

- HDFC UPI wording: "Rs.50000.00 is debited from your account ending 7703 towards VPA … (…) on 08-05-26"; older and newer variants coexist — [hdfc.py](https://github.com/akhilnarang/bank-email-parser/blob/master/bank_email_parser/parsers/hdfc.py). A second project shows the same sender and layout, subject "You have done a UPI txn. Check details!" — [L-Edgar #180](https://github.com/issaczerubbabela/L-Edgar/issues/180)

**Must the user switch alerts on, and are there minimum amounts?**

| Bank | Set-up | Minimum |
|---|---|---|
| HDFC | InstaAlerts, self-serve in NetBanking/app; email free. UPI emails have continued for all amounts since 2024 ([Business Standard](https://www.business-standard.com/amp/finance/personal-finance/hdfc-bank-to-stop-sms-alerts-for-upi-payments-up-to-rs-100-check-details-124052901252_1.html)) | An old bank page offers thresholds from ₹5,000 for optional debit/credit alerts ([HDFC](https://v.hdfcbank.com/htdocs/mobile/instaAlert.htm)) |
| ICICI | Service request, about 3 working days | ₹5,000 threshold-type alerts mentioned |
| SBI | YONO; mainly SMS | ₹5,000 default, can be lowered |
| Axis | Self-serve | Bank says channel alerts are sent "irrespective of the value" ([Axis SMS terms](https://www.axis.bank.in/bank-smart/sms-banking/terms-and-conditions), search summary) |
| Kotak | Self-serve; email offered as free alternative to paid SMS | Not found |
| IDFC First | Self-serve in communication preferences | Not found |
| IndusInd | IndusAlerts, free email | Not found |

  Where no link is given, source is [HelloNumero](https://hellonumero.com/bank-email-alerts/india) [S], a third-party guide; it predates the effect of the 2027 rule.

- [P] Banks had to move to `.bank.in` domains by 31 Oct 2025 — [RBI circular](https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=12837). Email senders are still mixed (`kotak.com`, `idfcfirstbank.com`, `sbicard.com` in the list above).
- Parsing lessons:
  - Templates guessed from SMS wording failed; real samples are needed. Gmail returned UTF-8 while headers named another charset, which lost account numbers — [PennyWise PR #1839](https://github.com/sarim2000/pennywiseai-tracker/pull/1839)
  - Axis spend and reversal emails share one layout; only a "Transaction Status: REVERSED" field differs — [axis.py](https://github.com/akhilnarang/bank-email-parser/blob/master/bank_email_parser/parsers/axis.py)
  - Drop OTPs, declined payments, mandates set up, bill reminders and promotions before parsing — [Expense-Manager](https://github.com/medhruv7/Expense-Manager)

### Inferences
- Match senders by a per-bank allow-list of old and new domains, and verify DKIM/SPF, since spoofed bank mail is common.
- Onboarding needs a per-bank checklist: register email, switch on email alerts, set the threshold to the lowest value, then confirm that one real alert arrived.
- Use fixed rules per template, a model as fallback, and a review queue. Never drop an unparsed bank email silently.

### Gaps
- No real sample seen of a UPI debit email from SBI, Axis, IDFC First or (explicitly) ICICI. The developer's own inbox can settle this quickly for the banks they use.
- ATM withdrawal emails: one project mentions an HDFC debit-card ATM variant ([source](https://github.com/ashwin-portfolio/personal-finance-tracker)); other banks unknown.
- Delivery delay per bank was not found.

## 4. Can the paying UPI app be identified?

### Takeaway
Not reliably from bank emails. The UPI ID shown on a debit is the payee's. Some narrations carry a default remark or ID prefix that hints at the app; only the UPI app's own statement gives certainty.

### Cited Findings
- HDFC, Kotak and IndusInd debit emails show the payee's UPI ID; no template in the library has a payer-UPI-ID field — [bank-email-parser](https://github.com/akhilnarang/bank-email-parser)
- Exceptions that name an app: IDFC First card emails can read "at SAMPLE MERCHANT via Google Pay on 15-JAN-26" — [idfc.py](https://github.com/akhilnarang/bank-email-parser/blob/master/bank_email_parser/parsers/idfc.py); Kotak emails say "through the Kotak811 App".
- Statement narration samples from [upi-lab](https://github.com/debojitsaha/upi-lab) (12 banks, public samples):

| Bank | Layout | Parser's confidence |
|---|---|---|
| HDFC | `UPI-NAME-VPA-IFSC-RRN-NOTE` e.g. note "PAYMENT FROM PHONE" | High |
| ICICI | `UPI/NAME/VPA/NOTE/BANK/RRN/…` or `UPI/RRN/NOTE/VPA/…/YBL0a1b…` | High / medium |
| SBI | `TO TRANSFER-UPI/DR/RRN/NAME/BANKCODE/VPA/NOTE--` | Medium |
| Axis | `UPI/P2M or P2A/RRN/NAME/…` | High |
| Kotak | `UPI/NAME/RRN/NOTE` e.g. note "Payment from Ph" | High |
| IDFC First, PNB, Federal, IndusInd | few samples | Low |

- [S] Remarks such as "SENT USING PAYTM U" and "PAY BY WHATSAPP" were reported in user-uploaded HDFC statements (search summary; not linked because they are private people's statements).
- Handles by app: Google Pay @okhdfcbank, @okaxis, @oksbi, @okicici; PhonePe @ybl, @axl, @ibl — [Angel One, NPCI data of Oct 2022](https://www.angelone.in/list-of-upi-ids-for-ipo). Paytm @pthdfc, @ptsbi, @ptyes, @paytm; CRED @yescred — [Wikipedia](https://en.wikipedia.org/wiki/List_of_UPI_Apps). CRED @axisb — [NPCI list](https://npci.org.in/what-we-do/upi/3rd-party-apps) (search summary; page has moved).
- UPI-app statements contain only that app's payments: Google Pay "Get Statement" PDF — [Google Pay Help](https://support.google.com/pay/india/answer/7430307?hl=en); PhonePe "Download Statement" — [PhonePe](https://cms.phonepe.com/en/myhelp/bank-accounts-bhim-upi-debitcredit-cards/transaction-statement/how-do-i-get-statement-my-payments-phonepe) (search summary); Paytm PDF/Excel — [Paytm](https://paytm.com/blog/payments/paytm-expands-upi-statement-downloads-with-excel-format-for-easy-tax-filing-and-expense-tracking). PennyWise on iOS already imports Google Pay and PhonePe PDFs — [App Store](https://apps.apple.com/app/id6793073167)
- NPCI's MyUPI (launched Sept 2026) shows a user's UPI payments across apps and banks, inside supported apps such as PhonePe, Paytm and BHIM. No export or API is mentioned — [Marketcalls, 16 Dec 2026](https://www.marketcalls.in/fintech/myupi-supported-upi-apps.html)
- No public API for a consumer's UPI history was found. A 2017 NPCI circular requires NPCI and sponsor-bank permission before a UPI app shares individual transaction data with third parties — [circular 15B](https://www.npci.org.in/PDF/npci/upi/circular/2017/UPI%20Circular%2015B_single%20PSP%20Model_SDK%20approach%2015%20Sept.pdf) (search summary)

### Inferences
- Never infer the payer's app from the payee's handle: paying a shop's @ybl QR from Google Pay still shows @ybl.
- For CREDITS the visible UPI ID is the sender's, so the handle does suggest the sender's app.
- "Payment from Ph…" is probably PhonePe's truncated default remark, and an ID starting "YBL" probably points to PhonePe's Yes Bank route. Both are clues, not proof: the user can overwrite the remark, and one search summary read "PAYMENT FROM PHONE" as generic.
- Suggested confidence ladder: (1) RRN found in an app's own statement = certain; (2) email names the app = high; (3) remark or ID prefix = likely; (4) user rule, e.g. "this account is only used in CRED" = user-set; (5) otherwise show "UPI" and allow a one-tap tag.

### Gaps
- No verified table of default remarks or transaction-ID prefixes per app. Build it from the developer's own statements.
- Whether AA data returns the same narration text is for the AA notes.

## 5. Monthly statement PDFs for reconciliation

### Takeaway
Statements are the best completeness check and are already emailed as password-protected PDFs. Open-source parsers prove it works for all major Indian card issuers.

### Cited Findings
- `cc-parser` handles card statements from ICICI, HDFC, SBI, IDFC, IndusInd, HSBC, Axis, Jupiter, Slice, BOB, OneCard, Yes Bank, Equitas — [cc-parser](https://github.com/akhilnarang/cc-parser). [StmtForge](https://pypi.org/project/stmtforge/0.1.0/) covers SBI Card, Axis, Kotak, IDFC First among others (search summary).
- Working reconciliation design: match on (date ±1 day, amount, direction); label rows matched, missing or extra; auto-import missing ones; fill blank merchants from the statement; try stored passwords and queue the file if none works — [financial-dashboard docs](https://github.com/akhilnarang/financial-dashboard/blob/master/docs/statements.md)
- Statement senders [C, seed.py]: HDFC Emailstatements.cards@hdfcbank.net and hdfcbanksmartstatement@hdfcbank.bank.in; ICICI estatement@icici.bank.in and credit_cards@icici.bank.in; Axis cc.statements@axis.bank.in; SBI Card Statements@sbicard.com; Kotak BankStatements@kotak.bank.in; IDFC First statement@idfcfirst.bank.in; IndusInd creditcard.estatements@indusind.com — [seed.py](https://github.com/akhilnarang/financial-dashboard/blob/master/scripts/seed.py)
- Passwords: third-party guides conflict for almost every bank (name + DDMM, name + last 4 card digits, date of birth, customer ID) — e.g. [ClearTax HDFC](https://cleartax.in/s/hdfc-bank-statement-password), [ClearTax SBI](https://cleartax.in/s/sbi-statement-password), [Adobe](https://www.adobe.com/in/acrobat/roc/blog/credit-card-statement-password-guide.html) (search summaries)

### Inferences
- Do not hard-code password formulas. Read the hint in the statement email, ask the user once, and store it encrypted. Passwords often embed birth date or customer ID, so treat them as sensitive.
- Preferable: unlock the PDF on the iPhone and send only parsed rows to the server.
- Treat the statement as final for card amounts, especially foreign-currency spends where the alert shows the original currency.

### Gaps
- No accuracy figures for these parsers; bank-account (not card) statement parsing is less proven.

## 6. De-duplication, transfers and card bills

### Takeaway
Store raw messages separately from transactions, match on bank reference first, and classify card bills and own-account transfers as transfers, not spending.

### Cited Findings
- Four-level matching: exact reference, tight time window, weighted similarity, then a model for unclear cases; alerts from the same channel are not merged — [gmail-txn-parser](https://github.com/akki251/gmail-txn-parser)
- PennyWise books an email and SMS once using a ±15 minute window, or a matching reference up to a day apart — [PR #1839](https://github.com/sarim2000/pennywiseai-tracker/pull/1839)
- Same amount, day and merchant goes to a review queue; neither row is deleted. Emails with no reference use the Gmail message ID — [personal-finance-tracker](https://github.com/ashwin-portfolio/personal-finance-tracker)
- Card bills paid through CRED etc. are excluded from spending. Self-transfer = debit from one own account matched by a credit to another within 30 minutes, or the user's own name as payee. Refunds reduce the original category; loan EMIs count once — [Expense-Manager](https://github.com/medhruv7/Expense-Manager)
- "Payment received" emails exist for ICICI, Kotak, IDFC First and IndusInd cards, and SBI Card via BillDesk — [bank-email-parser](https://github.com/akhilnarang/bank-email-parser). CRED confirms from from@cred.club with "amount paid" and a UTR — [personal-finance-tracker](https://github.com/ashwin-portfolio/personal-finance-tracker)
- A failed UPI payment may be debited and then refunded — [Google Pay Help](https://support.google.com/pay/india/answer/7296045?hl=en)

### Inferences
- Model: one `transaction`, many `evidence` rows (email, AA, statement, manual). Rule order:

| Situation | Rule |
|---|---|
| Same UPI ref/RRN/UTR | Merge automatically |
| Different references | Never merge automatically |
| No reference; same account digits, amount, direction, within 15 minutes | Merge across different sources only |
| Statement row vs alert | Amount + direction, date ±1 day; allow more for foreign or late-posted spends |
| Bank debit + "payment received" on own card, same amount within about 3 days | Transfer: card bill |
| Debit and credit in two own accounts | Transfer |
| Reversal/refund | Link to the original; net it off |
| RuPay credit card on UPI | Card spend with channel UPI, not a bank debit |
| ATM withdrawal | Transfer to a "cash" wallet; cash spends entered by hand |
| Wallet or UPI Lite top-up | Transfer; later small spends may be invisible |

- When only one leg is seen (card not connected), ask the user instead of guessing.

### Gaps
- No published error rates for these windows; tune on real data.

## 7. What iOS does not allow for SMS and notifications

### Takeaway
No iOS app can read SMS or other apps' notifications. The SMS filter extension cannot be used to collect transactions. Nothing found in iOS 26 or 27 changes this for apps.

### Cited Findings
- [P] The message filter sees only SMS/MMS from unknown senders; it "can't access the network directly" and "can't write data to containers shared with the containing app"; the system itself relays any server query — [Apple IdentityLookup](https://developer.apple.com/documentation/identitylookup/sms-and-mms-message-filtering)
- [P] Guideline 2.5.12: SMS-blocking data may not be used "for any purpose not directly related to operating or improving your app or extension"; 2.5.1: use frameworks for their intended purposes — [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [S] A developer who assessed the filter route rejected it: its only exit is forwarding raw SMS to a server, with rejection risk — [DEV post, Nov 2026](https://dev.to/mohamedgado/reading-bank-notifications-to-log-expenses-automatically-on-android-and-ios-3k7o)
- [S] There is no SMS permission on iOS — [TLDR Money](https://tldrmoney.in/blog/can-iphone-apps-read-sms); Indian trackers say the same — [Splitkaro](https://www.splitkaro.com/upi-expense-tracker)

**Shortcuts (ruled out; for completeness).** On iOS 26 and 27 a user-made automation can pass matching SMS text to an app without confirmation, even when locked. iOS 27 added a trigger for other apps' notifications ([Apple](https://support.apple.com/en-us/149045)) and lets developers share ready-made automations, but these arrive switched off and the user must enable them ([MacStories](https://www.macstories.net/stories/ios-and-ipados-27-review/13/)). It matches message text, not sender IDs such as VM-HDFCBK ([Fwrd](https://www.fwrdsms.com/blog/iphone-shortcuts-message-automation)). Indian apps including PennyWise, iLekka, Finma and SpendSense Pro use it. It cannot be installed silently, so it fails the "seamless" test, but could be an optional extra for power users.

### Inferences
- An SMS filter server would receive personal texts and OTPs from every unknown sender: unacceptable on privacy grounds as well.

### Gaps
- No published App Review ruling on this exact misuse was found.

## 8. Other routes checked: Apple Pay, FinanceKit, card bill fetch, CRED

### Takeaway
None is a primary source for this app today.

### Cited Findings
- [S] Apple Pay launched in India on 29 Sept 2026 with Axis Bank Visa/Mastercard credit cards; HDFC Bank, ICICI Bank and SBI Card absent, no RuPay, no UPI — [TechCrunch](https://techcrunch.com/2026/09/29/apple-pay-set-to-launch-in-india-with-axis-bank-today-sources-say/)
- [P] FinanceKit: US and UK only, app distributed there, organisation-level developer account and managed entitlement — [Apple](https://developer.apple.com/financekit/), [docs](https://developer.apple.com/documentation/financekit)
- [S] BBPS bill fetch returns outstanding amount, due date and a reference, not spends — [Razorpay](https://razorpay.com/blog/bbps-payment-gateway-integration-for-government-bodies-utilities-in-india-a-complete-guide-2026/); minimum due "only when sent by the biller" — [Razorpay docs](https://razorpay.com/docs/payments/agentic-commerce-engine/bill-payments.md)
- [S] CRED: a user report says bill data has come from BBPS since July 2024, separately from optional email access that reads statement PDFs — [Reddit mirror](https://pol1.lr.ggtyler.dev/r/CreditCardsIndia/comments/1k2qyva/how_does_cred_get_access_to_statement_amount); opt-in Gmail access dates from at least 2018 — [YourStory](https://yourstory.com/2018/12/app-friday-kunal-shah-cred)

### Inferences
- CRED's reported model (bill fetch for dues, email for spends) supports the email-plus-statement plan here.

### Gaps
- CRED's own current wording and any use of credit bureau data were not verified. Later Apple Pay issuers (Oct to Dec 2026) not confirmed.

## 9. Fast manual fallback

### Takeaway
Needed for cash, UPI Lite and unparsed alerts. A shared payment screenshot is the best fallback, because it usually shows the UPI app.

### Cited Findings
- [P] Since June 2026 Apple's on-device models accept images and can call Vision's `OCRTool`; prompts need retesting after OS updates — [Apple](https://developer.apple.com/documentation/updates/foundationmodels)
- [P] June 2026 App Intents updates let widgets run App Shortcuts and custom shortcuts — [Apple](https://developer.apple.com/documentation/updates/appintents)
- [S] BillShot (India) extracts details from shared UPI screenshots — [App Store](https://apps.apple.com/in/app/billshot-upi-expense-tracker/id6763832482)

### Inferences
- One "Add expense" App Intent can serve Siri, a widget, Control Center and the Action button with no user-built automation. A share-sheet extension handles screenshots.

### Gaps
- Control Center and Action button details rest on general platform knowledge, not a source fetched here.

## 10. Brief: Gmail access and App Store rules

### Takeaway
Personal use of Gmail is now easy; public use through a server triggers a yearly paid security review. Finance apps from individual developers are common but not guaranteed.

### Cited Findings
- [P] Google "Personal mode": creator's account only; no verification, no user cap, no 7-day expiry; cannot be converted later — [Google](https://support.google.com/cloud/answer/15549945). "Testing" status: 100 test users, 7-day expiry — [same](https://support.google.com/cloud/answer/15549945)
- [P] Storing or transmitting restricted-scope data on servers requires a security assessment at least every 12 months — [Google](https://developers.google.com/identity/protocols/oauth2/production-readiness/restricted-scope-verification). [S] Listed lab prices on 13 Dec 2026: $675 to $3,000 (level AL1), $3,000 to $9,000 (AL2) — [Stingrai](https://www.stingrai.io/blog/google-casa-assessment-2026)
- [P] Guideline 5.1.1(ix): apps in highly regulated fields such as financial services "should be submitted by a legal entity"; 3.2.1(viii): money management apps "should be submitted by the financial institution performing such services" — [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- Counter-example: iLekka, listed under what appears to be an individual's name — [App Store](https://apps.apple.com/app/id6766097186)

### Inferences
- The planned server means the public app cannot rely on a "device-only" argument with Google; a forwarding address avoids Gmail scopes. Details belong to the backend notes.

### Gaps
- No published App Review outcome specific to email-reading expense trackers was found.
