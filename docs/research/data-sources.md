# Let email feed the whole app

Email can be the single feed for your first version, and it covers more than spending. One Gmail filter forwards bank alerts, monthly statements, investment statements and the car policy to a private address that belongs to the app. **Emails supply the facts (a payment, units held, a deposit's rate and date), and your own code calculates today's value** from public prices or an interest formula. The timing helps: **from 1 January 2027 RBI requires banks to email an alert for every electronic transaction** when they hold your email address. **Email alone does not cover everything.** It misses EPF, your PPF balance, US stock holdings, loan principal, Wise balances, land and older history, and each needs one small manual step before the app calculates forward. INDmoney is the later upgrade for US stocks. The Account Aggregator comes after that, because only entities registered with a financial regulator may receive its data. Your stack works and costs about $18 a month, provided the database is created in Mumbai on day one. Nothing here was built or tested; this is a reading of public documents as of 29 December 2026.

**First version.** HDFC Bank, ICICI Bank, a Wise account and HDFC credit cards. Your financial data reaches no cloud AI at any point. The full rule list is in [dos-and-donts.md](../dos-and-donts.md); this report explains the reasoning behind it.

**How to read the claims.** Linked statements come from the source shown. "Vendor" marks a company's own estimate. "Search summary" means the page itself was not opened. "Unverified" means no proof was found, not that the thing does not exist. "Design" and "my view" mark reasoning rather than a sourced fact.

## Seven things email misses, and the smallest fix for each

| What email misses | Smallest manual step | After that |
|---|---|---|
| **EPF** (no email found) | Type the passbook balance and monthly contribution once | The app adds contributions and interest; correct it when yearly interest is credited |
| **PPF balance** (only deposits show, as bank debits) | Type the opening balance once | Later deposits come from bank alerts; interest is calculated |
| **US stock holdings** (no such email proven) | Type ticker, quantity and average price, then update after each trade | Prices and the exchange rate update the value. INDmoney is the later upgrade |
| **Loan principal** (only the EMI shows) | Import one repayment schedule per loan | The app reduces the balance each month; re-import if the rate changes |
| **Wise balances** | Import one CSV file from Wise | Alerts move the balance; import again now and then |
| **Land** | Type the purchase cost and, if you want one, an estimate | Cost stays fixed; refresh the estimate about once a year |
| **Older history** (forwarding starts the day you set it up) | Forward old statement emails to the private address, or import the files | Alerts and new statements continue from there |

Two smaller gaps remain. Cash needs a quick add. ICICI fixed deposits may need their amount, rate and dates typed once.

EPF is the weakest item. The channels found are SMS, missed call, [WhatsApp](https://www.businesstoday.in/personal-finance/story/epfo-makes-checking-your-pf-balance-and-latest-5-transactions-easier-just-send-h-to-this-whatsapp-number-571606-2026-12-07) and the EPFO portal, not email. EPFO also [warns against third-party companies](https://pib.gov.in/PressReleasePage.aspx?PRID=2136592), so skip vendors that log in with your UAN and OTP. For US stocks, INDmoney's terms allow confirmations ["through the Platform, by e-mail or by any other electronic means"](https://www.indmoney.com/page/customer-account-terms), so email is possible but not promised.

## Where every item comes from

| Item | By email now | What email misses | How automatic | How fresh | Later upgrade | App Store version |
|---|---|---|---|---|---|---|
| Bank accounts: HDFC, ICICI | Alert per movement; monthly statement for the exact balance | Alerts carry no balance, so it is an estimate between statements | High | Alert time; exact monthly | Account Aggregator | Same as now |
| Bank account: Wise | Money in and out; card and balance alerts if switched on | Balance per currency, conversions, past activity | Medium | Alert time; exact at each file import | None dependable found | Same as now |
| Credit cards: HDFC | Spend alerts; monthly statement PDF | Little | High | Alert time | None: cards are not on the aggregator | Same as now |
| Every expense, including UPI | Alerts, corrected by statements | Cash, possibly UPI Lite, and ICICI UPI paid from other apps | High for HDFC, partial for ICICI | Alert time; misses added monthly | Account Aggregator | Same as now |
| Which UPI app was used | Named in ICICI's iMobile emails; otherwise only clues | Usually not stated | Low | With the expense | Import the UPI app's own statement | Same as now |
| Indian stocks | Depository statement (eCAS); contract note per trade | Average cost, unless built from contract notes | High | eCAS monthly if you traded, else half-yearly; trades within 24 hours | INDmoney | Same, but prices need a licence |
| US stocks | **Nothing proven** | Treat holdings as not available | Manual | After each trade you enter | INDmoney | Same, but prices need a licence |
| Mutual funds | eCAS; one detailed fund statement (CAS) for history | Purchases since the last statement | High | Units with each statement; price daily | INDmoney | Same, once price use is cleared |
| NPS | eCAS, after a one-time opt-in | Contributions since the last statement | High after opt-in | Units with eCAS; price daily | Account Aggregator | Same as now |
| PPF | Deposits, seen as bank debits | Balance and credited interest | Calculated | Daily | INDmoney, if linked | Same as now |
| EPF | **Nothing found** | Everything | Calculated from a typed balance | As of the last passbook | INDmoney, if linked | Same as now |
| Fixed deposits | HDFC deposit advice, requested once per deposit | ICICI deposit terms | Calculated | Daily | Aggregator, or eCAS if it adds deposits | Same as now |
| Land | **Nothing** | Everything | Manual | Date you typed it | None found | Same as now |
| Cars | Insured value in the policy PDF | Resale value | High | Yearly, glided monthly | Aggregator insurance data | Same as now |
| Loans | EMI, seen as a bank debit | Outstanding principal | Calculated from one schedule | Monthly | Credit report as a check | Same as now |
| Card dues | Monthly statement PDF, plus later alerts | The email body has no amounts, so the PDF must be read | High | Exact monthly, estimate since | None | Same as now |

"What email misses" is also the main limitation of each route. The evidence for these emails is uneven. HDFC's are well documented, while several others rest on a few developers' published notes. A search of your own inbox will settle most rows, so it is the first test in the build plan.

**Three requests, made once, raise coverage.** Ask HDFC for the [emailed advice on each fixed deposit](https://www.hdfc.bank.in/fixed-deposit/services/issuance-of-fd-and-rd-advice), which states amount, rate, maturity value and date. Opt in to [NPS inside the depository statement](https://www.npscra.proteantech.in/download/Circular-Inclusion%20of%20NPS%20SoT%20in%20CAS.pdf); one source says only [NSDL's version, not CDSL's, carries it](https://github.com/CASParser/agent-toolkit/blob/HEAD/skills/casparser/references/cas-types.md). Request one [detailed fund CAS](https://casparser.in/docs/guides/cas-generator.md) for full mutual fund history.

## Emails bring the facts, the code does the arithmetic

A value on your page has two parts. One changes rarely and arrives by email. The other changes daily and is public.

| Fact from email or typed once | Public input | What you see |
|---|---|---|
| Fund units | [AMFI's daily price file](https://www.amfiindia.com/spages/NAVAll.txt) | Fund value today |
| Shares held | Daily share price (source still to choose) | Stock value today |
| NPS units per scheme | [NPS Trust's daily price file](https://npstrust.org.in/nav-report-excel) | NPS value today |
| PPF balance, deposits and dates | Government rate, now [7.1%](https://www.businesstoday.in/personal-finance/story/small-savings-scheme-interest-rates-unchanged-for-q3-fy27-check-ppf-scss-ssy-rates-558892-2026-09-30) | Balance plus interest earned so far |
| EPF balance and contributions | Declared rate, latest [8.25% for 2025-26](https://www.businesstoday.in/personal-finance/news/story/first-time-ever-by-july-15-epfo-credits-8-25-interest-to-34-crore-accounts-ahead-of-schedule-543335-2026-07-16) | Balance plus interest earned so far |
| Deposit amount, rate, dates | None | Accrued value today |
| Insured value of the car | Standard yearly reduction | Estimated car value |
| Last statement balance and later alerts | None | Estimated bank balance |

**PPF** interest each month is based on the [lowest balance between the close of the 5th and the month's end](https://taxguru.in/income-tax/public-provident-fund-scheme-2019.html), credited yearly. A deposit on or before the 5th therefore counts for that month. The rate for January 2027 had not been announced in anything found.

**Fixed deposits** use compound interest. HDFC, for example, [compounds quarterly above six months](https://hdfcbank.com/personal/save/deposits/fixed-deposit-interest-rate). Other banks vary, so adjust the formula to match the maturity amount printed on the advice.

**Share prices are a loose end.** For your own use, [EODHD](https://eodhd.com/financial-apis/commercial-vs-personal-license-use) sells personal plans with end-of-day prices and [Twelve Data](https://twelvedata.com/pricing) has a free personal tier. The notes did not confirm which covers Indian shares. Until you choose one, show the value printed in the last eCAS with its date.

**Dollars.** Store quantity and dollar price, and convert only when displaying. Twelve Data's free tier includes real-time exchange rates for personal use. [Frankfurter](https://frankfurter.dev/) is free and allows commercial use, but publishes reference rates rather than live ones, so label the rate with its time. Keep a past foreign expense at the rupee amount you actually paid.

## One Gmail filter carries everything

**You do not hand over your inbox.** A Gmail filter [forwards only matching messages](https://support.google.com/mail/answer/10957?hl=en) to a private address, and Cloudflare [passes each one to your code](https://developers.cloudflare.com/email-service/configuration/email-routing-addresses/). The server never holds a Gmail login. Setup takes about five steps on a computer, once. Reading Gmail directly would be quicker to set up, but it exposes the whole mailbox, and a public app would need a [security assessment every year](https://developers.google.com/identity/protocols/oauth2/production-readiness/restricted-scope-verification). A filter [affects only new mail](https://support.google.com/mail/answer/6579?hl=en), which is why history needs the manual forward.

**The January rule.** For transactions from 1 January 2027, a bank ["shall send email alerts for all EBTs, wherever email address is provided"](https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=13543); EBT means electronic banking transaction. Alerts must include details such as account number, amount, date, time, channel and beneficiary. SMS becomes optional at ₹500 or less, and [HDFC and ICICI are both cutting it back in January](https://www.businesstoday.in/personal-finance/banking/story/hdfc-bank-icici-bank-canara-bank-sms-alert-rules-to-change-from-january-2027-what-customers-need-to-know-572821-2026-12-14). The rule sets no speed for email, and it leaves ATM withdrawals and UPI Lite unclear. iOS apps [cannot collect bank SMS](https://developer.apple.com/documentation/identitylookup/sms-and-mms-message-filtering) in any case.

### HDFC is well proven, ICICI is partial until tested in January

| | HDFC Bank and HDFC cards | ICICI Bank |
|---|---|---|
| UPI from the account | [Email with amount, account digits, payee, payee UPI ID and reference](https://github.com/akhilnarang/bank-email-parser/blob/master/bank_email_parser/parsers/hdfc.py) | [Shown only for payments made inside iMobile](https://github.com/Yolo-cell-hash/budgetify-email-engine/blob/HEAD/notes/email-alert-formats.md): amount, payee, reference, date and time. **Google Pay and PhonePe payments are unproven** |
| Other account movements | NEFT, UPI credits and transfers | [Generic alert](https://github.com/akhilnarang/bank-email-parser/blob/master/bank_email_parser/parsers/icici.py) with a narration line; not proven to fire for every UPI debit |
| Card spends | Merchant, date and time; UPI on RuPay cards is emailed too, with the date only | Not in version 1 |
| Balance in the alert | No | No |
| Alert sender | `alerts@hdfcbank.bank.in` | `customernotification@icici.bank.in` |
| Bank statement | [Monthly combined PDF](https://github.com/DroidNinja/finos-public/blob/HEAD/parsers/hdfc_combined_statement_pdf.py) with running balance; it can include deposits, but whether you get this version is unverified | [PDF by email, after you register](https://www.icici.bank.in/personal-banking/accounts/savings-account/statements) |
| Card statement | [Monthly PDF; the email body holds no amounts](https://github.com/iayusshh/ledgerline/blob/HEAD/docs/research-v2.md) | Not in version 1 |

Apart from ICICI's own statement page, this comes from public code and developers' notes. They prove that an email exists for those people, not for every customer. One developer counted [1,319 HDFC alerts covering UPI of any amount](https://github.com/Yolo-cell-hash/budgetify-email-engine/blob/HEAD/notes/email-alert-formats.md). ICICI's notice, as quoted in the press, says that from 7 January 2027 [email alerts will cover all amounts](https://www.outlookmoney.com/banking/icici-bank-to-stop-sms-alerts-for-these-transactions-from-january-7). Until you see a Google Pay or PhonePe payment arrive that way, let the monthly ICICI statement add the misses and mark them "added late".

### Wise has no dependable automatic connection

Wise documents personal API tokens for [business accounts only, limited to payouts](https://docs.wise.com/guides/developer/auth-and-security/personal-api-token). It allows statements through them only for accounts in six countries, and India is not one. Its own pages conflict, since a [help article](https://wise.com/help/articles/2958107/getting-started-with-the-api) suggests that anyone can create a token. Even if one worked, it is built for drafting transfers, which clashes with your read-only rule. The other routes need [a partnership](https://docs.wise.com/guides/developer/auth-and-security) or [a regulated firm](https://docs.wise.com/guides/developer/open-banking).

So combine two things. Use Wise's [transfer emails](https://wise.com/help/articles/2553293/how-do-you-notify-me-about-a-transfer) and switch on its [card and balance emails](https://wise.com/help/articles/2952327/how-do-i-manage-my-notifications). Then import a [CSV statement, up to 365 days per file](https://wise.com/help/articles/2736049/how-do-i-download-a-statement), for exact balances, conversions and history. No real Wise email sample was found, so its fields are unverified.

| Where the account is registered | What changes |
|---|---|
| India | You can hold money [only through the travel card](https://wise.com/help/articles/2813542/where-do-i-need-to-live-to-hold-money-with-wise), not in rupees. Expect card loads and spends abroad rather than a normal account |
| India, business account | Client payments are [converted to rupees and paid to an Indian bank](https://wise.com/help/articles/71lNXW0Ls3gEFhUH8PtodV/receiving-payments-for-indian-businesses), so they appear as an HDFC or ICICI credit |
| Elsewhere | Full balances and card in most listed countries; the email and CSV route still applies |

A competitor says Wise [ended holding, receiving and cards for Indian personal customers in April 2026](https://www.winvesta.in/blog/businesses/wise-vs-winvesta-which-is-actually-better-for-indian-freelancers-in-2026). No Wise notice confirming that was found.

### Investment statements arrive by email too

The eCAS covers [demat shares and mutual funds together](https://www.multibagg.ai/market-pulse/articles/sebi-cas-consultation-timeline-changes-cmtz4kyc7000z2ys5nftqqp7y). It arrives [by the 12th after a month with any transaction, otherwise half-yearly](https://www.business-standard.com/markets/news/sebi-revises-timelines-for-issuance-of-consolidated-account-statements-125021501008_1.html). Brokers must also send a [contract note within 24 hours of a trade](https://taxguru.in/wp-content/uploads/2025/02/Investor-Charter-for-Stock-Brokers.pdf), which fills the gap between statements. INDmoney's sender address for these is unverified.

RBI expected bank deposits to be [added to the eCAS by 31 December 2026](https://www.policyedge.in/p/rbi-plans-to-let-customers-use-any-account-aggregator-to-share-financial-data), while another report [says from 1 January](https://www.business-standard.com/industry/banking/your-financial-life-one-statement-rbi-adds-bank-deposits-to-cas-soon-126100701276_1.html). If that arrives, the same email would bring bank data with no licence.

**Other banks later.** Each new bank needs its own parsers and one real test alert.

### Fixed parsers read it, and no cloud AI sees it

Write one parser per bank and email type. Each checks that the amount appears in the text, the date is plausible and the account digits match a known account. Anything it cannot read goes to a "Needs review" list and is never dropped silently. The email types already seen can be handled by [ordinary pattern-matching code](https://github.com/akhilnarang/bank-email-parser). Cloud models, including Cloudflare's, were considered as a fallback and dropped for privacy. The cost is upkeep: when a bank changes its wording, you update a parser.

Categories run in this order: your past correction, a merchant list, fixed rules, then Apple's on-device model, and finally a one-tap question. The on-device model needs an [iPhone 15 Pro, iPhone 16 or later](https://support.apple.com/en-us/121115) and runs on the phone. While building, use only redacted sample emails, and never connect an AI tool to the live database.

**PDFs are opened on the phone (design).** Your server holds the encrypted attachment only until the phone collects it. The phone unlocks it with Apple's [PDFKit](https://developer.apple.com/documentation/pdfkit/pdfdocument/unlock(withpassword:)) and sends back parsed rows, and the server deletes the file. The trade-off is that a statement is processed when the app next runs, not the moment it arrives.

**Ask once for each PDF password.** Sources conflict on the formula for ICICI statements and HDFC cards, so do not guess. Show the hint from the bank's email, ask one time per statement type, and keep the answer in the iPhone Keychain. The eCAS is the clear case: its [password is your PAN](https://investor.nsdl.com/portal/en/kb/articles/faqs-on-cas-26-10-2023).

**The UPI app is a clue, not a field.** The UPI ID on a debit belongs to the payee. Paying a shop's `@ybl` code from Google Pay still shows `@ybl`, so never infer your app from it. An ICICI iMobile email names the app. A match in the [UPI app's own statement](https://support.google.com/pay/india/answer/7430307?hl=en) is also certain. A default remark such as ["PAYMENT FROM PHONE" in the narration](https://github.com/debojitsaha/upi-lab) is only a hint. Otherwise show "UPI" and allow a one-tap tag.

**One payment, several emails.** Keep every email and statement row as evidence, and link them to one transaction. The time windows come from open-source projects or my own judgement, with no published error rates.

| Situation | What the app does |
|---|---|
| Same UPI reference | Merge |
| Different references | Never merge automatically |
| No reference; same account, amount and direction within 15 minutes | Merge only across different sources |
| Statement row and alert | Match on amount and direction, date within one day |
| Bank debit plus "payment received" on your card | Transfer: a card bill, not spending |
| Wise to HDFC or ICICI | Transfer, matched on the rupee amount within about three working days; only the fee is spending |
| Conversion between two Wise currencies | Transfer; only the fee is spending |
| Refund or reversal | Reduce the original expense |
| Only one side visible | Ask you |

## Cars, land and loans count once, in the right place

**Car.** Your insurance idea works. Insurers say they [email the policy copy](https://www.godigit.com/motor-insurance/renew-motor-insurance-policy) after renewal (search summary), as an attachment or a link. Its Insured Declared Value starts from the [maker's current list price less a fixed age-based cut](https://irdai.gov.in/documents/37343/993134/60_GEN893.pdf/9513384e-0178-d466-f84f-7ffea9cf085b?version=1.1&t=1668236846220&download=true): [20% in year two, 30% in year three, 40% in year four, 50% in year five](https://www.iffcotokio.co.in/content/dam/iffcotokio/iffco-pdf/sites/default/files/IDV-Depreciation-Table.pdf). Glide the value down each month toward the next step, so it does not drop suddenly at renewal. After five years there is no fixed rate, so use each renewal's figure. Label it "≈, estimated from insurance, March 2026", because [resale depends on condition, mileage and demand](https://www.acko.com/car-insurance/idv-when-selling-car). A third-party-only policy has no such value. Avoid registration-number lookup services, since official private access [ended on 1 October 2026](https://internetfreedom.in/who-reads-your-vehicle-record-nic-gave-us-numbers-morth-gave-us-a-generic-webpage/).

**Land: show both figures, as you decided.** The first line is what you paid, including stamp duty, registration and brokerage. The second is an estimated value with its date and source. **My recommendation, not your decision, is that net worth uses the purchase cost by default**, with a switch to change it. No automatic estimate is good enough to drive the headline. Government guideline values have no usable API that I found, and they jump for policy reasons: Telangana raised some plots and farmland by [50 to 100% in June 2026](https://www.gktoday.in/telangana-revises-land-market-values-from-5-june-2026/), while Maharashtra [froze its rates](https://www.lokmattimes.com/national/maha-govt-rejected-12-to-14-pc-rise-in-circle-rates-amid-west-asia-conflict-minister-bawankule/amp). House price indices track city homes, not your plot. Also show **liquid net worth** (bank plus investments, minus card dues and short-term loans), which leaves land out.

**Loans and dues.** Start from the lender's repayment schedule, which HDFC [emails on request](https://www.hdfc.bank.in/xpressway/insta-services/interest-certificate) (search summary). Calculate the balance each month and use the EMI debit as proof of payment. A free yearly report from [each credit bureau](https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=10590) helps check that nothing was missed. For cards, show the billed amount with its due date, and separately the current outstanding. Net worth uses the second.

### A car counts as spending and as an asset, without double counting

You decided that a large purchase counts in that month's spending. That is safe if spending and net worth are separate calculations over the same records. **Spending** adds up transactions marked "counts as spending". **Net worth** adds up what you own minus what you owe today, and never reads the spending total. Buying a car is one transaction with two effects: it is marked as spending, and it is linked to a new asset.

| Event | Counts in monthly spending? | Effect on net worth |
|---|---|---|
| Card purchase | Yes, on the purchase date | Falls |
| Card bill payment | No, already counted | Unchanged |
| Buying land | **Yes, the full cost** | Unchanged when held at cost |
| Buying a car | **Yes, the full on-road price** | Falls only by road tax, registration and insurance, which cannot be resold |
| Loan received for the car | No, it is not income | Unchanged |
| Later car loan EMI | **Only the interest part** | Falls by the interest |
| Car losing value | No, shown as a value change | Falls |
| Investment or deposit | No | Unchanged |

The EMI row is the trap. If the full price counts in the purchase month, the loan principal in later EMIs must not count again. I recommend the full price up front, because it matches how card purchases are treated. Counting the down payment now and every EMI in full later is also consistent, but mixing the two methods counts the car twice.

One such month would swamp the page, so split the figure: **"₹X this month, including ₹Y for the car"**. Draw the car as a separate segment of the month's bar, and base the "more or less than last month" sentence on the figure without it. When a large debit arrives, ask once: "Is this something you now own?"

## Two later upgrades: INDmoney is nearer than the aggregator

### INDmoney closes the US stock gap

| | MCP connection | Trading API |
|---|---|---|
| Covers | [Stocks, US stocks, funds, EPF, NPS, PPF, deposits, liabilities](https://www.indmoney.com/mcp) | [Indian shares](https://api-docs.indstocks.com/portfolio_funds/) and [US stocks](https://api-docs.indstocks.com/global/portfolio-wallet/); no mutual funds |
| Can it trade? | [No](https://www.indmoney.com/mcp) | **Yes: the token that reads holdings can also place orders** |
| Login | Approve once, then [refresh tokens](https://mcp.indmoney.com/.well-known/oauth-authorization-server) | Token [expires at 07:00 IST the next day](https://api-docs.indstocks.com/Users/) |

**Choose MCP when you upgrade.** It fits your read-only rule. Automating the API means storing your PIN and one-time-code secret, which together are enough to trade. MCP was designed for AI assistants, but it is only a way for programs to talk, so calling it from your own server involves no AI. Linking it to a cloud AI assistant would send your holdings to that model, which your rule forbids.

A read-only check of your connection on 29 December 2026 returned Indian stocks, US stocks, mutual funds and a savings balance. It returned nothing for EPF, NPS, PPF, fixed deposits, credit cards or loans, possibly because they are not linked. Three things are unconfirmed: whether INDmoney accepts a custom app as a client (it says any MCP-capable AI tool can connect, ["primarily" Claude](https://www.indmoney.com/mcp) today), how long a login lasts, and how fresh each balance is. Its terms allow only ["personal and non-commercial use"](https://www.indmoney.com/terms-of-services).

### The Account Aggregator needs a licence, and still misses cards and loans

**What it covers.** Savings, fixed and recurring deposits, demat shares, mutual funds, NPS and insurance. EPF and PPF are [listed as "Proposed" with no provider](https://sahamati.org.in/data-fi-types-available-on-aa/). Credit cards, loans and US stocks are absent from that table and from [RBI's definition](https://www.rbi.org.in/scripts/BS_ViewMasDirections.aspx?id=12936). The table is old, but the money app Fold [confirms in December 2026](https://fold.money/faq) that cards are still missing. Some blogs say otherwise and cite no regulator.

**Who can use it.** Only an entity ["registered with and regulated by any financial sector regulator"](https://www.rbi.org.in/scripts/BS_ViewMasDirections.aspx?id=12936). Technology providers do not solve this, because [only the regulated entity may receive the data](https://sahamati.org.in/faq/). You have no company, but [individual SEBI-registered advisers are live users](https://sahamati.org.in/account-aggregator-timeline/), so that is your own route.

| Step for an individual | Cost found |
|---|---|
| 1. Graduate degree plus NISM certification | Exam fees not confirmed |
| 2. Register with SEBI as an individual adviser | [₹2,000 + ₹3,000, then ₹1,000 every 5 years](https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1785912187595.pdf) |
| 3. Lien-marked deposit, up to 150 clients | [₹1 lakh](https://www.sebi.gov.in/sebi_data/faqfiles/aug-2025/1755174193178.pdf) |
| 4. Join Sahamati, the industry body (lowest band, my inference) | [₹25,000 a year](https://sahamati.org.in/benefits-fees-of-re-members/) |
| 5. Build or rent the module and pass the sandbox ([process](https://sahamati.org.in/financial-information-user-fiu/)) | Quotes needed |
| 6. Certification, production registry, aggregator contract | Not found |
| 7. Pay per fetch | [₹0.20 for one day to ₹9.60 for 13 months, per account](https://sahamati.org.in/schedule-of-fees/), before GST |

Known fixed amounts come to about **₹1.3 lakh, of which ₹1 lakh is the deposit**. One vendor estimates [5 to 10 months and ₹5 to 25 lakh or more](https://casparser.in/blog/state-of-account-aggregator-2026/) for year one; it sells an alternative, so treat that as the high side. One provider's checklist [asks for incorporation papers](https://unacores.github.io/unaport-docs/fiu_onboarding.html), so ask whether individuals are accepted. Adviser duties also continue every year. The other route is a regulated partner that is the real recipient; I found no rule clearly allowing it to pass raw data to your server.

**What you would gain.** Up to [45 fetches a month, 13 months of bank history and one year of consent](https://sahamati.org.in/aa-consent-template-library/consent-template-id-ct008-personal-finance-management/). It is not live: Fold's help page says [HDFC can lag about 12 hours and ICICI does not share at weekends](https://help.fold.money/hc/en-us/articles/17258466324498-Why-doesn-t-my-balance-or-transactions-match-with-my-bank-app).

**What to do now.** Nothing that blocks the build. Optionally, try the [Setu sandbox](https://docs.setu-aa.com/quickstart) with dummy data, and email Setu, Finvu and Sahamati the questions in the test list. The data model below lets it plug in later as one more connection.

## Your Cloudflare and PlanetScale stack costs about $18 a month

```
Gmail filter ─> private address ─> sender check ─> queue
   queue ─> text parsers ────────────────────────────────────────┐
   queue ─> PDF kept encrypted ─> iPhone unlocks and parses it ──┤
Public prices, fund and NPS files, exchange rate ────────────────┼─> PlanetScale Postgres, Mumbai ─> iPhone app
Typed values, Wise CSV ─> iPhone ────────────────────────────────┤
Later: INDmoney, Account Aggregator ─────────────────────────────┘
```

**Create the database in Mumbai first.** PlanetScale's default is US East, and a database's region [cannot be changed directly later, only by migration](https://planetscale.com/docs/plans/regions). Choose Postgres in `ap-south`; MySQL there [starts at $25 instead of $5](https://planetscale.com/pricing.md?region=ap-south).

| Item | Monthly cost |
|---|---|
| [Cloudflare Workers Paid](https://developers.cloudflare.com/workers/platform/pricing/) | $5 |
| [PlanetScale Postgres, smallest single node, Mumbai](https://planetscale.com/pricing.md?region=ap-south) | $5 |
| Queues, schedules, database connection, inbound email | $0 at your volume (estimate) |
| [Apple Developer Program, $99 a year](https://developer.apple.com/support/enrollment/) | $8.25 |
| **Total, before tax, a domain name and any share-price plan** | **$18.25** |

[Sign in with Apple requires the paid Apple membership](https://developer.apple.com/help/account/reference/supported-capabilities-ios/). A single node can have brief downtime, which is fine for one user. Default backups last [only two days](https://planetscale.com/docs/postgres/backups), so add a longer weekly one. Mumbai covers storage only: Cloudflare may process requests elsewhere.

**Data model (design).** Every source writes to the same tables, so an upgrade adds a connection type and not a rewrite.

| Group | Tables | Why it matters |
|---|---|---|
| People | `users`, `households`, `memberships` | Start with a household of one; family becomes an invite |
| Sources | `connections`, `import_runs`, `source_records` | Look-back period, resumable imports, duplicates |
| Money | `accounts`, `transactions`, `transaction_evidence` | One payment, many proofs |
| Assets and debts | `holdings`, `deposits`, `manual_assets`, `loans`, `balance_snapshots` | Every value has a source, an "as of" date and a confidence |
| Rates | `price_quotes`, `interest_rates`, `fx_rates` | Today's value is computed, never stored as the truth |
| Sorting | `merchants`, `categories`, `category_rules`, `review_items` | Your corrections always win |

Give each transaction a `kind`, a `spending_amount` and an optional `asset_id`. For a car, `spending_amount` is the full price; for an EMI, only the interest. Give land two values and a setting for which one feeds net worth. Put `household_id`, `owner_user_id`, `ownership_share` and `visibility` on every account and asset now. Later, each adult signs in with their own Apple account and connects their own email, and accounts start private. Store money as whole paise or exact decimals.

**Security on the server (design).** Encrypt merchant text, account digits and notes with a separate key per user, kept outside the database. That protects against a database leak, not against someone who takes over your Cloudflare account, so use a passkey there. Delete each raw email after parsing, and keep failures for at most seven days. Turn off Cloudflare's query cache for private data, because it is [not cleared after a write](https://developers.cloudflare.com/hyperdrive/planetscale/).

**Trust the sender check, not the "From" line.** Accept an email only if its DMARC check passes and its domain is on your list, reading Cloudflare's result [from the raw message](https://developers.cloudflare.com/email-service/api/route-emails/email-handler/#authentication-results). Allow both old and new domains, since banks were told to [move to `.bank.in`](https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=12837). This needs an early test. Both ICICI domains [tell receivers to reject mail that fails the check](https://github.com/Yolo-cell-hash/budgetify-email-engine/blob/HEAD/notes/email-alert-formats.md), and Cloudflare [follows that instruction](https://developers.cloudflare.com/email-service/reference/postmaster/). If forwarding breaks ICICI's signature, the message would vanish before your code sees it. Show "last email received" for each bank so that silence is visible.

## One scrolling page, blurred until Face ID

**Proposed page, top to bottom, with no tab bar in version 1**

| Section | What it shows |
|---|---|
| Header | Net worth, liquid net worth, one line on change |
| Wallet | Your cards, tucked into a closed wallet. Tap it and they rise in a stack while the wallet slides down |
| Bank accounts | HDFC, ICICI and Wise, each with balance and freshness |
| Spending this month | Total, "including ₹Y for the car" when relevant, one comparison sentence, small bar chart, five latest expenses with UPI app where known |
| Investments | One row per type: Indian stocks, US stocks (rupees with dollars beneath), mutual funds, NPS, PPF, EPF, deposits |
| Things you own | Land (paid and estimated), cars and other large purchases |
| Loans | Outstanding, next EMI and date |

I recommend that total card dues stay readable on the closed wallet once the app is unlocked, so that the animation never hides a bill. A bottom toolbar holds Search and one prominent Add button, because Apple says tabs are [for navigation, not actions](https://developer.apple.com/design/human-interface-guidelines/tab-bars). A small "Needs review" line appears only when an email could not be read.

**Liquid Glass belongs on controls only.** Apple's rule is ["Don't use Liquid Glass in the content layer"](https://developer.apple.com/design/human-interface-guidelines/materials). Balances, the wallet, lists and charts stay on plain surfaces. Standard bars, sheets and buttons [adopt glass automatically](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass), so write almost no custom glass. iOS 27 also added a [user slider from ultra clear to fully tinted](https://developer.apple.com/videos/play/wwdc2026/102/), so you cannot control how see-through a glass card would look.

### Face ID guards the data, not just the picture

**Sign-up.** Sign in with Apple comes first, then the Face ID step, on by default. The app must include a [usage description for Face ID](https://developer.apple.com/documentation/localauthentication/logging-a-user-into-your-app-with-face-id-or-touch-id). The device passcode is the fallback (design).

**What is hidden.** Amounts stay blurred on every screen, including changes, chart axes and spoken VoiceOver labels. Widgets hide them while locked, using Apple's [privacy redaction](https://developer.apple.com/documentation/swiftui/view/privacysensitive(_:)). The app-switcher picture ["must not contain any sensitive user information"](https://developer.apple.com/documentation/uikit/preparing-your-ui-to-run-in-the-background). Redaction alone does not cover it, so the app must cover itself when it goes inactive.

**A blur is only visual (engineering judgement).** Real protection means that the session token and the key to data stored on the phone sit in the Keychain and are released only after Face ID succeeds. Until then the app holds no amounts, and the blur covers placeholders instead of real figures.

**When it locks again (recommendation).** Cover the screen the moment the app goes inactive. Ask for Face ID again after about a minute in the background, and always after the phone locks or the app restarts.

### Animation helps in a few places and never blocks a number

You chose Metal for a few high-quality effects, including on cards and banks. The notes do not cover Metal, so these choices are engineering judgement. Use it where light or blur is the point: amounts coming into focus after Face ID, light moving across a card, a wash of the bank's colour when a balance updates, and a ripple when net worth changes. The wallet's movement, rolling digits, card-to-detail transitions and charts work with standard SwiftUI. System glass stays as Apple ships it. The full list, including the wallet details, is the "Animation plan" in [dos-and-donts.md](../dos-and-donts.md).

Three limits keep it minimal. Figures are readable at once, without waiting for an effect to end. Every effect has a plain fade for people who turn on Reduce Motion. Everyday actions stay calm, because Apple advises [against adding motion to frequent interactions](https://developer.apple.com/design/human-interface-guidelines/motion). For inspiration, see 60fps.design's [hidden-balance shimmer](https://60fps.design/shots/family-stealth-mode-shimmer-effect-interaction), [card opening into a screen](https://60fps.design/shots/family-wallet-card-morph-to-screen-transition), [amount typing](https://60fps.design/shots/family-number-input-commas-shift-place-interaction) and [chart scrubbing](https://60fps.design/shots/family-scrubbing-graph-arrow-direction-up-down-interaction).

### Every number says where it came from

| State | Example label |
|---|---|
| From email | "Statement, 5 Jan" |
| Estimated | "≈ from 5 Jan statement and alerts" |
| Calculated | "Calculated at 7.1%, from deposits" |
| Typed | "You entered, 3 Nov" |
| Needs attention | "No email since 12 Dec. Check the filter" |

Put the label on each account, as [Lloyds](https://mobbin.com/screens/c0a6d47a-dc78-4b5c-8933-a7faae2a7611) and [ANZ Plus](https://mobbin.com/screens/453cc41e-f034-4c62-867b-1be5e2740aa6) do. A missing email keeps the old value and its date, never a zero. Any total containing estimates gets "≈".

**Version and references.** Target iOS 26 as the minimum and build with the iOS 27 SDK, which App Store uploads [must use from April 2027](https://developer.apple.com/ios/submit/). The two versions covered about [93% of devices in one firm's November sample](https://telemetrydeck.com/survey/apple/iOS/majorSystemVersions/), which skews American and European. The closest layout model is [Copilot Money's accounts screen](https://mobbin.com/screens/a08a18eb-1466-4e3a-9061-feb895695153): one number, one small chart, collapsible groups.

## The App Store version needs a company decision first

Email forwarding carries over to a public app, because it needs no Google review and no INDmoney permission. What changes is who may publish, what the law expects and which prices you may show.

| Option | In favour | Against |
|---|---|---|
| **Form a company first (recommended)** | Matches Apple's wording that apps needing sensitive information ["should be submitted by a legal entity"](https://developer.apple.com/app-store/review/guidelines/) | Setup and upkeep; Apple requires a [D-U-N-S number](https://developer.apple.com/support/enrollment/) |
| Launch as an individual | Individuals do have [expense trackers live in India](https://itunes.apple.com/lookup?id=6775892110,6814130407,6780589851,6831504498&country=in) | Rejection risk. Those found are mostly manual or on-device, and a server holding bank data is a weaker case |

Apple also says money-management apps ["should be submitted by the financial institution performing such services"](https://developer.apple.com/app-store/review/guidelines/), so even a company has no guarantee. A sole proprietorship does not help, because Apple [enrols it as an individual](https://developer.apple.com/support/enrollment/). Either way you need in-app account deletion that [revokes the Apple login](https://developer.apple.com/documentation/technotes/tn3194-handling-account-deletions-and-revoking-tokens-for-sign-in-with-apple), a privacy policy and a demo account.

**Data protection.** Storing only your own data is [exempt as personal use](https://www.meity.gov.in/static/uploads/2024/06/2bf1f0e9f04e6fb4f8fef35e82c42aa5.pdf). Once other people sign up, you carry the duties in India's data protection law, whose main parts [start on 13 May 2027](https://dpdprules.org/timeline), company or not. They include clear consent, security controls and [breach reports within 72 hours](https://www.meity.gov.in/static/uploads/2025/11/53450e6e5dc0bfa85ebd78686cadad39.pdf). One conflict needs a lawyer: the rules appear to require keeping some data for a year after account deletion, while Apple expects deletion unless the law says otherwise. Hosting family members' data privately is a grey area, so ask about that too, and leave out logins for under-18s.

**Prices.** NSE charges [₹1 lakh a year for end-of-day data per medium, and ₹23.45 lakh for real-time prices in a free app](https://nsearchives.nseindia.com//web/mediaattachment/2026-03/NSE_Pricing_file_-_Domestic_clients_20260309171343.pdf). AMFI's terms allow [personal, non-commercial use only](https://www.amfiindia.com/terms-of-use), and Twelve Data's [business plans start at $149 a month](https://twelvedata.com/pricing-business). A first public version can show the value from the user's last statement, with its date. If you use INDmoney by then, get its written permission or remove it, because Apple requires that a third-party service [permit your use](https://developer.apple.com/app-store/review/guidelines/).

## Build email first, and test the inbox before the code

| Phase | Build | Done when |
|---|---|---|
| 0. Prove | Run the first four tests below | You know which emails really arrive and survive forwarding |
| 1. Base | Mumbai database, Apple sign-in, Face ID lock, household-ready tables, one-page shell, typed entry | Every item can be entered and appears in net worth |
| 2. HDFC | Private address, sender check, HDFC bank and card parsers, categories, review list | A real card spend and a real UPI payment appear correctly |
| 3. ICICI and Wise | ICICI parsers, Wise emails and CSV, transfer matching | A Wise-to-bank transfer counts once |
| 4. Statements | On-phone PDF reading, history, card dues | One month reconciles fully for each account |
| 5. Investments | eCAS, contract notes, fund CAS, prices, exchange rate | Units match the latest statement |
| 6. Calculated items | PPF, EPF, deposits, NPS, loans, car policy, land, large-purchase split | Each matches its latest official figure; a test car counts once |
| 7. Finish | Wallet, Metal effects, widget, notifications without amounts | It stays smooth on a real iPhone with Reduce Motion on and off |
| 8. Publish | Company decision, legal review, price licences, deletion | A reviewer can use the demo account |
| 9. Upgrade | INDmoney MCP for US stocks, then the aggregator if you want the licence | New data merges with the email records |

INDmoney can move earlier if typing US trades becomes annoying, because it depends only on phase 1.

**Open questions, each with the test that settles it**

| # | Open question | Test |
|---|---|---|
| 1 | Which emails do you already get? This settles most "unverified" items | Search a year of your own Gmail for HDFC, ICICI, Wise, INDmoney, NSDL or CDSL, your insurer and your lender. Do it yourself, not with an AI tool |
| 2 | Do alerts survive forwarding? | Forward one real alert from HDFC, ICICI and Wise and read the sender check |
| 3 | Does ICICI email UPI paid from other apps? | Make one small Google Pay or PhonePe payment after 7 January 2027 |
| 4 | Where is your Wise account registered, is it personal or business, and what do its emails contain? | Check the account settings, switch on card and balance emails, make one small payment |
| 5 | Can the phone read your statements? | Unlock and parse one HDFC bank, HDFC card, ICICI and eCAS PDF |
| 6 | Does the car policy show the insured value clearly? | Open the latest policy PDF |
| 7 | Which feed prices Indian shares? | Look up two or three of your holdings on each personal plan |
| 8 | Does the eCAS now include bank deposits? | Check your first 2027 statement |
| 9 | Can Cloudflare send Apple notifications? | Send one test push |
| 10 | Will INDmoney accept your own app? | Register a client, sign in, refresh the next day |
| 11 | Will an aggregator provider take an individual? | Ask Setu, Finvu and Sahamati about fees, paperwork and who may receive data |
| 12 | Company or individual at launch? | Your decision; ask a lawyer and price the setup before phase 8 |

## Conclusion

Choosing email for everything is less of a compromise than it sounds. Even Fold, which is licensed to use the aggregator, [reads email for cards and asks users to type in PPF, deposits and property](https://fold.money/faq). The email pipeline is therefore a permanent part of the product, and later connections would mostly replace estimates with exact figures.

The real risk is silence. A bank can change its wording, or a signature can break in forwarding, and an expense simply never appears. That is why the monthly statement check, the "last email received" date and the "Needs review" list matter more than clever parsing. Run the inbox and forwarding tests before writing interface code, because they are the findings most likely to change this plan.

The decisions this led to are in [decisions.md](../decisions.md), which is the copy to keep up to date.
