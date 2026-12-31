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

Built on 30 Dec 2026 ("Lets do it", owner, on "Sorting spends into food, fuel, shopping and so on"):

- **The categories:** Food, Groceries, Fuel, Travel, Health, Shopping, Bills, Entertainment, Big purchase and Other. Fuel is the owner's word. Entertainment is proposed: films and streaming were under Other and Bills. A big purchase goes by its amount, so no shop is one.
- **Rules first** (`ShopRules`): known names, then a word such as "medicals". Instant, and the same on every iPhone.
- **Apple's on-device model** (`ShopSorter`) only for a shop the rules don't know. It can answer only with a category or "Unsure", which is Other. It is asked once a shop, and the answer is kept.
- **The owner's word** wins from then on, for every spend at that shop.
- **Kept** in one small file, like the added cards: locked with the iPhone, not in its backup, gone at Sign out (`ShopShelf`). It holds shop names, so it is treated as the owner's data.
- The model never adds up. Totals come from plain code.
- **Measured** on the owner's Mac (31 Dec 2026, macOS 27.2.1, 119 shop names): the rules had 52 of 53 right. The model had 35 of the other 66 right, 18 left as Other and 13 wrong. It doesn't know most Indian shops, so the rules got about 300 more names that day, and other ways of asking are to be measured (`scripts/shops`). A person's name that is also a shop's, such as Sangeetha, isn't a rule by itself.
- Salons are Health (proposed).
- **Three ways of asking, measured** (31 Dec 2026, 117 names): as the app asks now, 82 right and 12 wrong; with examples, 90 and 17; with examples and only the category, 87 and 13. The two lists don't agree on the best, and a wrong category is worse than Other, so a third list settles it (`names-third.txt`, which says how).
- **The menu that takes the owner's word isn't in builds 26 and 27** (31 Dec 2026). On the Mac each row's symbol drew as a yellow square with a red "not allowed" sign, and a tap opened nothing: the rows go through a `layerEffect` for the soft top and bottom, and SwiftUI can't draw a `Menu` inside one. For the build after, the symbols stay in the softened rows and the menus lie over them, outside the effect: each symbol says where it is (`SymbolPlaces`), and a clear menu is laid there, 4 points larger on every side (`CategoryMenus`). A row looks the same at rest, and the menu is still Apple's own. Written in a cloud session. On the Mac on 31 Dec 2026 it compiled as written and was seen: it opens from a row's symbol with the right kind ticked, the change shows on every row of that shop and stays after a relaunch, and a scroll or a swipe that starts on a symbol opens nothing.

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

So kaasu is sign-in, Connect Gmail, home, one details page, and maybe Settings. There are no separate Search and Needs review pages. Their files stay in the project, unused. The details page opens with a tap on a card in the wallet (see design.md).

## Search reads plain words (owner, 30 Dec 2026)

Asked what Apple's on-device model could do here, the owner picked three uses, one of them: "Searching in plain words, like 'food last week'."

How it works (proposed, 30 Dec 2026):

- It is the search already on a card's page, on that card's expenses. No new page and no new button. Whether it should look through every card is still a question for the owner.
- The words as they are come first. A shop's name is found at once, as before.
- When nothing has those words, plain rules read them (`App/Core/Search`): kinds of spend, shops, dates, amounts and refunds. "Shopping over 2000", "petrol in November", "10 to 20 Dec", "last 7 days". One wrong letter in a long word is forgiven.
- When the rules read everything but a few words, and have no kind or shop yet, those words alone go to the model on the iPhone: "pizza nights". It says which kind of spend they are, or none. That is half a second after the typing stops, for 3 seconds at most. An iPhone without Apple Intelligence has the rules alone. Since build 26 every iPhone has: "Search asks no model for now", below.
- The model gives no date, amount or shop. It did until 31 Dec 2026, when 20 phrases were tried on a Mac: 11 were right, and four of the rest came back with a kind or a month nobody had typed, which hides spends without a word.
- What can't be read is never left out in silence. "Diwali shopping", "start of December", "not food" and "the biggest" find nothing.
- A small line over the list says what was understood: "Shopping, over ₹2,000".
- "Last week" is the calendar's week, starting on the day the iPhone's settings say. "Past week" and "last 7 days" end today.

## Search asks no model for now (proposed, 31 Dec 2026)

The owner said yes to search in plain words with Apple's on-device model (above). Since build 26 only the rules answer, and the owner was told so with the build.

- **Why.** On the Mac, on 31 Dec 2026, 40 phrases were tried with the model that only names a kind of spend. 33 were right. Five came back with a kind that wasn't asked for: "ravi last month" showed November's food. A list like that leaves spends out without a word, which is worse than finding nothing. The model was to be switched off unless that count was near 0.
- **What the owner sees.** Words the rules can't read find nothing. "Tablets for my cold" was read by the model, and isn't now. The rules have more everyday words instead ("pizza nights", "laptop", "gas cylinder"), and only ones that mean one kind.
- **How.** One switch, `SpendSearcher.asksModel`. The model's code and its measure (`scripts/search/run.sh`) stay.
- **It comes back** when the model says "none" for words that name no kind of spend, on the same 40 phrases.
