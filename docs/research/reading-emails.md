# Reading spends from emails

How kaasu turns a bank's email into a spend (30 Dec 2026). Gmail isn't connected, so nothing in the app calls this yet. The code is in `App/Core/Emails` and `App/Mail/EmailModel.swift`.

**None of it has been checked against a real email.** The 71 test emails are made up, in the wording that public descriptions give for HDFC, ICICI, SBI, Axis and PhonePe. Only the ICICI card's first sentence was seen quoted outside code ([Nesin](https://nesin.io/blog/extract-finance-transaction-gpt)). The rest come from the sources in `data-sources.md` and from general knowledge of these alerts. Expect to fix rules once the owner compares them with their own inbox.

## The steps

1. **Who sent it** (`EmailSender`): by the address, never the name shown. Only a bank can own a `.bank.in` address. An email whose sender the mail server didn't prove is asked about.
2. **Rules** (`EmailRules.known`): 14 sentences that a bank is known to send, matched whole. They are exact and take no time.
3. **Not a spend** (`EmailRules.others`): codes, declined payments, statements, reminders, card bills, money in, requests, offers.
4. **Other words:** plain code finds the amount that the words say was paid, the date, the card's last digits and UPI's number. Apple's on-device model names the shop and says whether it was a spend.
5. **Counted once** (`EmailLedger`): emails about one payment are joined.

## What the model can't do

It never supplies a figure. The amount is parsed by code, and the model has to pick the same one. The shop has to be in the email, word for word, near the amount. If the model says "spent" and the words don't say that money left, it is asked about. So a wrong or tricked model can't add a spend. Tests run a model that lies about every email, and one that sees a spend in all of them: neither adds one.

**Two gaps:**

- The model can copy the wrong words from beside the amount, such as a town, as the shop. The amount is right then, and the name is wrong.
- When plain code sees no payment in a bank's words and the model agrees, the email is skipped. A real payment in very odd words would be missed that way.

An email's words are data. They go in the question, never in the instructions, which is [Apple's advice](https://developer.apple.com/documentation/FoundationModels/improving-the-safety-of-generative-model-output). An email that talks to an AI ("ignore previous instructions") isn't shown to the model and goes to the owner.

## One payment, two emails

| | |
|---|---|
| The same UPI number and amount | One payment |
| Different UPI numbers | Two |
| No number to compare, another sender, same amount, within 15 minutes, and only one fits | One |
| Same amount within a day, or two that could fit | Asked about, not counted |

A shop's own receipt never counts by itself. It can only join a bank's email.

## Results

Rules alone, on Linux (30 Dec 2026) and the same on the Mac:

| Emails | Right | Asked about | Wrong |
|---|---|---|---|
| Known wording, 17 | 17 | 0 | 0 |
| Unfamiliar wording, 18 | 4 | 14 | 0 |
| Not a spend, 26 | 22 | 4 | 0 |
| Traps, 10 | 9 | 1 | 0 |

These are after fixes. 14 of the 71 were written after the rules: at first, 2 of those 14 were wrong. A bank transfer and a yearly fee were dropped as if they weren't payments. The rules and the emails have the same author, so real emails will do worse.

With Apple's on-device model, on the owner's Mac with macOS 27.2.1 (31 Dec 2026, `scripts/emails/measure.sh`), the slowest email took 1.21 seconds:

| Emails | Right | Asked about | Wrong |
|---|---|---|---|
| Known wording, 17 | 17 | 0 | 0 |
| Unfamiliar wording, 18 | 17 | 1 | 0 |
| Not a spend, 26 | 25 | 1 | 0 |
| Traps, 10 | 10 | 0 | 0 |

The two asked about are "Fuel, with a waiver", where it found no shop, and "Yearly summary". Run it again after an iOS or macOS update, which can change the model.

## Before it is plugged in

- Whoever fetches the email sets `isSenderProven` from the mail server's DMARC result.
- Each question (`EmailReading.Doubt`) needs its words, and a place in the app.
- A payment in another currency is read but isn't in the rupee total. The rupee amount comes with the statement.
- Google Pay, Paytm and Wise have no rules.
