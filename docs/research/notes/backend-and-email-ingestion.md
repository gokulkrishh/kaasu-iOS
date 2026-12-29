# Backend and bank-email ingestion: Cloudflare Workers + PlanetScale + Sign in with Apple (state as of 29 December 2026)

Conventions: every item under "Cited Findings" was read on the linked page on 2026-12-29 unless marked "(search summary only)". Items under "Inferences" are the researcher's own conclusions, arithmetic or design advice. Nothing was deployed or tested; all of this is documentation research.

## 1. Email by forwarding: Gmail filter -> private address -> Cloudflare Email Routing -> Email Worker

### Takeaway
This works on paper, and it is the most private email route: the app holds no Gmail credential and receives only mail matching a filter the user made. Gmail still documents filter-based forwarding, and Cloudflare documents every receiving piece. The weak points are a fiddly one-time desktop setup and the need to check the bank's DKIM/DMARC result rather than trust the "From" line. Two outside facts matter a lot: from 1 January 2027 RBI obliges commercial banks to email an alert for every electronic banking transaction where they hold the customer's email address, and App Store rules say finance apps should be submitted by a legal entity, not an individual (section 5).

### Cited Findings

**Why email is a stronger fallback from January 2027**
- RBI's Commercial Banks (Responsible Business Conduct) Third Amendment Directions, 2026, para 76E: "A bank shall send email alerts for all EBTs, wherever email address is provided by the customer." (EBT = electronic banking transaction.) Para 76D makes SMS mandatory only above Rs 500. The Directions apply to transactions on or after 1 January 2027 — [RBI](https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=13543)
- Para 76F: alerts "shall contain relevant details ... such as account / card number, amount, date, time, transaction channel, beneficiary / point of transaction" — [RBI](https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=13543)
- Payments banks have the same email-alert clause (para 33E) — [RBI](https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=13545)
- HDFC Bank stops SMS for UPI of Rs 500 or less from 1 Jan 2027, ICICI for electronic transactions of Rs 500 or less from 7 Jan 2027; email alerts stay available for all amounts — [Business Today, 14 Dec 2026](https://www.businesstoday.in/personal-finance/banking/story/hdfc-bank-icici-bank-canara-bank-sms-alert-rules-to-change-from-january-2027-what-customers-need-to-know-572821-2026-12-14)

**Gmail side**
- Users may "only forward certain types of messages" by creating a filter with "Forward it". To forward only specific mail, leave blanket forwarding off and use the filter. The page carries a 2026 footer and no deprecation notice — [Gmail Help](https://support.google.com/mail/answer/10957?hl=en)
- The forwarding address must be verified first: Gmail sends a message to that address and someone must click its link. The steps are written for Gmail on a computer — [Gmail Help](https://support.google.com/mail/answer/10957?hl=en)
- Spam is not forwarded, and Gmail shows an inbox notice for the first week after a forwarding filter is set up — [Gmail Help](https://support.google.com/mail/answer/10957?hl=en)
- A forwarding filter affects only new messages, so it cannot backfill history. Filters can be exported and imported as a file — [Gmail Help: filters](https://support.google.com/mail/answer/6579?hl=en)
- What Google is retiring is a different feature: Gmailify and POP fetching of *other* accounts into Gmail (existing users until January 2027). Google recommends automatic forwarding as the replacement, and says IMAP/POP access *to* Gmail from third-party apps continues — [Gmail Help: upcoming changes](https://support.google.com/mail/answer/16604719?hl=en)
- The verification mail is reported to come from forwarding-noreply@google.com; vendors that receive inbound mail tell users to look for it in the app. Google's help page does not name the sender (search summary only) — [Typewise docs](https://docs.typewise.app/guides/channels/setup-email-gmail), [TotalCtrl help](https://help.totalctrl.app/en-US/articles/support-email-forwarding-gmail)
- An October 2026 report says the confirmation contained a link only and no numeric code (search summary only; page not opened) — [GitHub issue](https://github.com/qaml-ai/run/issues/1420)

**Cloudflare side**
- Email Routing is now part of "Cloudflare Email Service"; inbound routing is on both Workers Free and Paid — [Cloudflare index](https://developers.cloudflare.com/email-service/llms.txt)
- Limits: inbound message 25 MiB including attachments (larger is rejected); 200 routing rules per domain — [Cloudflare limits, modified 2026-12-28](https://developers.cloudflare.com/email-service/platform/limits/)
- A rule can send mail to a Worker with an `email()` handler. Subaddressing (`user+detail@`) is supported once enabled, and the `+detail` part reaches the Worker in `message.to` — [Cloudflare routing rules](https://developers.cloudflare.com/email-service/configuration/email-routing-addresses/)
- Catch-all rules exist only on the apex domain; subdomains get literal rules only — [Cloudflare subdomains](https://developers.cloudflare.com/email-service/configuration/subdomains/)
- The Worker gets `message.from` (envelope sender), `message.to`, headers and `message.raw`; Cloudflare recommends `postal-mime` for parsing. `message.setReject()` refuses a message — [Cloudflare Workers email API](https://developers.cloudflare.com/email-service/api/route-emails/email-handler/)

**Verifying the original sender**
- Cloudflare checks SPF, DKIM and DMARC before calling the Worker and prepends an `Authentication-Results` header. It says **not** to use `message.headers.get("authentication-results")` for decisions: read the first such field from `message.raw` and require the identifier `mx.cloudflare.net`. An SPF or DKIM pass alone does not prove alignment with the `From` domain; use the DMARC result for that. ARC verification is not needed to read Cloudflare's own results — [Cloudflare Workers email API](https://developers.cloudflare.com/email-service/api/route-emails/email-handler/#authentication-results)
- Mail that fails both SPF and DKIM is rejected, and mail that fails the claimed sender's DMARC policy is rejected according to that policy — [Cloudflare postmaster](https://developers.cloudflare.com/email-service/reference/postmaster/)
- Forwarding breaks SPF, and changing the message breaks DKIM; ARC records what the forwarder saw — [IETF draft](https://www.ietf.org/archive/id/draft-chuang-replay-resistant-arc-11.html) (search summary only)
- A malicious forwarder can seal a fabricated "dkim=pass" in ARC, so ARC is only as good as the sealer (search summary only) — [DEV Community](https://dev.to/havenmessenger/arc-explained-how-email-survives-mailing-lists-without-failing-dmarc-4kae)
- For independent checks, `mailauth` (JavaScript) verifies DKIM, SPF, DMARC and ARC and accepts a custom DNS resolver — [mailauth README](https://github.com/postalsys/mailauth). Workers support `node:dns` through 1.1.1.1 — [Cloudflare node:dns](https://developers.cloudflare.com/workers/runtime-apis/nodejs/dns/)

**Sender domains changed recently**
- RBI told all banks to move to `.bank.in` domains by 31 October 2025 — [RBI circular](https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=12837)
- Axis Bank moved transactional mail from alerts@axisbank.com to alerts@axis.bank.in (search summary only; the bank's PDF returned HTTP 503) — [Axis Bank notice](https://application.axis.bank.in/WebForms/axis-support/assets_rd/pdf/BannerPDF.pdf)

### Inferences
- **Address design.** With 200 literal rules per domain, one rule per user will not scale. Either (a) use a dedicated apex domain with a catch-all to the Worker and a random local part per user, or (b) one rule plus subaddressing, `in+<token>@domain`. Option (a) is safer because some forms reject "+". Use at least 128 random bits (e.g. 26 base32 characters), store only a hash, let the user rotate it, and reject unknown tokens with `setReject`. Treat the address as a secret, but never as the only proof of origin.
- **Verification step.** The Worker must recognise Google's confirmation mail (require DMARC pass for google.com), pull out the link, check that its host is a Google domain, and show it in the app for the user to tap. Do not auto-click it: the user's tap is the consent. Handle both the code and link-only variants.
- **Sender checks.** After Gmail forwards, SPF normally reflects Google and not the bank. The signal that matters is DKIM signed by the bank's domain and aligned with `From` (that is, `dmarc=pass`). Accept a transaction only if DMARC passes *and* the `From` domain is on a per-bank allowlist; otherwise quarantine it for the user to review. Allowlists need both old and new (`.bank.in`) domains.
- **Silent-loss risk.** If a bank does not DKIM-sign, or its signature breaks in forwarding, Cloudflare may reject the message before the Worker runs. Show "last email received" per bank in the app and warn on gaps.
- **Spoofing impact is limited** because the app is read-only: a forged alert could add a false expense but could not move money.
- **Replay/duplicates.** DKIM does not stop a genuine message being re-sent. De-duplicate on Message-ID plus a content fingerprint (section 7).
- **Filter shape.** Generate the filter text for the user, e.g. `from:(alerts@axis.bank.in OR ...)`, excluding OTP mail (`-subject:OTP -"one time password"`). OTP mails must be kept out of the filter and dropped unread by the Worker if they slip through.
- A Gmail filter-import file (XML) could shorten setup, but the forwarding address still has to be verified first.
- Setup is one-time but needs a desktop browser, which conflicts somewhat with the "seamless" wish. Allow about five steps in onboarding.

### Gaps
- Not tested end to end: Gmail -> Cloudflare DKIM survival for each Indian bank, whether Gmail accepts a "+" forwarding address, and the exact current confirmation-mail format. A one-hour manual test with the developer's own domain would settle all three.
- No official list of alert sender addresses for HDFC, ICICI or SBI was found. Take them from real alert headers.
- Consumer Gmail's limit on the number of forwarding filters was not found in current Google help.
- The RBI text does not say how fast email alerts must arrive (only SMS is "instant"), and older, non-electronic items (cheques, cash) may not be covered.

## 2. Alternatives to forwarding: Gmail API OAuth and IMAP app passwords

### Takeaway
The Gmail API is the smoothest to set up and can backfill history, but it needs whole-mailbox read permission, Google verification and an annual security assessment before public release. For the developer alone, Google's Personal mode avoids all of that. IMAP app passwords give full mailbox access and should not be used.

### Cited Findings
- `gmail.readonly` and `gmail.metadata` are both **restricted** scopes. "If you store restricted scope data on servers (or transmit), then you must go through a security assessment" — [Google: Gmail scopes](https://developers.google.com/workspace/gmail/api/auth/scopes)
- Restricted-scope apps must be reverified and complete a security assessment at least every 12 months — [Google: restricted scope verification](https://developers.google.com/identity/protocols/oauth2/production-readiness/restricted-scope-verification)
- The assessment uses the CASA framework; apps are put in assurance level AL1 or AL2 by user count, scopes and other signals, and once at AL2 stay there — [Google: Security Assessment](https://support.google.com/cloud/answer/13465431?hl=en)
- Price: no official figure. An undated third-party comparison reports TAC Security at $540, $720 and $1,800 per app for Tier 2 plans and about $4,500 for Tier 3 (search summary only) — [Switch Labs](https://www.switchlabs.dev/post/casa-tier-2-tier-3-security-review-providers-pricing-and-the-cheapest-option)
- **Personal mode**: if you are the only user, a project created in Personal mode needs no verification and shows no "unverified app" warning. It is limited to the creator's Google Account and can never be converted for other users — [Google: when verification is not needed](https://support.google.com/cloud/answer/13464323?hl=en)
- Apps with fewer than 100 users can run unverified behind a warning screen — [Google: when verification is not needed](https://support.google.com/cloud/answer/13464323?hl=en)
- In "Testing" status, authorisations and refresh tokens for such scopes expire after 7 days — [Google: audience](https://support.google.com/cloud/answer/15549945?hl=en)
- Google's allowed Gmail uses include apps "that use information from emails to provide reporting or monitoring services for the benefit of users that improve the email experience (such as ... travel itineraries or track flights or package delivery)" — [Google Workspace user data policy](https://developers.google.com/workspace/workspace-api-user-data-developer-policy)
- App passwords require 2-Step Verification, are unavailable with Advanced Protection, are revoked on password change, and Google advises against them where "Sign in with Google" exists — [Google Account Help](https://support.google.com/accounts/answer/185833?hl=en)

### Inferences

| Route | What the server can see | Setup effort | Backfill | Cost before public launch |
|---|---|---|---|---|
| Filter forwarding | Only filtered mail, no credential held | Highest (desktop, ~5 steps) | No | None beyond hosting |
| Gmail API, read-only | Whole mailbox (scope has no per-sender limit) | Lowest (one consent) | Yes | Verification plus yearly assessment, likely hundreds of dollars or more |
| IMAP app password | Whole mailbox, long-lived secret on server | Medium | Yes | None, but a serious liability |

- Best fit: forwarding as the shipped fallback. For history, offer a manual path: the user uploads statement PDFs, or forwards a batch of old statements by hand.
- Optional for the developer only: a separate Personal-mode Google project that runs the Gmail query *on the phone* and uploads only parsed transactions. That gives backfill without the server ever holding mailbox access. It would not carry over to other users.
- Whether an expense tracker meets Google's "improve the email experience" test is Google's call; do not assume approval.

### Gaps
- No current (late-2026) CASA quote from an authorised lab.
- Whether on-device-only processing avoids the assessment was not confirmed; Google's text ties it to storing or transmitting data on servers.

## 3. Parsing: templates, LLM fallback, and password-protected PDFs in Workers

### Takeaway
Use fixed per-bank templates first and call a model only when a template misses. Decrypting and reading statement PDFs in a Worker is feasible on the $5 Workers Paid plan, but not realistically on the Free plan's 10 ms CPU limit.

### Cited Findings
- CPU per HTTP request: 10 ms on Free; on Paid 30 s default, up to 5 min. Memory is 128 MB per isolate on both — [Workers limits](https://developers.cloudflare.com/workers/platform/limits/)
- On Free, complex email handlers may fail with `EXCEEDED_CPU` — [Email limits](https://developers.cloudflare.com/email-service/platform/limits/)
- `unpdf` (3.1.0 on npm) ships a serverless build of Mozilla PDF.js, lists Cloudflare Workers as supported, and accepts a password: `extractText({ data: buffer, password: 'secret' })` — [unpdf README](https://github.com/unjs/unpdf), [npm](https://registry.npmjs.org/unpdf/latest)
- Workers have no canvas, so page rendering is unavailable there — [unpdf README](https://github.com/unjs/unpdf)
- `@pdfsmaller/pdf-decrypt` 1.0.1 (Feb 2026, MIT) claims AES-256 and RC4 support in Workers; its README does not list AES-128 — [npm](https://registry.npmjs.org/@pdfsmaller/pdf-decrypt)
- Workers AI supports JSON Mode with a schema, for structured extraction — [Cloudflare JSON Mode](https://developers.cloudflare.com/workers-ai/features/json-mode/)

### Inferences
- Pipeline: Email Worker checks sender -> encrypts raw mail to a short-lived store -> puts an ID on a Queue -> consumer parses -> writes transaction -> deletes raw mail. This keeps the email handler fast and gives retries.
- Templates: key by (bank, mail type, version); extract amount, currency, last four digits, date/time, merchant/VPA, UPI reference (RRN), debit/credit. Keep redacted sample emails as test fixtures. Unknown layouts go to the fallback, and the result is marked "needs review".
- Validate every parse whichever way it was made: the amount must appear literally in the text, the date must be plausible, and the last four digits must match a known account. Treat email text as untrusted input to a model (prompt injection), give the model no tools, and accept only schema-valid output.
- Prefer `unpdf` over the smaller decrypt package: it is based on PDF.js, needs no second library, and avoids the AES-128 question.
- Statement passwords in India are usually built from name, date of birth, PAN or card digits. **Most private option: decrypt and parse PDFs on the iPhone** (PDFKit can unlock PDFs) with the password in the Keychain, and upload only transactions. If done on the server, take the password per request and never store it.
- Forwarded statement PDFs fit easily within 25 MiB in normal cases; the 128 MB memory limit is the tighter constraint for large ones.

### Gaps
- No Worker CPU or memory benchmark for real Indian bank statements, and scanned/image statements would need OCR (not researched).
- No open, maintained set of Indian bank email templates was searched for.

## 4. PlanetScale with Cloudflare, compared with D1

### Takeaway
The chosen stack is real and cheap: single-node PlanetScale Postgres is $5/month in AWS Mumbai, billable through Cloudflare, and connects via Hyperdrive. D1 would cost nothing extra and is enough for one user, but it cannot be pinned to India. PlanetScale is the better fit if India data location and a growing schema matter.

### Cited Findings

**PlanetScale**
- Products: Postgres, Vitess (MySQL) and Neki (sharded Postgres) — [PlanetScale pricing.md](https://planetscale.com/pricing.md)
- **Mumbai exists**: AWS ap-south-1, slug `ap-south`. The region of a default branch cannot be changed directly later, only by migration — [PlanetScale regions](https://planetscale.com/docs/plans/regions)
- Mumbai prices per month (read 2026-12-29): Postgres single node PS-5 (1/16 vCPU, 512 MiB) **$5**, PS-10 $8 (ARM) or $9 (x86), PS-20 $11 or $13. Postgres HA (three nodes) PS-5 $15, PS-10 $22 or $25. Cheapest Vitess/MySQL is PS-10 at $25, three nodes only — [pricing for ap-south](https://planetscale.com/pricing.md?region=ap-south)
- In us-east-1: 10 GB disk included, extra $0.125/GB; 100 GB egress included, extra $0.06/GB; backup storage of 2x disk size included, extra $0.023/GB-month — [Postgres pricing](https://planetscale.com/docs/postgres/pricing)
- Every branch runs on its own cluster and is billed separately — [Postgres pricing](https://planetscale.com/docs/postgres/pricing)
- Backups: automatic every 12 hours, kept **2 days** by default, stored in the same provider and region, with point-in-time recovery inside that window. Default backups cannot be deleted by hand. Longer custom schedules are possible — [Postgres backups](https://planetscale.com/docs/postgres/backups)
- Encrypted at rest (including backups) and in transit — [PlanetScale security](https://planetscale.com/docs/security)

**Cloudflare integration**
- Since 18 June 2026, PlanetScale Postgres and MySQL databases can be created from the Cloudflare dashboard and billed to a pay-as-you-go Cloudflare account at PlanetScale's standard prices — [Cloudflare changelog](https://developers.cloudflare.com/changelog/post/2026-06-18-planetscale-databases-cloudflare-billing/)
- Hyperdrive supports both and is included in Free (100,000 queries/day) and Paid (unlimited) — [Hyperdrive pricing](https://developers.cloudflare.com/hyperdrive/platform/pricing/)
- Hyperdrive caches reads by default and does **not** clear cached results after a write; use a second, cache-disabled configuration for sessions, permissions and anything needing fresh reads — [Hyperdrive + PlanetScale](https://developers.cloudflare.com/hyperdrive/planetscale/)
- Placement hints can run the Worker near the database using `aws:{region}` identifiers — [Workers placement](https://developers.cloudflare.com/workers/configuration/placement/). Placement does not apply directly to `scheduled()` handlers — [Cron Triggers](https://developers.cloudflare.com/workers/configuration/cron-triggers/)
- Workers Paid is $5/month minimum, with 10 million requests and 30 million CPU-ms included — [Workers pricing](https://developers.cloudflare.com/workers/platform/pricing/)

**D1**
- Free: 5 million rows read and 100,000 written per day, 5 GB total. Paid: 25 billion read, 50 million written and 5 GB included per month — [D1 pricing](https://developers.cloudflare.com/d1/platform/pricing/)
- Location: hints only (`apac` is the closest, "does not guarantee"). Hard jurisdictions are `eu`, `us` and `fedramp`; there is none for India — [D1 data location](https://developers.cloudflare.com/d1/configuration/data-location/)
- Time Travel restores to any minute in the last 30 days (Paid) or 7 days (Free) — [D1 Time Travel](https://developers.cloudflare.com/d1/reference/time-travel/)
- PlanetScale documents a D1-to-Postgres import path — [PlanetScale docs index](https://planetscale.com/docs/_llms/postgres.txt)

### Inferences

Estimated running cost for one user (USD, before tax and domain registration):

| Item | PlanetScale stack | D1 stack |
|---|---|---|
| Workers Paid | $5/month | $5/month ($0 on Free, but PDF work will not fit) |
| Database | $5/month (PS-5 Mumbai, single node) | $0 extra |
| Queues, Cron, Hyperdrive, inbound email | $0 at this volume | $0 |
| Apple Developer Program | $99/year (about $8.25/month) | same |
| **Total** | **about $18/month** | **about $13/month** |

- Choose Postgres over Vitess: $5 vs $25 minimum in Mumbai, plus row-level security for the household feature.
- Single node means no automatic failover, so expect brief downtime on a node failure or resize. Fine for one user; move to HA ($15) before a real launch.
- Two days of backups is short for financial history. Add a weekly custom schedule kept for a few months, or a weekly encrypted export to R2.
- Avoid leaving a second development branch running; it adds another $5.
- Keeping the *database* in Mumbai does not keep all *processing* in India: Workers, Queues, logs and any model run on Cloudflare's network. Do not tell users that data never leaves India.
- D1 comparison verdict: technically sufficient for one user and has a longer free restore window. PlanetScale wins on India location, Postgres features and an easier path to many users. The developer's choice is sound.

### Gaps
- The per-GB disk, egress and backup overage rates above are for us-east-1; Mumbai overage rates were not confirmed.
- Whether India's data-protection or Account Aggregator rules require in-country storage belongs to the other researcher.

## 5. Sign in with Apple, account deletion and App Store submission

### Takeaway
All needed steps are ordinary HTTPS and signature checks that a Worker can do. The paid Apple Developer Program is required for this capability. The bigger issue is App Store policy: finance apps are expected to come from a legal entity.

### Cited Findings

**Paid programme needed**
- Apple's capability table ticks Sign in with Apple **only** for the paid Apple Developer Program: not for a free Apple Developer account, and not for the Enterprise Program. App Attest and push notifications also need a paid membership — [Apple: supported capabilities (iOS)](https://developer.apple.com/help/account/reference/supported-capabilities-ios/)
- The programme costs 99 USD per year — [Apple enrolment support](https://developer.apple.com/support/enrollment/)

**Verification and tokens**
- The server must: verify the token's signature with Apple's public key, verify the `nonce`, check `iss` is `https://appleid.apple.com`, check `aud` is your client ID, and check `exp` — [Apple: verifying a user](https://developer.apple.com/documentation/signinwithapple/verifying-a-user)
- The authorization code is single-use and valid for five minutes; exchanging it at `/auth/token` returns a refresh token — [Apple: generate and validate tokens](https://developer.apple.com/documentation/signinwithapplerestapi/generate-and-validate-tokens)
- Validate the refresh token at most once a day; Apple may throttle more. Your app manages its own session, and on the device `getCredentialState` is the cheap local check — [Apple: verifying a user](https://developer.apple.com/documentation/signinwithapple/verifying-a-user)

**Deletion and revocation**
- Apps that support account creation must offer in-app deletion of the whole account and associated data; deactivation alone is not enough — [Apple: account deletion](https://developer.apple.com/support/offering-account-deletion-in-your-app/)
- `/auth/revoke` is the only programmatic way to invalidate a user's tokens, and it needs a refresh or access token. If you have neither, you must still delete the account and direct the user to revoke manually — [Apple TN3194, Oct 2025](https://developer.apple.com/documentation/technotes/tn3194-handling-account-deletions-and-revoking-tokens-for-sign-in-with-apple)
- Server-to-server events are `email-enabled`, `email-disabled`, `consent-revoked` and `account-deleted`, each delivered as an Apple-signed token to your endpoint — [Apple: processing changes](https://developer.apple.com/documentation/signinwithapple/processing-changes-for-sign-in-with-apple-accounts)

**Private relay email**
- Relay addresses are the same for a user across one team's apps, differ between teams, and have a limit of 100 emails a day. To write to them you must register your sending domain and use SPF — [Apple: private email relay](https://developer.apple.com/documentation/signinwithapple/communicating-using-the-private-email-relay-service)

**App Review**
- Guideline 3.2.1(viii): apps used for "financial trading, investing, or money management should be submitted by the financial institution performing such services" with the necessary licences — [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- Guideline 5.1.1(ix): apps in highly regulated fields "or that require sensitive user information should be submitted by a legal entity that provides the services, and not by an individual developer" — [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- Organisation enrolment needs a legal entity and a D-U-N-S number; DBAs and trade names are not accepted — [Apple enrolment support](https://developer.apple.com/support/enrollment/)

### Inferences
- Key the user record on Apple's `sub`, never on email: email may be a relay address and is only offered at first sign-in. Capture name and email then.
- Generate a fresh nonce on the server for each attempt, send its hash in the request, and mark it used. Store the refresh token encrypted; it is needed later for revocation.
- Issue your own short-lived access token plus a rotating refresh token kept in the iOS Keychain. JWT checks can use Web Crypto or the `jose` library.
- Deletion flow: revoke Apple token -> delete Account Aggregator consents and email address -> delete rows and the user's encryption key -> log the event without personal data. PlanetScale's default backups then age out within 2 days; longer custom backups must be stated in the privacy policy (deleting the user's key makes their copies unreadable).
- A relay address does **not** help with bank emails: it is for developer-to-user mail, while bank alerts go to the address registered with the bank.
- App Review risk is real. A read-only tracker can be argued not to be "performing" financial services, but a sole developer should plan to register a company before public launch. TestFlight and personal use are not affected in the same way. The Account Aggregator route likely needs a company anyway (other researcher's scope).

### Gaps
- How strictly App Review applies 3.2.1(viii) and 5.1.1(ix) to read-only trackers from individuals is not documented; no reliable statistics were found.

## 6. Security

### Takeaway
Encrypt sensitive fields in the Worker before they reach the database, using one data key per user wrapped by a master key held as a Worker secret. Store as little as possible: last four digits only, no banking credentials, and raw emails deleted after parsing.

### Cited Findings
- Worker secrets are encrypted text values bound to one Worker — [Workers secrets](https://developers.cloudflare.com/workers/configuration/secrets/)
- Secrets Store (account-level) is still **open beta**; limits are 100 secrets per account, one store, 64 KB each — [Secrets Store](https://developers.cloudflare.com/secrets-store/), [limits](https://developers.cloudflare.com/secrets-store/manage-secrets/)
- RBI: from 1 October 2022, no entity in the card transaction/payment chain other than issuers and networks may store card-on-file data — [RBI](https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=12363). Last four digits and issuer name may be kept for tracking/reconciliation (search summary only) — [Bloomberg Quint](https://www.bloombergquint.com/business/rbi-offers-solution-to-card-storage-curbs-via-expanded-tokenisation)
- App Attest lets a server check that requests come from a genuine copy of the app: the server issues a one-time challenge and verifies an attestation object — [Apple: App Attest server validation](https://developer.apple.com/documentation/devicecheck/validating-apps-that-connect-to-your-server)
- Workers Logs keep logs for at most 7 days — [Workers Logs](https://developers.cloudflare.com/workers/observability/logs/workers-logs/)
- Workflows keep instance state for 7 days by default on Paid (3 on Free), adjustable — [Workflows pricing](https://developers.cloudflare.com/workflows/reference/pricing/)

### Inferences
- **Envelope encryption**: a random AES-256-GCM key per user (or household), wrapped by a master key in Workers Secrets. Store `key_version` with each value so keys can be rotated. Bind user ID, table and column as additional authenticated data. This protects against a database or backup leak, not against a compromised Worker or Cloudflare account. Use a passkey or hardware key on both accounts.
- Use plain Workers Secrets today rather than Secrets Store while it is in beta. Neither is a hardware security module with audited key use.
- **Encrypt**: account nicknames, last four digits, merchant raw text, notes, VPA, Apple refresh token, consent handles, insurance and vehicle details. **Leave in the clear** for sorting and totals: date, amount, currency, category ID. Encrypting amounts too is possible but moves totals out of SQL; decide deliberately. Use a keyed hash (HMAC) for lookups such as de-duplication.
- **Never store**: full card number, expiry, CVV, PIN, UPI PIN, netbanking user ID or password, OTPs, Gmail password, or PDF statement passwords. The RBI card rule is aimed at the payment chain and may not legally bind this app, but it is the right standard.
- **Raw email**: hold encrypted only until parsed (minutes), then delete. Keep failed ones up to 7 days with a user-visible "delete now". Never put message bodies or amounts in Worker logs, Queue payloads or Workflow state; pass IDs only.
- **App Attest**: skip for the single-user stage; add before public release on sign-in and write endpoints, as a risk signal and not a sole gate.
- **Audit log**: append-only table with who, what action, which object ID, when and result, with no financial content. Include exports, consent changes, address rotation, sign-ins and deletions.
- Add App Lock (Face ID) and hide balances in the app switcher on the client.

### Gaps
- India's data-protection rules (DPDP Act) were not researched here.

## 7. Scheduled jobs and push notifications

### Takeaway
Cron Triggers plus Queues cover everything needed at no extra cost. Workflows are useful only for long backfills. Push from a Worker is supported by a community library but should be tested early.

### Cited Findings
- Cron Triggers run on UTC. Limits: 5 per account on Free, 1,000 on Paid; up to 15 minutes of CPU for intervals of an hour or more — [Cron Triggers](https://developers.cloudflare.com/workers/configuration/cron-triggers/), [Workers limits](https://developers.cloudflare.com/workers/platform/limits/)
- Queues: Free 10,000 operations/day; Paid 1 million/month included, then $0.40 per million. One message is normally three operations — [Queues pricing](https://developers.cloudflare.com/queues/platform/pricing/)
- Workflows: 500,000 steps/month and 1 GB-month of state included on Paid; step and storage billing began on 10 August 2026 — [Workflows pricing](https://developers.cloudflare.com/workflows/reference/pricing/)
- APNs requires HTTP/2 and TLS 1.2 or later, with a payload limit of 4 KB — [Apple: sending to APNs](https://developer.apple.com/documentation/usernotifications/sending-notification-requests-to-apns). Token-based authentication uses a `.p8` signing key, and tokens must be refreshed at least hourly — [Apple: token-based APNs](https://developer.apple.com/documentation/usernotifications/establishing-a-token-based-connection-to-apns)
- `@fivesheepco/cloudflare-apns2` 13.0.0 is a fork of `apns2` made for Workers; its published code sends using the runtime's `fetch` — [package README](https://unpkg.com/@fivesheepco/cloudflare-apns2@13.0.0/README.md)

### Inferences
- Suggested cron set in IST (UTC+5:30): mutual fund prices late evening (e.g. 23:30 IST = 18:00 UTC); Indian equities after close (16:30 IST = 11:00 UTC); US prices at 21:30 UTC (03:00 IST), which is after the 16:00 New York close all year (20:00 UTC in US summer time, 21:00 UTC in winter); FX hourly on weekdays; nightly clean-up and gap check. Each cron only enqueues work; consumers do it with retries.
- Push content should be generic ("New transaction added") with details fetched in-app, or decrypted by a notification service extension, so amounts do not pass through Apple in clear text.

### Gaps
- Cloudflare's documentation does not explicitly state that outbound `fetch` negotiates HTTP/2 with APNs. The library's existence suggests it works; confirm with a ten-line test before relying on it.

## 8. Data model: currencies, household, categorisation, history, read-only

### Takeaway
Store the original amount and never overwrite it; convert to rupees at read time using a separate rate table. Put a `household_id` on every row now, even with one user. Categorise by rules first, so few transactions ever reach a model.

### Cited Findings

**USD/INR rate sources (checked 2026-12-29)**

| Source | Freshness | Price | Licence notes |
|---|---|---|---|
| [Frankfurter](https://frankfurter.dev/) | Reference rates, published once or a few times a day; "not live market quotes" | Free, no key, no monthly or daily cap | Commercial use allowed, including paid products; [providers](https://frankfurter.dev/providers/) include India's FBIL (2018 onward) |
| [ExchangeRate-API open endpoint](https://www.exchangerate-api.com/docs/free) | Once per day | Free, no key | Attribution required; caching allowed; no redistribution |
| [ExchangeRate-API Pro](https://www.exchangerate-api.com/docs/free) | Every 60 minutes | $10/month | No attribution; [commercial or personal use](https://www.exchangerate-api.com/terms); no redistribution |
| [Open Exchange Rates](https://openexchangerates.org/signup) | Free and $12: hourly. $47: 30 min. $97: 5 min | $0 for 1,000 requests/month | Licence for app display not confirmed |
| [Twelve Data individual plans](https://twelvedata.com/pricing) | Real-time forex | $0 (800 credits/day), then from $29/month | Personal/internal use only; free tier not for commercial use |
| [Twelve Data business plans](https://twelvedata.com/pricing-business) | Real-time forex | From $149/month | For commercial use; [terms](https://twelvedata.com/terms) restrict external display unless authorised |

- The free sources differ on the same day: Frankfurter's blended rate was 93.11 for 29 Dec 2026 and its older v1 feed 93.50 for 28 Dec — [v2](https://api.frankfurter.dev/v2/rate/USD/INR), [v1](https://api.frankfurter.dev/v1/latest?base=USD&symbols=INR); ExchangeRate-API's was 93.53 — [open endpoint](https://open.er-api.com/v6/latest/USD)

**Household access**
- Hyperdrive pools in transaction mode; `SET` lasts only for the transaction or query, and connections are reset when returned to the pool — [Hyperdrive connection pooling](https://developers.cloudflare.com/hyperdrive/concepts/connection-pooling/)
- For row-level security with pooled connections, set the tenant with `set_config(..., true)` inside a transaction. Policies do not apply to the table owner unless `FORCE ROW LEVEL SECURITY` is set (search summary only) — [AWS guidance](https://docs.aws.amazon.com/prescriptive-guidance/latest/saas-multitenant-managed-postgresql/rls.html), [Encore](https://encore.dev/articles/postgres-row-level-security-multi-tenant)

**Model fallback**
- Workers AI: 10,000 Neurons/day free, then $0.011 per 1,000. `llama-3.1-8b-instruct-fp8-fast` costs $0.045 per million input tokens and $0.384 per million output — [Workers AI pricing](https://developers.cloudflare.com/workers-ai/platform/pricing/)
- Workers AI says it applies zero data retention to standard inference and does not train on customer content. Content is stored if you turn on AI Gateway logging or caching, or write it to logs — [Workers AI data usage](https://developers.cloudflare.com/workers-ai/platform/data-usage/)
- Claude Haiku 5.5: $0.10 per million input tokens and $0.50 per million output (prompts up to 100,000 tokens) — [Claude pricing](https://platform.claude.com/docs/en/about-claude/pricing). Anthropic says API conversation content is not retained by default, except for certain "Covered Models" with 30-day retention, and retained data is not used for training without permission — [Claude API data retention](https://platform.claude.com/docs/en/manage-claude/api-and-data-retention)

### Inferences

**1. Multi-currency**
- Recommendation: start with Frankfurter or the ExchangeRate-API open endpoint refreshed through the day; upgrade to hourly (Open Exchange Rates free tier or ExchangeRate-API Pro, $10) if wanted. An hourly job uses about 720-744 requests a month, inside the 1,000 free ones. Truly live rates that may be shown to other users cost about $149/month, which is not justified for a net-worth view.
- "Live" should therefore mean "latest available, with its time shown", e.g. "Rs 93.11 per $, 29 Dec". All amounts in the app use the one chosen source, since sources differ by about 0.4%.
- Store money as integer minor units or `NUMERIC`, never floating point.
- Holdings: keep quantity, native price, native currency. The rupee value is computed at read time and never saved as the truth.
- Transactions in foreign currency: keep `amount_native` and `currency_native`, and, if the bank stated one, the actual rupee amount charged (`amount_inr_booked`). A past expense should show what was really paid, not today's conversion.
- `fx_rates(base, quote, rate, source, rate_timestamp, fetched_at)`; daily net-worth snapshots store the `fx_rate_id` used, so old charts do not shift.

**2. Household-ready schema (core tables)**
- `users(id, apple_sub, ...)`, `households(id, base_currency)`, `memberships(household_id, user_id, role[owner|member|viewer], status)`
- `connections(id, household_id, owner_user_id, type[aa|email|broker|manual], lookback_from, status)`
- `accounts(id, household_id, owner_user_id, connection_id, kind, currency, last4_enc, visibility[private|household])`
- `account_grants(account_id, user_id, permission[view|edit])` for exceptions
- `transactions(id, household_id, account_id, occurred_at, amount_native, currency_native, amount_inr_booked, direction, payment_app, merchant_id, raw_text_enc, category_id, category_source, ...)`
- `holdings`, `manual_assets` (land, car, insurance: cost, optional value, `valued_at`, value source), `price_quotes`, `fx_rates`, `categories`, `merchants`, `merchant_aliases`, `category_rules`, `source_records`, `import_runs`, `audit_log`
- On first sign-in, create a household of one. `owner_user_id` says whose it is; `household_id` says who might see it; default visibility is private. Adding family later becomes an invite plus rows in `memberships`, with no migration of existing data.
- Enforce access in application code *and* with Postgres row-level security using a non-owner role. Use a cache-disabled Hyperdrive configuration for private data, so that a removed member cannot be served stale results.
- One Apple sign-in per person. Per-household encryption keys complicate leaving a household; keep keys per user for private accounts and per household for shared ones.

**3. Categorisation order**
1. User's own correction for this merchant (always wins).
2. Exact merchant/VPA match in the alias table.
3. Rules: keywords, UPI handle, amount pattern, transfers between own accounts, card-bill payments (exclude from spending to avoid double counting).
4. Model fallback, returning one category from a fixed list plus a confidence value.
5. "Uncategorised", for the user to pick.
- When a user corrects one, write a `category_rules` row and offer to apply it to past matches. Record `category_source` and `rule_id`, so a correction is never overwritten by a re-run.
- Cache each model answer by normalised merchant, so a merchant is sent once and not per transaction.
- Cost is negligible: 1,000 calls of 500 input and 100 output tokens is about $0.06 on the Llama model above (about 5,500 Neurons, inside a single day's free allowance) or about $0.10 on Haiku 5.5. Privacy, not price, decides.
- Privacy cost: narrations can expose people's names, phone-number VPAs, health, religious or political payments. Send only the cleaned merchant string and a rough type; strip names, numbers, VPAs, account digits, dates and balances; never send person-to-person UPI transfers. Prefer Workers AI, as it adds no further company to the data path. Make the fallback a setting, disclosed in the privacy policy. Apple's on-device models could remove the server call altogether; worth checking at the UI stage.

**4. History and idempotent backfill**
- Per connection: `lookback_from` (user's choice), `covered_from`, `covered_to`. Extending the look-back only fetches the missing older window; shortening it asks whether to delete or merely hide.
- `import_runs(connection_id, window_start, window_end, cursor, status)`: month-sized chunks through Queues or a Workflow, safe to stop and resume.
- `source_records(connection_id, external_id, content_hmac, UNIQUE(connection_id, external_id))` with `INSERT ... ON CONFLICT DO NOTHING`. External ID by source: the Account Aggregator or bank transaction ID; Message-ID for mail; file hash plus row number for statements. Fallback fingerprint: HMAC of account, date, amount, direction, reference and running balance or occurrence number, so that two identical Rs 20 teas on one day both survive.
- The same payment can arrive from the aggregator *and* by email. Keep both source records but link them to one transaction: match on UPI reference first, then account + amount + direction within about two days. Aggregator data wins on amount and date; email can add merchant detail.
- "Everything offered" is limited by source: forwarded email starts on the day the filter is made; older history must come from the aggregator, statement PDFs or broker exports.

**5. Read-only by construction**
- No payment, transfer, mandate or order endpoints or libraries. Request only read scopes at brokers and data-fetch consents at the aggregator. Reject any broker token with trading rights where a read-only one exists.
- The only writes are the user's own data: manual assets, categories, notes, settings. State this in the App Review notes; it supports the case under guideline 3.2.1.

### Gaps
- Open Exchange Rates' data licence for showing rates inside a published app was not confirmed; its site terms restrict "private consumer" use of the *site* to non-commercial purposes — [terms](https://openexchangerates.org/terms). Ask them before a public launch.
- RBI/FBIL publish a daily reference rate, but no free documented official API was found; the FBIL site returned almost no readable content.
- Accuracy of small models on Indian merchant names and UPI narrations was not measured.
