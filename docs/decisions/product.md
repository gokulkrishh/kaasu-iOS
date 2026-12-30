# Decisions: Product

What kaasu shows and how it counts. Part of `docs/decisions.md`, the index. Oldest first, add new ones at the end.

## The app's name (owner, 29 Dec 2026)

kaasu (காசு), Tamil for coins or cash. Whether the name is free on the App Store hasn't been checked.

## One page, read-only, no budgets (owner, 29 Dec 2026)

Cards, bank accounts, all expenses including UPI, investments, land and car, and loans on one page. The app never pays or moves money.

## Currency (owner, 29 Dec 2026)

Rupees first. US holdings keep their dollar amount, converted live.

## Land and car (owner, 29 Dec 2026)

- The car's current value comes from the insurance policy. Proposed: label it an estimate.
- Land shows both the purchase price and an estimated value. Proposed: net worth counts the purchase price.

## Large purchases, loans and dues (owner, 29 Dec 2026)

Buying a car or land counts in that month's spending. Loans and card dues are included.

Proposed: show a large purchase as a separate part of the month's total. For a car bought on a loan, count the full price in the month of purchase and only the interest in later EMIs.

## What never counts as spending (proposed, 29 Dec 2026)

Card bill payments and transfers between the owner's own accounts.

## Categories are automatic (owner, 29 Dec 2026)

Proposed order: the owner's own corrections, a merchant list, rules, Apple's on-device model, then one tap.

## Family later (owner, 29 Dec 2026)

Not in version 1. The data model must allow for it.

## No company for now (owner, 29 Dec 2026)

Proposed: form one before the App Store, since Apple's guidelines expect one for an app like this.

## What adding by hand does (proposed, 29 Dec 2026)

Not in the app for now: "No Add for now", below. Kept for when it comes back.

- **Expense:** goes in its month's total. Paid in cash, it also comes off the cash that was counted, from that day on.
- **Cash:** shown under Things you own. Counting the same place again replaces the old count.
- **Car:** worth what it is insured for, or what was paid until that is known.
- **Land:** counted at what was paid, with the estimate beside it.
- **Loan:** comes off net worth. Working out what is left after each EMI comes with the server, so the sheet doesn't promise it.
- **Not kept yet:** what is added is cleared when the app closes, and the sheet says so.

Open: an expense added by hand and then read from an email would count twice. The server has to match them.

## No Add for now (owner, 29 Dec 2026)

"No need for add screeens for now", "remove it". The Add button, its sheet and the rules behind it are out of the app. They are in git history, up to commit 24a5640. So cash, cash expenses, and new cars, land and loans can't be entered yet. The review question whose answer was "Add by hand" is gone too.

## Few screens (owner, 30 Dec 2026)

"We don't want too many screens. Uh, Login, connecting, home page, details page. That's it. Maybe settings."

So kaasu is sign-in, Connect Gmail, home, one details page, and maybe Settings. There are no separate Search and Needs review pages. Their files stay in the project, unused. The details page is drawn for the owner to approve before it is built, and until then a tap on a card opens nothing.
