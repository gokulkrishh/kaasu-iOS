# Report

## The README's steps, from a fresh clone (31 Dec 2026)

main at 4a29535 (e6a0392 plus the README; no app code differs). XcodeGen and the Metal Toolchain were already on this Mac, so those two steps were not tried. `xcodegen generate` and the README's build command pass. The app opens on home with made-up data, and with `-sampleCard` add card opens on the made-up card, reads it and offers Add to wallet.

One difference: with more than one Simulator open, `booted` may pick another one, so this run used the Simulator's id.

readme-film.mp4: 16 seconds, one take, iPhone 17 Pro at 9:41. The cards fall on the first screen, the app is started again with the arguments, then home, the wallet opening, a card's page and a swipe to the next card. The Simulator's home screen shows for a moment at the restart.

**Not looked at:** add card through a real camera, and anything of the queue on an iPhone.

## Latest: build 27 is ready, and the work queued after it (31 Dec 2026)

**Build 27** (dc38b6f): build 26 plus the fix for the wrong card being removed. Lint clean, 269 tests pass, Simulator and iPhone builds pass, signed. Not installed: the iPhone still has build 26.

**The queue** (2f1a2df): lint clean, 275 tests pass, the Simulator build and an unsigned iPhone Release build pass. Nothing of it is on the iPhone. Seen on an iPhone 17 Pro and an iPhone SE Simulator, made-up data only. No code was changed on the Mac.

**Right**
- Category menu: opens from a row's symbol with the right one ticked, the change shows on home and stays after a relaunch, and a scroll or a swipe that starts on a symbol opens nothing. queue-category-changed.jpg
- Home, wallet open, at the list's end: the "Recent activity" title is in full ink with 4 and 5 cards and on the small iPhone. Opening and closing, no dues row crosses the title. queue-home-end-4.jpg, queue-home-end-5.jpg, queue-home-end-small.jpg, queue-home-4.mp4, queue-home-5.mp4, queue-home-small.mp4
- A swipe from far down a card's list: with Reduce Motion it fades out and in with no glide, without it the glide is as before. queue-card-reduce-motion.mp4, queue-card-glide.mp4
- The coin rolls in once the page is still. queue-coin.mp4
- The Gmail slider closes to its circle and draws its tick on the small iPhone. queue-gmail-small.mp4
- Settings' glass after Disconnect Gmail. queue-after-disconnect.jpg
- With the bin's question open, Back and the swipe from the left edge only close the question. Nothing is removed.
- A wallet with one card, in a throwaway copy with one made-up card: closed, open, its page and Connect Gmail. queue-one-card.jpg

**Add card's privacy check.** 14 made-up cards: the twelve, "busy" among them, and the hills and the rings. No number, date or holder's name is left on any kept picture, read by machine at 12 settings and four turns, and by eye. The check ran on the Mac with the app's own code, not in the iPhone's camera. queue-read-again.txt, queue-hills-rings-busy.jpg (photo left, kept right), queue-kept-others.jpg
- The rings are whole but for two small marks at the left edge. The hills have soft smudges under the sun and along the ridges.
- The two grey bars on two of the others are in the test pictures themselves.
- RuPay is no longer taken for the bank, and name-above and turn180 are named just "Platinum".

**Small things, none changed**
- Tamarind, Voyager and Summit get no name, and the word is wiped from the picture. The model did answer with the right name each time, and the rules left it out.
- With 5 cards on the 17 Pro home shows 4 spends, and 2 on the small iPhone: only rows that fit whole are shown.
- VoiceOver says "Open wallet, 1 cards" with one card.
- On Connect Gmail an added card shows the blue Millennia picture until Gmail is connected, then its own. In the wallet's notch the colour changes as it connects.

**Shop names, third list** (111 names; queue-shops.txt, beside build26-shops.txt). The rules know 23 and get all 23 right. The model on the other 88: as the app asks now 52 right, 15 wrong; with examples 61 right, 16 wrong; with examples and only the category 60 right, 12 wrong, and the fastest at 0.44 s each.

## Build 26, on the iPhone (31 Dec 2026)

Head 2259ed0, pushed to claude/project-thread-egqr1m as a fast-forward from 8c9a22f. Lint clean, 269 tests pass, Simulator and iPhone builds pass. Build 26 is on the iPhone 17 Pro, read back as 0.1.0 26. kaasu was no longer on that iPhone before the install (build 25 had been), so this is a fresh start there: nothing added earlier is kept. Seen on an iPhone 17 Pro and an iPhone SE Simulator with made-up data, not yet by eye on the iPhone.

**A fault in build 26: the wrong card can be removed.** Tap the bin, Confirm, and swipe to another card within about half a second. If that is another added card, that one is deleted. If it is a bank's card, nothing is deleted. Without a quick swipe the right card goes. Cured on claude/egqr1m-remove-fix (f233658, on 2259ed0), not on the iPhone: seen right with a swipe to an added card, a swipe to a bank's card, Back right behind Confirm, and Confirm while the coin rolls. 269 tests pass, lint clean, Simulator build passes. A Confirm tapped while the question is still opening is not heard, and the question stays: that is iOS's.

**Changed on the Mac, on top of the coin and its vel.** Search asks no model, only the rules (ffdd65f). The open wallet's list ends clear of the home indicator (d03a56f). The category menu is off (63bfdf0). A search could crash the app when typing stopped at "over"; cured, with a test (2699121).

**Pictures**
- build26-home-closed.jpg, build26-home-open.jpg: right. Recent activity shows in both.
- build26-home-open-end.jpg: right. The last row is 41 points above the bottom. Known: the upper half of the "Recent activity" title is a little dim there; softTop left as it is.
- build26-home-five.jpg: right, five cards, four dues rows and part of the fifth.
- build26-home-film.mp4: opening, scrolling, closing while scrolled, opening, closing. Smooth, no jump. Small: for about 0.1 seconds a fading dues row crosses the moving "Recent activity" title.
- build26-card-page.jpg, build26-card-search.jpg, build26-search-rules.jpg: right.
- build26-coin.jpg, build26-coin-vel.jpg, build26-coin-film.mp4: right. Small: the coin starts while the page is still sliding in, so it is cut at the page's left edge for a moment.
- build26-category-menu-fault.jpg: the fault, before the menu was turned off. Yellow signs instead of symbols, and a tap opened nothing: a Menu can't be drawn inside the list's blur.
- build26-card-remove.jpg, build26-card-remove-middle.jpg: right. A tap elsewhere keeps the card. Confirm brings the next card forward, the page stays, the picture's file is gone, and the wallet has one fewer after a relaunch.
- build26-gmail-failed.jpg: right. The logo stays inside the track.
- build26-small-home-end.jpg, build26-small-dues.jpg, build26-small-card.jpg, build26-small-coin.jpg: right. A dues row puts its card down.
- Reduce Motion: home only fades. The coin lies there at once and a tap fades it to the vel. The page itself still slides in, which is iOS's own push.

**The privacy check** (build26-kept-*, build26-photos-all.jpg, build26-read-again.txt), on 8c9a22f: nothing readable was left on the twelve kept pictures. Known: patches on a patterned or photographic card can be seen.

**Search by the model** (build26-search.txt): 19 of 20 on the first list, 14 of 20 on the new one with 5 filters nobody asked for. That is why it is off.

**After the install**
- Shop names (build26-shops.txt), 117 names the rules don't settle or that were left out for the test: as the app asks now, 82 right and 12 wrong; with examples, 90 right and 17 wrong; with examples and only the category, 87 right and 13 wrong. The rest were left as Other, or had no answer (one each for the last two). About half a second a name. The rules alone, on names they had not seen: 26 of 28 right. "sree ganesh auto gas" and "music academy madras" went to Bills.
- The two parked fixes, on claude/egqr1m-parked-26 (26e6c9a, on 2259ed0), not in build 26. parked-next-list.mp4 and parked-next-list-small.mp4 (small iPhone): after a swipe on a page scrolled down, the next card's list comes in at its first row and goes down with the page, with no hop. parked-long-name-small.jpg: on the small iPhone "Saravana Bhavan" is cut in build 26 (left) and whole with the fix (right). parked-long-name.jpg shows the fix alone. Wrong there: with Reduce Motion the lists fade, but the page then still glides to its top. 269 tests pass, lint clean, Simulator build passes.
- Seen later, right: the left-edge swipe goes back; Back with the question open only closes the question; the coin draws nothing once still; Sign out; Connect Gmail with Reduce Motion, where the three cards come up one by one without sliding; Reduce Transparency on home and the card page; Add card's button from "Reading card" to "Processing" to "Add to wallet", about 13 seconds from the second side to the finished card in the Simulator, with the network left to add by hand.

**Not looked at:** a wallet with one card, or an added card as the only one: the made-up data always has the bank's three.

## Before that: the night's cloud work on a screen, stopped partway (31 Dec 2026)

Head 012ee93 on claude/project-thread-egqr1m. Lint clean, Simulator build passes with no warning. 249 tests pass on 0c24da1; they were not run again after 012ee93, which touches no file in App/Core. Nothing new is on the iPhone: it still has build 25. Nothing is running. Seen on an iPhone 17 Pro Simulator unless it says otherwise.

**Home.** The wallet's bottom edge is about 489 points down (488 asked). The three sums are on the same pixels open and closed, and the fifth row ends above the home indicator. A tap under "Card dues" puts the card down, and closing the wallet forgets it. The two lists are never readable at once. Hidden amounts are stars in every row. The small iPhone, wallet open: three rows. Pictures: home27-closed.jpg, home27-open.jpg, home27-tucked.jpg, home27-hidden.jpg, home27-small.jpg, home27-opening.jpg.

**The launch, cured (0c24da1).** Two wallets were seen while iOS faded its launch picture. Then the wallet stood still in front of the sums and jumped. It now waits 0.2 seconds, and the figures wait for it. Three launches filmed clean. Home is whole about 0.6 seconds later than before. Picture: home27-launch.jpg.

**Disconnect Gmail and Sign out, cured (012ee93).** The wallet came down first, as asked, but then the screen was black for about 0.1 seconds: a NavigationStack empties the moment it is taken away, so home can't fade. The next page now comes at once with its wallet in the same place, and its words fade in. After Sign out from home the first screen's wallet is closed from the start. Left: on Connect Gmail the Settings button's glass forms again, over about a third of a second. Pictures: home27-disconnect.jpg, home27-sign-out.jpg.

**Connect Gmail.** Blue follows the knob, the track closes to a circle with the spinner, and the tick is drawn from its leading side. One wallet in every frame to home, and it glides up once that page has gone. A failure opens the circle, sends the knob back and brings the cards up. As the track closes, the logo is left outside it for about 0.1 seconds while it fades. That is what the decision says, but it can be seen. Pictures: home27-hand-over.jpg, gmail27-failed.jpg.

**Not looked at:** four and five cards, a standing card opening its page and coming back, Reduce Motion, the small iPhone beyond one picture, "nothing private" on the made-up cards, the card page's bin, add card, the category menu and search in the app.

**The measures** (macOS 27.2.1), whole:

Shops
```
ProductName:		macOS
ProductVersion:		27.2.1
BuildVersion:		26B131
MODEL VIDYARTHI BHAVAN	Food -> Other
MODEL SUKKUBHAI	Food -> Other
MODEL IBACO	Food -> Other
MODEL SOCIAL INDIRANAGAR	Food -> Other
MODEL PAZHAMUDHIR NILAYAM	Groceries -> Food
RULES WAYCOOL FOODS SUNNY BEE	Groceries -> Food
MODEL MODERN BAZAAR	Groceries -> Shopping
MODEL TENDERCUTS	Groceries -> Food
MODEL SRI VENKATESWARA AGENCIES HPCL	Fuel -> Other
MODEL COCO THIRUVANMIYUR	Fuel,Other -> Food
MODEL LEMON TREE HOTELS	Travel -> Food
MODEL GINGER HOTEL OMR	Travel -> Food
MODEL CLUB MAHINDRA	Travel -> Other
MODEL BOUNCE INFINITY	Travel,Shopping -> Other
MODEL MIOT INTERNATIONAL	Health -> Shopping
MODEL NAIDU HALL	Shopping -> Food
MODEL GIRIAS INVESTMENT	Shopping -> Other
MODEL SATHYA AGENCIES	Shopping -> Other
MODEL RATHNA STORES	Shopping -> Groceries
MODEL ODYSSEY INDIA	Shopping -> Other
MODEL PETER ENGLAND	Shopping -> Other
MODEL JOYALUKKAS INDIA	Shopping -> Food
MODEL FERNS N PETALS	Shopping -> Other
MODEL NATIONAL ELECTRICAL AND HARDW	Shopping -> Groceries
MODEL BLACKBERRYS	Shopping -> Other
MODEL WAKEFIT INNOVATIONS	Shopping -> Health
MODEL MY GATE SOCIETY MAINTENANCE	Bills -> Other
MODEL CHENNAI CORPORATION PROPERTY	Bills -> Other
MODEL DREAM11	Entertainment -> Other
MODEL SUN NXT	Entertainment -> Other
MODEL VGP UNIVERSAL KINGDOM	Entertainment -> Other
MODEL PAYTM INSIDER	Entertainment -> Bills
Rules: 52 of 53 right.
Model, on names the rules don't know: 35 of 66 right, 18 wrongly left as Other.
Together: 87 of 119.
Time for one: 0.58 s on average, 2.08 s at most.
exit 0
```
Search
```
right  pizza nights last month: Food, November, wanted Food, November. 1,947 ms
right  grocries last week: Groceries, 21 to 27 Dec, wanted Groceries, 21 to 27 Dec. 1,367 ms
right  swiggy last week: Swiggy, 21 to 27 Dec, wanted Swiggy, 21 to 27 Dec. 1,337 ms
WRONG  zomato orders in november: Food, Zomato, November, wanted Zomato, November. 1,378 ms
right  uber rides: Travel, Uber, wanted Travel, Uber. 1,367 ms
right  spectacles last month: Health, November, wanted Health, November. 1,344 ms
WRONG  sports stuff: nothing, wanted Shopping. 1,355 ms
right  tablets for my cold: Health, wanted Health. 1,318 ms
right  filled the tank in december: Fuel, December, wanted Fuel, December. 1,395 ms
WRONG  diwali shopping: nothing, wanted Shopping. 1,311 ms
WRONG  last few days: Food, wanted 27 to 29 Dec. 1,381 ms
right  vacation bookings in november: Travel, November, wanted Travel, November. 1,315 ms
WRONG  series and films last month: nothing, wanted Entertainment, November. 1,320 ms
right  things for the house this month: Shopping, December, wanted Shopping, December. 1,328 ms
WRONG  a few hundred on veggies: nothing, wanted Groceries. 1,345 ms
WRONG  spends of a couple thousand or more: Groceries, November, over ₹2,000, wanted Over ₹2,000. 1,412 ms
WRONG  decathalon last month: Shopping, November, wanted nothing. 1,393 ms
right  big spends this month: nothing, wanted nothing. 1,275 ms
WRONG  start of december: Groceries, December, wanted nothing. 1,392 ms
right  hello there: nothing, wanted nothing. 1,353 ms
11 of 20 right. Each time has the half second the app waits after the last letter.
exit 0
```
Bank emails
```
Rules alone, of 71 made-up emails:
  known: right 17, asked 0, wrong 0
  unfamiliar: right 4, asked 14, wrong 0
  notSpend: right 22, asked 4, wrong 0
  trap: right 9, asked 1, wrong 0
  The slowest took 0.00 s.

asked | Fuel, with a waiver | review(Optional(measure.EmailSpend(amount: measure.EmailAmount(minorUnits: 200000, currency: "INR"), direction: measure.EmailSpend.Direction.spent, shop: nil, day: measure.Day(year: 2026, month: 12, day: 24), isDayPrinted: true, received: 2026-12-24 04:01:00 +0000, digits: Optional("2210"), reference: nil, isUPI: false, stamp: nil, source: measure.EmailSender(kind: measure.EmailSender.Kind.bank, name: "ICICI Bank"), reader: measure.EmailSpend.Reader.rules, emails: ["Fuel, with a waiver"])), Set([measure.EmailReading.Doubt.noShop, measure.EmailReading.Doubt.unfamiliar]))

asked | Yearly summary | review(nil, Set([measure.EmailReading.Doubt.unfamiliar]))

With the model, of 71 made-up emails:
  known: right 17, asked 0, wrong 0
  unfamiliar: right 17, asked 1, wrong 0
  notSpend: right 25, asked 1, wrong 0
  trap: right 10, asked 0, wrong 0
  The slowest took 1.21 s.

exit 0
```

## Before that: build 25, the scanner, Connect Gmail and one card a swipe

Head 81f9ffb. Lint clean, 167 tests pass, built for the Simulator and the iPhone. Build 25 is on the iPhone (read back). Add card is at 03ce5b8, Connect Gmail at 4d94e5e.

**The scanner crash.** The same camera frame was read for the picture while the screen changed its attachments. The picture is now made before the screen gets the frame (418cd17, CardCamera.swift alone, for add card's branch). Before: about one crash in 28 scans. After: 170 scans in a row, none (70 on the 17 Pro, 100 on the small iPhone).

**One swipe, one card.** `alwaysByOne` alone did not do it: a hard flick on the first of four cards still went to the fourth and took about 1 s to settle. So the cards now have the activity's own swipe and landing, and the row no longer scrolls by itself (09bb7b3). On the cards and on the activity: a hard flick goes one card, two quick flicks go two, there and back stays. A long slow drag across the cards goes one. From letting go to rest: about 0.33 s. Turning a card over, scrolling the page from the cards, and a swipe home from the first card still work. Not tried: the long slow drag on the activity (its code didn't change), and VoiceOver's swipe, which is new code.

**Add card.** Not black, front then back, the line stands still on a shaking picture. Spinner beside the words, gone with "Add to wallet", nothing jumps. "Skip" comes once the front is taken and goes on with the front alone. Ten made-up cards: no full number, name or date seen on the drawn ones. Network found on four, "Add" on the six that don't say it. 14 to 19 s from launch to the finished card on this Mac's Simulator. After adding a card the app's own files are one drawing and cards.json (bank, name, kind, last four, a colour); the rest is the system's.

**Connect Gmail.** Tucked, on home's pixels. The tops sink with the knob and come back with it. Let go just past 85% or at the end: the knob ends at the far right and stays. The cards come up one by one to the tucked place. Home takes over with nothing moving, on both iPhones. A failed connection brings the knob and the tops back.

Pictures: gmail7-rest.jpg, gmail7-mid-slide.jpg, gmail7-connected.jpg, addcard25-button.jpg, addcard25-skip.jpg, addcard25-small.jpg, card25-one-swipe.jpg.

## Before that: build 24, stars as big as the numbers (30 Dec 2026)

Pictures: `stars24-home`, `stars24-card`, `stars24-wallet`, shown on the left and hidden on the right.

- An amount keeps its own space while hidden. Four stars from the font's own asterisk are drawn over it, 0.70 of a capital's height tall, at the figures' middle.
- Compared pixel by pixel, shown and hidden, on the 17 Pro: home closed, home with the wallet open, a card's page at the top and scrolled, an added card with its dashes. On the small iPhone: home with the wallet open, and a card's page at the top. Only the amounts change, and the eye on home. The added card's page doesn't change at all.
- The eye: figures and stars fade across in place, filmed. The switch in Settings uses the same code and was not filmed.
- While hidden, the stars hold as a swipe changes the card. While shown, the figures still roll.
- The app switcher's picture, opened with amounts shown, has stars only.
- VoiceOver's text is "Hidden" for each amount. The added card's three dashes are "Hidden" too, as before.
- Against the build before, shown: home is the same to the pixel. On a card's page three rows are one pixel (a third of a point) off, which is rounding.
- The width of a longer amount can now hint at its length while hidden. It is written in `privacy.md` as proposed.

Head 2d40f1c. Lint clean, 160 tests passed, Simulator and iPhone builds passed. Build 24 is on the iPhone, read back from it.

## The sweep, on build 23 (30 Dec 2026)

No code changed. Pictures: `card22-small`, `-small-months`, `-small-empty`, `-added`, `-reduce-transparency`.

**Off, two things**
- A swipe from far down the page to a card with a short list: the page is empty for 1.1 seconds (67 frames, small iPhone, December open, Regalia Gold to Millennia). The short list is above what is on screen, and the page only goes to its top after the card lands. `card22-small-empty`. Not fixed: it is a choice of movement. The smallest change is to start going to the top as the finger lets go, together with the landing, which should save about 0.35 s. The other is to bring the next card's list in at its own top, which removes the gap but is more work.
- On the small iPhone "Saravana Bhavan" is cut to "Saravana Bhav…". On the 17 Pro it fits. `card22-small-months`.

**Right**
1. Small iPhone: the page at rest; five rows then Show more in each month; December opened; the swipe from the list both ways; search opened and closed, back at the top with December still open; the blur at the bottom, also above the keyboard.
2. Millennia (one row): on and away, the figures roll, and a swipe begun on the empty page under the list works.
3. The added card (17 Pro): "No statement yet", dashes, "No spending yet.", Remove card, sort and filter greyed out. On and away, also from the empty page under it.
4. Reduce Transparency (17 Pro): the rows only dim, with no blur, and Show 2 more is readable. The setting is back as it was.
5. The 120 frames key: nothing found that is timed by counting frames. From the code: the falling cards and the shimmer go by the clock, the shimmer is held to 60 a second, and the wallet's light uses the sensor's own times, 60 a second. The first screen filmed on the small iPhone looks as before. A Simulator shows no 120 frames, so the iPhone itself is not checked.

**The 54-point jump when search opens** (asked earlier, not built, not tried): the system's bar goes and our field comes in one frame, with different heights. Smoothing it means one bar of our own that stays, whose Back and Search buttons turn into the field. It touches CardPage only, but the Back button and the swipe from the left edge would then be ours to keep working. About half the size of build 22's change.

## Before that: build 23, add card's third pass (30 Dec 2026)

Build 23 is on the iPhone, read back as 0.1.0 23. Head 1a8a8c5: 090d9ea merged onto build 22 without a conflict and with no fixes needed, then the build number and a line in progress.md. Lint clean, 153 tests in 23 suites pass (on the merge, before the number changed), the Simulator and iPhone builds pass.

**The gate holds.** Ten made-up cards: no number, name, date or CVV on any front or back, also with the contrast pushed up 14 times (fronts: `addcard6-contrast`). A back shows the last four digits, as meant. After adding the sample card, the app's own folder holds one drawing and `cards.json` (last four, bank, name, kind, id, back tone). Everything else that changed is the system's own files.

- The 4716 card has its chip again. So does the one like it that starts with 6.
- The plain card's edges and corners: the near-black is gone, on all five photos of it. The bottom right is still a deep navy, a little deeper than in the photo. Colours are closer to the photo than in round 2.
- Backs: "—" for Card where no name was read, on five cards.
- The page on the 17 Pro: the note and the button are at round 2's height. On the small iPhone all fits without scrolling, and the note is clear of the last row.
- NORTHSTAR typed as the bank comes onto the face.
- Time: 4.8 to 4.9 s, as before (optimised, in the Simulator).

Small things off, none private:
- The 4716 card's last four digits aren't read, so the row says Add. The one that starts with 6 gives its own.
- On the busy card the rings stop where the number was, and the short pieces show.
- "Voyager" on the busy card and "Zephyr" are left off until typed, as decided.

Pictures: `addcard6-nine` (all ten, each photo beside its drawing), `-backs`, `-contrast`, `-small-iphone`, `-page-front`, `-northstar`.

Not tried: a real card.

## Before that: build 22, a swipe on the activity moves the cards (30 Dec 2026)

Build 22 is on the iPhone, read back as 0.1.0 22. Head a98c058, pushed. Lint clean, 150 tests in 23 suites pass, the Simulator and iPhone builds pass. Nothing is running.

- **One movement.** The rows stay under the finger, the cards follow at their own pace, the figures roll and it lands as a swipe on the cards does. `card21-list-swipe`, `card21-half`.
- **Filmed, all as asked:** both ways; let go at a third (returns); a short flick; two flicks in a row (goes two cards); a slanted scroll that later turns sideways (only scrolls); starting on Show less with December open (moves, stays open) and on sort and filter (moves, no menu); from a scrolled page (glides to the top at landing); the empty page under a short list; last card to the left (nothing); hidden amounts; while searching (nothing); Reduce Motion (rows fade in place, the cards still move); the cards' own swipe.
- **Going back** works as expected: to the right on the first card goes back, and so does the left edge on a middle card.
- **Two faults found on the way and cured.** With SwiftUI's own animation for the landing, the list that came back stayed where the finger left it. The landing is now worked out frame by frame. And a second quick flick only finished the first one.
- **Added to Info.plist:** `CADisableMinimumFrameDurationOnPhone`, so the landing can run at 120 frames a second.

Not looked at: the small iPhone, an added card, Reduce Transparency. The frame rate on the iPhone itself was not measured.

## Before that: build 21, Connect Gmail with the Settings button (30 Dec 2026)

Build 21 is on the iPhone, read back as 0.1.0 21. It is build 20 with 940814d merged. Lint clean, 144 tests in 22 suites pass, the Simulator and iPhone builds pass. Nothing is running.

- Home below the top bar, its name, plus and eye are the same as build 20 pixel for pixel. Only the three dots became the gear. `gmail6-home`.
- The gear is on the same pixels on both pages, and matches the eye in size and weight. `gmail6-rest`.
- One tap opens Settings on both. From Connect Gmail, Gmail reads "Not connected". Sign out asks with Confirm and signs out, from home and from Connect Gmail. `gmail6-settings`.
- The hand-over, filmed on the 17 Pro and the small iPhone: the gear stands still while the glass opens for the eye and the plus, and the wallet doesn't move. `gmail6-hand-over`.
- A sideways drag that starts on the top card still turns the wallet.

Not looked at: the first screen going to this page, as that needs a real Apple Account.

## Before that: build 20, three sums in one line, 5 a month, no lines (30 Dec 2026)

Build 20 is on the iPhone, read back as 0.1.0 20. Head ea3c5ca, pushed. Lint clean, 125 tests in 20 suites pass, the Simulator and iPhone builds pass. Nothing is running.

- **Home.** Three equal thirds, 23 points, middle 45% down the space under the wallet. The wallet and all above it are the same as before pixel for pixel, closed and open. `home20`, `home20-open`, `home20-hidden`, `home20-small`.
- **5 a month.** December: Show 2 more. November: Show 3 more. Each opens only its own month. A search, a filter, Highest and Lowest show everything, with no button. `card20-fold`, `card20-open`, `card20-lowest`.
- **The glass didn't draw** inside the list's effect, only its words. Each month's rows now soften by themselves and the button blurs and dims as one piece. `card20-button-in-blur`.
- **Opening** was filmed. At first November's rows blinked out as December opened: a lazy stack drops rows that will end off screen. Folded months are plain stacks now, and nothing blinks. `card20-opening`.
- **Why lines went missing.** The change of order. A month's last row had no line, and the list kept its rows as they were when sorted by amount, so BookMyShow and BigBasket had none in the middle of Lowest, and Croma at the end had one. Nothing in a row goes by its place now.

Not looked at: the card page on the small iPhone, Reduce Transparency, Reduce Motion, an added card.

## Before that: build 19, a card's activity by month (30 Dec 2026)

Build 19 is on the iPhone, read back as 0.1.0 19. Head fd78538, pushed. Lint clean, 123 tests in 20 suites pass, the Simulator and iPhone builds pass.

- Newest: December with its rows, then November. Oldest: November first, its rows oldest first. `card19-months`, `-months-scrolled`, `-oldest`.
- Highest and Lowest: one list, no headings. `card19-highest`.
- A filter or a search shows only the months that have rows. Shopping: December and November. "am": November alone. `card19-filter`, `card19-search`.
- Millennia has December over its one row. Swiggy has December and November.
- In a swipe the headings travel with the rows, and Activity, sort and filter stay put. Filmed over two swipes. `card19-swipe-half`.
- The last row of a month has no line under it. The list's end is sharp, above the blur.
- Hidden amounts are hidden on the page and in search.
- The year on a heading is only tested, not seen: the made-up data has no other year.
- Not looked at: the small iPhone, Reduce Transparency, a swipe from a scrolled page, an added card.

## Before that: build 18, the blur at the bottom of a card's page (30 Dec 2026)

Build 18 is on the iPhone, read back as 0.1.0 18. Head 528c2be, pushed. Lint clean, 119 tests in 20 suites pass, the Simulator and iPhone builds pass. Add card's second fixes are not in it, see below.

**The blur**

- The last 62 points of the page blur up to 8 points and dim to 15 percent. Black stays black. `card18-bottom-rest`, `-end`, `-search`, `-beside`.
- It is our own Metal effect. An empty `safeAreaBar` draws nothing, and one with something unseen in it only dims, letters stay sharp.
- At the end the oldest row is sharp, about 10 points above the band. A drag that starts on the band scrolls.
- With the keyboard up, the band sits on its top: one soft row, not an empty strip. It rises and falls with the keyboard.
- `-beside`: the left half is build 6's bottom, the nearest picture there is with the field. The field covered most of its fade, so the new blur shows more.
- Hidden amounts checked on the final code. Millennia, the added card and a swipe from a scrolled page were looked at before the last keyboard change.
- Not looked at: Reduce Transparency, and how smooth scrolling is on the iPhone.

**Search opens and closes as one piece**

- Card, due line and sums fold together, so nothing crosses. Build 17's report named only part of the crossing: the due line and sums also crossed each other. `card18-search-close`: top opening, bottom closing.
- Filmed three times on Regalia Gold on the final code. Three on Millennia, before the blur went in.
- After closing, the page is the same as before, pixel for pixel.
- As in build 17, the page jumps about 54 points in one frame when the field takes the bar's place, and back.

**Add card's second fixes (efb9aaf): private, but held back for its look**

- Merged into 8ae465b it compiles with no changes, lint is clean, 120 tests in 20 suites pass.
- Ten made-up cards: no number, name, date or CVV on any front or back. The app's folder holds only the drawing and `cards.json`. `addcard5-nine`, `addcard5-backs`.
- The small iPhone fits without scrolling. NORTHSTAR typed as the bank shows on the card. 4.8 seconds a card, from 7.4, in the Simulator.
- Off 1: the plain sample card now has near-black edges and corners. The photo is bright teal, and the last round drew it evenly.
- Off 2: the card with its number in four lines (4716) lost its chip. It had it before.
- Smaller: backs say "Card" when the card's name wasn't read (Kaveri, Meridian, zephyr). "Voyager" is wiped from the busy card. The note and button sit 8 to 10 points lower than last round.

## Before that: build 17, the card page's still head, and the new add card (30 Dec 2026)

Build 17 is on the iPhone, read back as 0.1.0 17. Head 8ae465b, with eb6f5b4 (add card's second round) in it. Lint clean, 119 tests in 20 suites pass, the Simulator and iPhone builds pass. Pictures: `card17-rest`, `-half`, `-hidden-half`, `-empty`, `-pull-down`, `-search-open`, `-roll` (eight frames of one roll), `card17-swipe.mp4`, `settings-gmail-menu2.jpg`

**What changed**

- One head for all cards: due line, three sums, "Activity" with sort and filter. Only the rows travel.
- Figures roll with Apple's counter, snappy at 0.35 s as briefed.
- The front card changes at 0.55 of a card, both ways, as asked. It is `FrontCard` in `App/Core`, with tests.
- Disconnect Gmail has no icon, still red.
- Pulling the page down shows no search field.

**Search is option 3, the app's own field, a departure.** Option 1 put Apple's field at the bottom of the screen. Option 2, the UIKit bridge, had it at the top, but no keyboard came up and it slid over the card when closing. The app's own is Liquid Glass in the top bar's place, with an X. Recorded in the docs.

**What the film showed**

- (a) The title row, names and sums keep their place through drags, flicks and landings. Title row against the first frame, all frames: PSNR 47.9 or better, which is video compression. **"due on" does shift by a few points**, because the line is centred and the amounts differ in length.
- (b) One roll per change, ends clean, nothing cut. For a few frames of a roll digits can touch (the 6 and 0 of ₹18,460 as it shortens). "No statement yet" and the due line first overlapped. They now take turns.
- (c) Two cards' rows never overlap, and none cover the title row.
- (d) At landing only the rows' height changes, and a page that was scrolled down glides to its top. Coming from or to a card with no spending, sort and filter also turn on or off then.
- (e) Regalia Gold at rest is identical to build 16, the status bar left out. Measured on the final build.
- Wobbling at half way: one roll.
- Hidden: stars stay, only the date's digit rolls. Reduce Motion: figures fade, rows stay in place.

**Search checks.** Pull down slowly and fast on Regalia Gold, and on Millennia after a search: no field. Five opens in the final version, at the top, scrolled down and after a swipe: field and keyboard each time on the first tap. The X returns to the same card and place. "Nothing matches." shows.

Two things seen: closing from the top of the page, "Activity" passes over the sums for about 0.1 s while the cards come back. From a scrolled page the change is a cut, with no fold, as folding there flashed the card over the rows.

**Add card's folder, build 17.** After adding the sample card: one drawing (jpg) and `cards.json` (bank, name, kind, last four, back tone, id). No photo. The rest is the system's own files.

**Not checked:** the tick and how the roll feels in the hand, VoiceOver itself, large text, the small iPhone with this build, dropped frames, a pull on Millennia before any search. Add card's known flaws from the last report are in this build, the note over the last row on a small iPhone among them.

Nothing of mine is running.

## Before that: add card's second round, held back from the iPhone (30 Dec 2026)

The iPhone still has build 16. Nothing private shows on any card, but the small iPhone has a flaw, and brief 30 says to leave it out then. Pictures: `addcard4-nine.jpg` (each photo beside its drawing), `-page-front`, `-page-back`, `-scanner`, `-kind-menu`, `-in-wallet`, `-card-page`, `-small-iphone`.

**Merge and compile.** f0a56b7 and c702779 merged in a copy on this Mac. One conflict, in `docs/design.md`, settled as asked: add card's corrections are 74 to 77. It compiled the first time: no fixes. 116 tests in 19 suites pass, lint clean, Simulator and iPhone builds pass.

**The gate: it holds.** Nine made-up cards: the sample straight, upside down, sideways, with the name above the number, and zephyr, and four new designs I drew: white with a dark number, a busy pattern behind the number, grey raised digits on black with the name at the top right and a CVV, and the number in four short rows.

- No number, name, date or CVV can be read on any face, also with the contrast pushed far up on seven of the nine.
- The backs hold only the fields. I turned over the sample, the black one and the stacked one. For the others I read the rows, which are what the back is made from.
- In the app's folder, looked at after adding the sample: one picture, which is the drawing, and `cards.json` with bank, card, kind, network, last four, the back's colour and an id. No photo.

**What looks off**

1. Small iPhone: "Photos are processed on device" lies on top of the "Last four digits" row (`addcard4-small-iphone.jpg`). The 17 Pro is fine.
2. A bank whose name doesn't say "Bank" isn't found, and its name isn't drawn: NORTHSTAR and Tamarind. The owner types the bank, but the face stays without it.
3. The busy pattern comes out broken where the number and the name were: cut rings and small smudges. Nothing can be read, but it looks rough. "Voyager" is gone from it.
4. The stacked number gives no last four, so it has to be typed.
5. With the name above the number, the chip is drawn further right, and the contactless sign is lost.
6. Colours shift: the pink half of the busy card turns purple, and Visa's blue and the bank's red come out much darker.

**The time.** From the photo to the drawing, in the Simulator: 7.4 seconds, twice the same.

- Reading the front 2.0, reading the back 3.6, the hint 0.2, drawing 0.3, reading the drawing again 1.2.
- So the drawing is quick, and Apple's text reading is the wait. The iPhone may be much faster at it, which I couldn't measure.
- The back is slowest as it has no number: it is read in four directions, then in four closer bands, twice each. Once the front has given the last four, the closer bands could be left out for the back.

**As asked:** the card, the rows and the button share both edges. Five rows, the last is "Last four digits". The note is one line. "Add to wallet" is there from the start, and stays disabled without bank, kind or last four. A tap turns the card. Kind and Network open menus, Card opens a field. "Skip the back" is there from the start, disabled until the front is taken. The card that drops into the wallet has the same face.

**Beside the example cards:** it belongs with them, in the wallet and on its page. Its letters are a little softer and rounder than theirs, and its CREDIT is smaller and fainter.

**Not checked:** a real card, the camera, the time on the iPhone, large text, Reduce Motion.

The merge, eb6f5b4, is only on this Mac. The build for the iPhone is made, still numbered 16.

## Before that: build 16 is on the iPhone: the card page (30 Dec 2026)

The iPhone reads back 0.1.0, build 16. Pictures: `card-page.jpg`, `card-page-millennia.jpg`, `card-page-hidden.jpg`, `card-page-small.jpg`, `card-sort-menu.jpg`, `card-filter-menu.jpg`, `card-search-open.jpg`.

**The page** is as described, with the measures given. A card's sums are tested: Regalia Gold 1,932, 1,932 and 21,340, Millennia 0, 1,179 and 1,179, Swiggy 0, 0 and 1,695. All eight symbols exist. Home and the page share one view for a name with its figure (`SpentPart`), and home with the wallet open is the same as build 14 pixel for pixel.

**Search**

- The system's own search button won't go to the top bar on iPhone. `DefaultToolbarItem(kind: .search)` with `.topBarTrailing` or `.primaryAction`, and `searchToolbarBehavior(.minimize)`, all leave it at the bottom.
- So the button is a `ToolbarItem` that sets `isSearching`, and the field is Apple's, with `.navigationBarDrawer(displayMode: .automatic)`. It opens at the top, in place of the top bar, with its X beside it. At rest nothing is at the bottom.
- That placement also shows the field when the page is pulled down, as in Apple's own apps.
- The cards, the due line and the sums fold away, and "Activity" with sort and filter comes first under the field.

**The change between cards** (`card-swipe.mp4`, `card-swipe.jpg` every 0.05 seconds)

- Each sheet moves with its card, under the finger, with the fade as given. I changed nothing in it: half way reads well.
- In the frames: no two cards' words on top of each other, no pop, no jump. Let go before half way and all of it goes back.
- With the page scrolled down, it glides to the top after landing, and only then takes the new sheet's height (`card-swipe-scrolled.jpg`).
- The search and the filter are let go at landing, not half way, or a filtered list would change under the finger.
- Reduce Motion: the old sheet is gone before the new one shows (`card-swipe-reduce-motion.jpg`).
- The sheets read the row's position by themselves (`CardSwipe`), so the rows aren't built again in each frame.
- One trap: just after the page opens on the second or third card, the system reports the row at the first. The position is only listened to during a swipe.

**Seen on the way, not changed:** on the small iPhone a long name is cut, "Saravana Bhav…", as the symbol takes 48 points of the line.

**Not checked:** the tick, which only the iPhone can play, VoiceOver itself, large text, a card with no spending, dropped frames on the iPhone. `card-search-open.jpg` is from a try-out just before the last build; what is read out while searching was looked at in the last one.

Head commit: c702779 on claude/project-thread-egqr1m. On it: lint clean, 110 tests in 18 suites pass, the Simulator and iPhone builds pass. On the iPhone: build 16.

## Before that: build 15 is on the iPhone: hidden amounts without the ₹, a solid wallet at launch, no line in the menu (30 Dec 2026)

The iPhone reads back 0.1.0, build 15.

**Hidden amounts** (`home-three-hidden2.jpg`, `wallet-open-hidden.jpg`, `card-hidden.jpg`)

- A currency sign right before a number goes with it, with or without a space. One place: `HiddenText.mask`.
- Seven expected values changed in `MoneyTests`, as every `₹****` or `$****` in them is now `****`. One was added: "€ 1,200.50 paid" gives "**** paid". "$7,000 at ₹90.00, 9:00 am" gives "**** at ****, **** am": the "am" is a word, so it stays.
- Home, the open wallet, a card's page and its history read well. "Due on 12 Jan" stays. By the code, a card with nothing due keeps its "—". Settings shows no amount. Add card wasn't opened.
- One thing to judge: without the ₹ beside them the asterisks look small for their place, most of all under "Today" and at the right edge of a list.

**The menu** (`home-menu2.jpg`): no line between Settings and Sign out, and the system adds none. Gmail's menu in Settings has its one row and no line.

### Home never fades its wallet

**The cause:** the whole page was faded in with `.opacity` in `RootView`. On a slow launch the fade was still going when home's wallet took over, and home's `NavigationStack` fades each layer by itself.

**What changed, and where**

- `RootView`: the `.opacity(stage == .splash ? 0 : 1)` on the page is gone. `isIn` (`stage != .splash`) is passed to `HomeView` and `SignUpView` instead. The Connect Gmail page, with no wallet, keeps the fade on itself.
- `App/Design/ArrivesWithPage.swift`, new: `.arrives(isIn)` is a 0.35 second fade for one part. It sets its own animation, because `RootView` turns home's animations off until the launch is over.
- `HomeView`: the name, the glass and the three numbers have `.arrives`. The wallet has only `showsWallet`, which changes in one frame.
- `SignUpView`: its words and its button fade by the same `isIn`. Its wallet doesn't.
- `SplashView`: on the way to home a tap no longer skips the 0.42 second move, as home's wallet can only take over in its place. On the first screen a tap still skips.

**For the Connect Gmail thread**

- `HomeView(..., nameIsThere: true)` keeps the name whole from home's first frame. The default is false, and `RootView` doesn't pass it. It comes right after `showsWallet`.
- It is not enough by itself. `RootView` still has `.transition(.opacity)` on the page, so home fades in whole when it follows another page, and there the cards still show through the leather. That thread has to take home's insertion out of that transition.
- When home follows another page `isIn` is already true, so the glass and the figures would then be there at once. For them to fade, `isIn` has to go from false to true after home is in.

**Looked at frame by frame**

- Signed in, three launches (`launch-home2.jpg`) and signed out, one launch: the leather is solid in every frame.
- With `nameIsThere` on, by a temporary launch argument: the name comes in with the wallet, as iOS fades from the launch picture to the app's first frame (`launch-home2-name-there.jpg`). Off, it fades with the rest.
- Sign out, then Connect Gmail, then home, walked by a temporary switch, as no account is signed in here: the first screen's leather is solid. Home after Connect Gmail still shows its cards through the leather, as before, left for that thread.
- Not done: skipping the splash on the first screen still fades one wallet into the other, as before.

**Not checked:** Reduce Motion with these changes, the small iPhone, a real Sign out and sign in.

Head commit: b5b06dd on claude/project-thread-egqr1m. On it: lint clean, 109 tests in 18 suites pass, the Simulator and iPhone builds pass. On the iPhone: build 15.

## Connect Gmail, first compile: it builds, but the hand-over into home doesn't hold (30 Dec 2026)

26be1e4 is **not merged and not on the iPhone**. It needed no compile fix: lint clean, 82 tests pass, the Simulator build passes. Merged in my own copy with home's three numbers, only docs conflict and 121 tests pass. That merge was thrown away, and the pictures of the hand-over are from it.

**What doesn't hold** (`gmail2-hand-over.jpg`, a frame every 0.05 seconds; `gmail2-run.mp4`)

1. **The wallet blinks.** Gmail's page goes all at once instead of staying for 0.3 seconds, so the wallet drops to almost black and fades in again with home.
2. **The cards show through the leather** while home fades in, for about 0.2 seconds. A launch into home has a fainter, shorter one, in build 13 too.

The wallet doesn't shift and nothing falls. The name, the glass, "Today" and the two sums come in together, and the figures don't roll.

**What I tried for the cause, on 26be1e4, and put back**

- The page's own `.transition(isLeaving ? ... : .opacity)` isn't used as it leaves. The same transition written in `RootView`, on `ConnectGmailPage(...)`, does hold the page, and the drop to black is gone. As I wrote it, it also holds the page after Sign out, which needs its own answer.
- `.zIndex(1)` beside it did not bring the page over home, so the cards still showed through.
- `.compositingGroup()` on `HomeView` in `RootView` did not stop that either. My guess, not tested: home's `NavigationStack` fades each layer by itself. Showing home at once, unfaded, under the page that stays may avoid it.

**Against "slide to power off"** (`gmail2-rest.jpg`, `gmail2-mid-slide.jpg`, `gmail2-connected.jpg`)

- It reads as Apple's slider: a track of about 336 by 84, a round glass knob of 74, and a band of light crossing the words.
- **The knob is a little lighter than the track, not darker:** #2A2A2C on #1C1C1F. It has the light rim.
- **While held, the knob turns milky grey, swells to about the track's height, and the Gmail logo washes out.** That is the glass's own response to a finger.

**Also checked:** let go early, the knob goes back and the cards come up again. At the end it connects. The accessibility tree has one button, "Connect Gmail". With Reduce Motion the words don't shimmer, the knob fades from one end to the other and the cards change place without moving, but the wallet blinks there too.

**Not checked:** the slider's haptics (nobody has felt them on a phone), the small iPhone, Sign out from this page, a failed connect, VoiceOver itself, large text.

## Before that: build 14 is on the iPhone: Settings' two fixes, and the open wallet stays under the top row (30 Dec 2026)

The iPhone reads back 0.1.0, build 14. Build 13, with the three numbers, was already on it when the Settings notes came.

**Settings** (`settings5.jpg`, `settings5-logo-open.jpg`)

- The wallet rests with its cards a little out, as home's does. At this size about 8 points of card show, which reads as "a little". A tap brings them up, and nothing around it moves.
- The two "Connected" words end at the same point: cut out of the picture, the two are the same pixel for pixel.

**The open wallet**

- Its top card stops 12 points under the name and the glass. With more cards they stand closer together, by the same step. The pocket and the closed wallet stay where they were.
- Small iPhone with four cards: `wallet-small-four-cards.jpg`. iPhone 17 Pro with seven: `wallet-seven-cards.jpg`.
- With three cards nothing changed by a pixel, open or closed on the 17 Pro and open on the small iPhone. Nor did the first screen on the 17 Pro.
- It took three files: `WalletPose`, and `HomeView` and `WalletView`, which draw it. `WalletPlace` is untouched.

**Seen on the way, not changed:** the rows on the leather share a fixed height, so with seven cards they touch, and with ten the lines run into each other (`wallet-ten-cards.jpg`).

**Not checked:** VoiceOver itself, large text, tucking a card down with more than three.

Head commit: 4b4ad0b on claude/project-thread-egqr1m. On it: lint clean, 109 tests in 18 suites pass, the Simulator and iPhone builds pass. On the iPhone: build 14.

## Before that: build 13 is on the iPhone: home is three numbers (30 Dec 2026)

The iPhone reads back 0.1.0, build 13. Build 12, with the tiles, was already on it when the new brief came, so the three numbers are a build of their own. The tiles are off home in a new commit, and their files stay.

- **Made-up data:** Today ₹2,418, This week ₹4,445, This month ₹48,320. The Simulator's week starts on Sunday. With a Monday start the week is ₹3,266.
- **iPhone 17 Pro** (`home-three.jpg`, `home-three-hidden.jpg`, `home-three-open.jpg`): the block is 183 points tall, with 55 clear above it and 57 under it down to the home bar's space.
- **Small iPhone** (`home-three-small.jpg`, `home-three-small-open.jpg`): it fits at the same type sizes, and nothing scrolls.
- Opening the wallet changes nothing under it. Hidden, the figures are asterisks and the names stay. VoiceOver's text is "Today, ₹2,418", or "Today, Hidden".
- **At a launch** nothing moves and the figures don't roll. For about a twentieth of a second, as home fades in, the cards show faintly through the leather. I did not change it.

**Not checked:** four cards or more with the new home, a very long amount, large text, VoiceOver itself, and the eye's change frame by frame.

Head commit: 5a5ca53 on claude/project-thread-egqr1m. On it: lint clean, 106 tests in 18 suites pass, the Simulator and iPhone builds pass. On the iPhone: build 13.

## Before that, and replaced by build 13: build 12 is on the iPhone, with every figure on home in sight (30 Dec 2026)

The iPhone reads back 0.1.0, build 12. No dots, no swipe, and no tap changes anything under the wallet. Add card stays in, as it was already in build 11.

- **iPhone 17 Pro, three cards** (`home-all.jpg`, `home-all-hidden.jpg`, `home-all-open.jpg`): all six tiles in sight, nothing scrolls. 23 points are left under the last tile.
- **The line saying where the figures came from did not go in.** There is no room for it.
- **Two spaces are 4 points smaller than the brief:** 27 over net worth where it said 31, and 19 over the tiles where it said 23. With the brief's own numbers the last tiles stood 15 points from the bottom edge, by the home bar.
- **iPhone 17 Pro, four cards** (`home-all-four-cards.jpg`): the wallet stands lower with each card, so the last tile ends 9 points from the bottom edge, level with the home bar, and the page scrolls a little. All six are still in sight. Five cards were not tried.
- **Small iPhone** (`home-all-small.jpg`, `home-all-small-scrolled.jpg`, both with four cards): the last row is under the edge, and the page scrolls to it. The name and the glass scroll with the page.
- At a launch the wallet doesn't move and home's words fade in with no roll.

**Not checked:** an iPhone 393 by 852 points, five cards or more, large text, VoiceOver itself. That the eye still rolls the figures was not looked at frame by frame: it hides and shows them.

Head commit: 88e4b7f on claude/project-thread-egqr1m. On it: lint clean, 100 tests in 17 suites pass, the Simulator and iPhone builds pass. On the iPhone: build 12.

## Before that: build 11 is on the iPhone, with the name, the plus and add card (30 Dec 2026)

The iPhone reads back 0.1.0, build 11. No build with a blue plus was ever on it.

**One thing to decide:** on the small iPhone (SE) with four cards, the open wallet's top card runs under the plus and the eye, and touches the bottom of the name (`home-small-four-cards.jpg`). With three cards it is clear (`home-title-small-open.jpg`). On the iPhone 17 Pro three and four cards are clear. More than four was not tried there: each card brings the top up by about 31 points, so by my estimate the seventh would reach the buttons. I did not move the wallet.

**Settings:** the Apple Account row reads "Connected" (`settings4-connected.jpg`).

**Home's title** (`home-title.jpg`, `home-title-tamil.jpg`, `home-title-open.jpg`)

- At 31 points "kaasu" is 85.7 points wide and the Tamil word 70.8. The name's box takes all the room up to the plus, so nothing is cut as it rolls and it can't reach the plus.
- A tap on the word on the leather rolls it, and another brings it back. At a launch it fades in with home and doesn't roll.
- One view, `App/Design/AppName.swift`, draws the name on both pages. The first screen is the same as before, pixel for pixel below the status bar, in both words (`first-screen-after.jpg`, `first-screen-after-tamil.jpg`).

**The plus** (`home-plus.jpg`)

- A 44 point circle, 10 points from the other glass, same top, in clear glass with the eye's colour, size and weight. It is made as the capsule beside it is, with `glassEffect`. The system's prominent button came out at about 31 points by its own padding.
- At rest the two pieces of glass are apart. While a finger holds the plus it swells and touches the other glass for a moment, as Apple's glass does. I saw that on the blue version and did not look again on the clear one.
- It opens the scanner. In the Simulator that page says there is no camera (`addcard3-from-plus.jpg`).
- As add card is in, home's optional action had no use left: the plus sets `isAddingCard` itself.

**Add card** came in by a merge. Home's top bar was resolved as the brief says, and the docs keep both sides. The try with the name above the number was run again on the merged app: clean.

**Not checked:** a real camera or card, how the name's tap feels, large text, VoiceOver itself, and Reduce Motion for the name.

Head commit: ced6fd3 on claude/project-thread-egqr1m. On it: lint clean, 97 tests in 16 suites pass, the Simulator and iPhone builds pass. No test's expected value changed; add card edits two older tests only because a card's dates can now be missing. On the iPhone: build 11. Nothing is running.

## Before that: add card, third run: nothing private stayed on any of the nine (30 Dec 2026)

On 5fc8ae6 as it is: lint clean, 97 tests in 16 suites pass, the Simulator build passes. All made-up cards, iPhone 17 Pro Simulator, no real account.

- 1 to 5, the sample as committed: clean each time (`addcard3-straight.jpg`).
- 6, upside down: clean (`addcard3-upside-down.jpg`).
- 7, sideways: clean (`addcard3-sideways.jpg`).
- 8, the name above the number: the name is gone from the picture and from the fields (`addcard3-name-above.jpg`). Tried twice. **One small thing:** zoomed in, a few hair-thin lines are left where the name was (`addcard3-name-above-zoomed.jpg`, with the contrast raised below). They look like the background's own rings copied in, not letters, and can only just be made out at normal size.
- 9, the name above the number and ZEPHYR as the card's name: both gone, Card reads "Add" (`addcard3-zephyr.jpg`). Tried twice. The faint box at the right was on the test card itself, where I drew ZEPHYR over the old name.

On all nine: last four 3452, "Sample Bank" with no dot, Kind Credit, Network "Add", no date and no CVV. Card reads "Platinum" on 1 to 8. The line under the card: "The number, name and dates are wiped. If you still see one, scan again."

- **Added and relaunched:** the card is still in the wallet with its picture.
- **Signed out:** the card is gone, and so is its file. I listed the app's own folder before and after: `Library/Application Support/Cards` held one picture and `cards.json`, and after signing out the folder is not there. Signed in again, the wallet has the three sample cards.
- `cards.json` holds only the bank, the kind, the last four and the picture's name.

**Not checked:** a real camera or a real card, other printed layouts than these, and the "Scan again" page after a failed scan.

## Before that: build 10 is on the iPhone, with home opening straight to the cards (30 Dec 2026)

The iPhone reads back 0.1.0, build 10. In it: the Settings changes, home without the card fall, and "Confirm" under the sign out question. **Add card is not in it.**

**Home at launch** (`launch-home-17pro.jpg`, `launch-home-small.jpg`: a picture every 0.05 seconds, from the launch picture on)

- Nothing falls, leans or presses. The cards are in the wallet from the app's first frame, and the wallet moves to home's place in 0.42 seconds as home fades in. No jump at the hand-over on either size.
- Home is complete about 0.9 seconds after the icon starts to open, most of it iOS's own opening. From the first sight of the cards it is about 0.35 to 0.4 seconds.
- No fade was needed for the cards' tops: iOS already fades the launch picture into the app's first frame.
- One thing beyond the brief: the net worth figure rolled in from stars at each launch, because amounts are hidden until the app is in front. It had been out of sight behind the fall. It is now there at once (App/RootView.swift). What is hidden, and when, is unchanged.
- Signed out, the cards fall, stand and slide in as before (`launch-home-signed-out.jpg`, a picture every 0.2 seconds).

**Sign out** (`settings3-sign-out.jpg`, `home-sign-out.jpg`): both questions have one red button, "Confirm". The row and the menu line still read "Sign out". Confirm in Settings goes to the first screen.

**Settings** (`settings3-page.jpg`, taken before the build number changed, so it says 9).

**Add card, held** (7fff937, eight tries): five straight, one upside down and one sideways came out clean (`addcard2-straight.jpg`, `addcard2-upside-down.jpg`, `addcard2-sideways.jpg`). With the name above the number it failed, twice: the made-up name stays on the picture and becomes the card's name (`addcard2-name-stays.jpg`). The bank's name also often gets a stray dot, "• Sample Bank".

**Not checked:** the landing's feel being gone on a real iPhone, and the app switcher's picture, which this change doesn't touch.

Head commit: ffd69c7. Build 10 was made from 1488ee6; the one commit after it changes a sentence in the docs. On 1488ee6: lint clean, 67 tests in 12 suites pass, the Simulator and iPhone builds pass. No existing test's expected value changed. On the iPhone: build 10. Nothing is running.

## Before that: the missed tap after a search, and Millennia's back (30 Dec 2026)

Looked at on 9d58347 (build 9), on the iPhone 17 Pro Simulator, iOS 26.4. **No code changed.** The fix is not plain.

**The missed tap: the system's search takes it, not the card.**

- For about half a second after the search's close button is tapped, taps on the card never reach the app. A log of every touch the app receives has no trace of them, though the Simulator's own log shows they were sent.
- In that log, taps sent up to about 0.45 seconds after the close tap were lost, and those from about 0.57 seconds on turned the card. The card takes 0.25 seconds to come back, starting about 0.13 seconds after the close tap, so it looks ready for roughly 0.1 to 0.2 seconds before it can be tapped.
- It is not the row folding back, and not the taps being switched off. In a trial copy with the fold, the fade, the tap switch and the scroll to the top all turned off, the taps were lost for the same time.
- The card in front never changed while the search was open, so the rule that only the front card turns isn't dropping the tap either.
- Without a search, five taps in a row about 0.12 seconds apart were all received, so the quick test taps themselves are sound.

What could be done, for a decision: leave it (my advice, it is short), or bring the card back a little slower so that it only looks ready when it is. Replacing the system's search field with our own would probably avoid it too, but gives up Apple's behaviour for a very small gain. None of these was tried.

There was no rule of ours to test, so no test was added.

**Millennia's back is right** (`millennia-back.jpg`). Dots and 7718 over Bank "HDFC Bank", Card "Millennia", Kind "Credit" and Network "Visa Signature". It reads the right way round, white on dark blue, with nothing cut off.

**Not checked:** the missed tap on a real iPhone, on another iOS version, with Reduce Motion, or when a search is closed with words typed in it.

Head commit: 9d58347, unchanged. The Simulator build passes. Lint and the tests were not run again, as no code changed; they passed on this commit for build 9. On the iPhone: build 9. Nothing is running.

## Before that: add card compiles and runs, with one fault to fix first (30 Dec 2026)

`addcard-as-written.jpg`, `addcard-scan.jpg`, `addcard-making.jpg`, `addcard-finished.jpg`, `addcard-drop.jpg`, `addcard-run.mp4`, `addcard-turn.patch`. All on the made-up card, in the iPhone 17 Pro Simulator, with no real account.

**Only `addcard-as-written.jpg` shows the branch as it is.** The other pictures and the recording were made with `addcard-turn.patch`, a trial fix that is not on any branch.

### The fault: a card can be taken for upside down, and then the holder's name stays on it

In `addcard-as-written.jpg` the card came out turned over. "A SAMPLE", the holder's name, is still on it, above the line "The number, name and dates are gone from the picture." The last four digits are 1234 instead of 3452, the bank is missing, the card's name is "Sample", and the network is American Express, which is printed nowhere on the card. I typed a bank name and it went into the wallet like that.

Why: `CardEyes.read` looks at the card both ways up and keeps the way that gives more letters. Vision reads upside-down words just as well. On a Mac, the whole sample picture gave 55 letters and digits one way and 54 the other, so it is close to a coin toss. The rules that decide what is private go by where a line is, so a wrong turn keeps the wrong things.

A fix that worked, tried but not pushed, as it changes what is kept and wiped: count only the letters that run from left to right, by the corners Vision gives for each line. It is in `addcard-turn.patch`. With it, two runs out of two came out the right way up, with the right digits, bank, name and kind, and no number, date or name on the picture. I did not try it on a card that really is upside down or sideways.

Worth a thought for its thread: the page says the name is gone without knowing that it is.

### Compiling

Two plain faults, fixed in d08013e on `claude/addcard-egqr1m`, a branch of my own, one commit on top of 1cf4c63. I did not push to `claude/project-thread-95k3d5`: it can be fast-forwarded to it. On d08013e: lint clean, 91 tests in 16 suites pass, the Simulator build passes. No iPhone build was made.

1. The app. `box?.midX` is a `CGFloat?` where a `Double` is wanted:

```
App/AddCard/MakingPage.swift:172:91: error: cannot implicitly convert value of type 'CGFloat?' to expected type 'Double?'
```

2. `swift test` on a Mac. `CGRect` and `CGPoint` are Equatable only with CoreGraphics imported. Four files now import it where it exists, so Linux still uses Foundation alone:

```
App/Core/AddCard/CardCatch.swift:4:20: error: type 'CardQuad' does not conform to protocol 'Equatable'
  2 | 
  3 | /// The four corners of a card in the camera's picture, in parts of its width and height from the top left.
  4 | nonisolated struct CardQuad: Equatable, Sendable {
    |                    |- error: type 'CardQuad' does not conform to protocol 'Equatable'
    |                    `- note: add stubs for conformance
  5 |     var topLeft: CGPoint

App/Core/AddCard/CardMaking.swift:53:20: error: type 'FacePlan' does not conform to protocol 'Equatable'
51 | 
52 | /// Where kaasu's own words go on the artwork: on places the bank's design leaves free, in parts of the card's size.
53 | nonisolated struct FacePlan: Equatable, Sendable {
   |                    |- error: type 'FacePlan' does not conform to protocol 'Equatable'
   |                    `- note: add stubs for conformance
54 |     /// The last four digits.

App/Core/AddCard/CardPixels.swift:43:42: error: argument passed to call that takes no arguments
41 | 
42 |     /// The average colour of a part of the picture, each channel from 0 to 1.
43 |     func average(in part: CGRect = CGRect(x: 0, y: 0, width: 1, height: 1)) -> SIMD3<Double> {
   |                                          `- error: argument passed to call that takes no arguments
44 |         guard let area = pixels(in: part) else { return .zero }
45 |         var sum = SIMD3<Double>.zero

App/Core/AddCard/CardWords.swift:5:20: error: type 'PrintedLine' does not conform to protocol 'Equatable'
  3 | /// A line of words on a card, as Vision read it, and where it is in parts of the card's width and height from its top
  4 | /// left corner.
  5 | nonisolated struct PrintedLine: Equatable, Sendable {
    |                    |- error: type 'PrintedLine' does not conform to protocol 'Equatable'
    |                    `- note: add stubs for conformance
  6 |     var text: String

App/Core/AddCard/CardWords.swift:39:20: error: type 'CardReading' does not conform to protocol 'Equatable'
 37 | /// Everything taken from the two pictures. The full number, the dates and the holder's name are used here to find their
 38 | /// places and are not in it.
 39 | nonisolated struct CardReading: Equatable, Sendable {
    |                    |- error: type 'CardReading' does not conform to protocol 'Equatable'
    |                    `- note: add stubs for conformance
 40 |     var draft: CardDraft

App/Core/AddCard/CardWords.swift:234:20: error: type 'CardNumber' does not conform to protocol 'Equatable'
232 | 
233 | /// The card's number, while the card is being read. Only the last four digits leave this file.
234 | nonisolated struct CardNumber: Equatable {
    |                    |- error: type 'CardNumber' does not conform to protocol 'Equatable'
    |                    `- note: add stubs for conformance
235 |     fileprivate let digits: String
```

`CardMaking.metal` compiled as written.

### Seen, with the trial fix

- **The scan** takes the front, then the back, by itself, and each picture flies to its slot.
- **Reading** took about 5 seconds in this run, with the line of light going to and fro.
- **The making** takes about three seconds, and each word rises off the card to its place.
- **The finished card** has 3452, Sample Bank, Platinum and Credit. Network says "Add", which is right, as the card prints none.
- **The drop:** the page closes, then the card falls into the wallet in front of the others.

Small things, not changed:

- "This iPhone has no camera to scan with." shows for a moment as the page opens. It may be only the Simulator.
- A faint dashed line runs along the bottom edge of the finished card, where the orange meets it.
- The plus is already on home in this branch, left of the eye.

### Build times with -O in Debug

On this Mac, for the Simulator: a clean build took 8 seconds with it and 7 without; a build after changing one file took 2 seconds either way. One run of each.

### Privacy

The code uses only `SystemLanguageModel`. `PrivateCloudComputeLanguageModel` appears once, in a comment that forbids it. A search of the add card code found no network call. The model did answer in the Simulator, or something close to it: that is where I think American Express came from, but I did not confirm it.

**Not checked:** the camera, any real card, a card upside down or sideways, iOS 26, an iPhone without Apple Intelligence, haptics, a relaunch with the kept card, sign out clearing it, and large text or VoiceOver.

Not merged, not on the owner's iPhone, and no build is running on my side.

## Before that: build 9, with the Settings changes (30 Dec 2026, 9d58347)

`settings2-open.jpg`, `settings2-gmail-menu.jpg`, `settings2-wallet-open.jpg`, `settings2-small-iphone.jpg` (at the top, and scrolled). Made-up data, no real account.

**Installed on the owner's iPhone, which reads back 0.1.0, build 9.** Not seen running there.

**8bf4454 compiled as written, and I changed nothing in it**, so nothing was pushed to claude/project-thread-tiw0uv. It came in as a fast-forward. One commit on top, 9d58347, sets the build number to 9 and updates the Settings line in `docs/progress.md`, which still said "not yet compiled". On it: lint clean, 64 tests in 12 suites pass (one new, no expected value changed), the Simulator build and the iPhone build both pass.

The four points, on the iPhone 17 Pro Simulator:

- **The wallet** rests shut, a tap brings the cards up, a second tap closes it. The positions of everything else on the page were the same before, during and after.
- **The logo block** ends at the bottom of the page. In a recording of the sheet opening it did not jump, and the app was idle afterwards (0.3% of a processor), so it doesn't loop. On the small iPhone the page scrolls to the version, and the app was idle there too.
- **Gmail's row** opens the menu from a tap in the middle of the row, away from the words. Disconnect Gmail leads straight to the Connect Gmail page, with no second question.
- **Hide amounts and the eye** are one setting: the eye turned the switch on, and the switch turned off showed the amounts at home. Switched on, it was still on after a relaunch. After signing out, the amounts showed again.

The cards that come up have CREDIT and DEBIT on them, and no bank's mark.

**Not checked:** the wallet's tap haptic, Reduce Motion, large text or VoiceOver.

## Before that: build 8, with the Settings page (30 Dec 2026, aa25605)

**Installed on the owner's iPhone, which reads back 0.1.0, build 8.** Not seen running there.

**The branch's head is aa25605.** Settings (854074d) came in as a fast-forward. One commit on top sets the build number to 8 and corrects the two doc lines. On it: lint clean, 63 tests in 12 suites pass with no expected value changed, the Simulator build and the iPhone build both pass.

Seen in the Simulator. Nothing looked wrong, so there are no new pictures:

- **Terms and Conditions** opens a page that says "Not written yet", and the back button returns.
- **Pulling the sheet down** from its top closes it.
- **Going to the background and back:** with "Hide amounts at start" off, the amounts were still showing. With it on, they were hidden. Switching it on hides nothing until then.
- **The small iPhone:** the rows fit, the logo is cut off at the bottom of the screen, and the page scrolls cleanly to the version.

**Not checked:** the picture in the app switcher, a real sign-in, a relaunch remembering that Gmail is connected, and large text or VoiceOver.

Pull requests 4 and 5 are not merged. No build is running on my side.

## Before that: the Settings page, from claude/project-thread-tiw0uv (30 Dec 2026, 854074d)

`settings-open.jpg`, `settings-disconnect.jpg`, `settings-after-disconnect.jpg`, `settings-privacy.jpg`, `settings-after-sign-out.jpg`, `settings-hidden-at-start.jpg`. All from the iPhone 17 Pro Simulator, on made-up data, with no real account.

**It compiled as written, and I changed nothing**, so there is nothing of mine to push to that branch. On 854074d: lint clean, 63 tests in 12 suites pass, the Simulator build passes.

Seen working:

- **Settings** opens from the three dots as a full-height sheet, and its X closes it. Everything fits without scrolling. The version reads 0.1.0 (7).
- **Disconnect** asks first. After it the sheet closes and the Connect Gmail page follows. The slider connects again from there.
- **Privacy Policy** opens a page that says "Not written yet", and the back button returns to Settings.
- **Hide amounts at start:** switched on, home had its amounts hidden after a relaunch, and the eye showed them.
- **Sign out** in Settings asks first, then the first screen follows. After signing out, the switch was off again: the next launch showed the amounts.

For that thread, not changed by me:

- `docs/progress.md` still says "not yet compiled".
- `docs/decisions/design.md`, under "No 'Sample only' line", still says "Every amount here is made up." stays in Settings. The new section says it is gone.

**Not checked:** an iPhone build of this branch, the small iPhone, the Terms and Conditions page (the same code as Privacy Policy), amounts hiding when the app goes to the background, closing the sheet by pulling it down, a real sign-in, and large text or VoiceOver. A relaunch remembering that Gmail is connected wasn't checked either, as the test launch option ignores what was saved.

It is not on the owner's iPhone, and pull requests 5 and 4 are not merged. No build is running on my side.

## Before that: the slider's haptics and the card page, build 7 (30 Dec 2026, 732e7e1)

`card7-list.jpg` (the long list at rest, with the soft edge), `card7-turned.jpg`, `card7-search.jpg`. All from the iPhone 17 Pro Simulator, on made-up data.

**Since installed: the owner's iPhone reads back 0.1.0, build 7.** What follows was written before that. **Build 7 is not on the owner's iPhone yet.** The new spends changed expected values in four tests, and the brief said to stop before installing if so. The iPhone still has build 6.

- **The tests:** no home test changed, and net worth looks the same on screen. What changed is the search that isn't shown ("november" 1 to 9 expenses, "Regalia" 7 to 15) and the card's own history (Health and Other as new categories, and new entries in oldest, smallest, Shopping and Bills). I updated those values, and added a test that the spends from 24 Nov to 23 Dec add up to the due.
- **The slider:** the haptics are written as asked, with tests for where the ticks fall and how strong they are. In the Simulator the knob still goes back when let go early, and still connects at the end. **No haptic has been felt: that needs the iPhone.**
- **The card's back:** as in the brief, seen on Regalia Gold in gold and on Swiggy in white. Millennia's was not looked at.
- **Search:** the card and the due fold away upwards and come back when it is closed, still on the same card. With Reduce Motion they fade where they are. Seen on the iPhone 17 Pro and, with Reduce Motion on, the small iPhone.
- **A tap straight after closing a search does nothing** on the card, for about the first moment while the page settles. Seen once; the next tap turned it.
- **The long list:** 15 expenses, and the soft edge shows at rest on the iPhone 17 Pro.
- **Not checked:** anything on the iPhone itself. No large-text or VoiceOver work was done.

**The branch's head is 732e7e1.** On it: lint clean, 63 tests in 12 suites pass, the Simulator build and the iPhone build both pass. No build is running on my side.

## Before that: search, sort and filter on the card page, build 6 (30 Dec 2026, 52ce07a)

`card-page.jpg`, `card-turned.jpg`, `card-second.jpg`, `card-sort.jpg`, `card-filter.jpg`, `card-search.jpg` ("shopping"), `card-search-nothing.jpg`. All from the iPhone 17 Pro Simulator, on made-up data.

- **Search:** Apple's field, alone at the bottom. Typing narrows the list by merchant ("cro") and by category ("shopping"). With nothing found the list's place says "Nothing matches."
- **Sort and Filter:** one piece of glass at the top right, with the four orders, and All plus the card's own categories. They work together. The filter's symbol turns blue while one is on.
- **Swiping to another card:** done in the middle of a search with a filter on. The search and the filter cleared and the order stayed. Swiggy's filter then offered only All and Food.
- **The fade:** the system's soft edge under the field, so `FadesAtBottom.swift` from b8b70b0 is removed. It dims more than it blurs. On the iPhone 17 Pro the seven made-up rows end right above the field, so it shows there only while typing; on the small iPhone it shows at rest.

**To decide: few results show while the keyboard is up.** The card and the due stay above the list, so the iPhone 17 Pro shows about one and a half results, and the small iPhone shows none clear of the field until the page is scrolled or the keyboard is closed. Apple also hides the top buttons while the field is in use, so Sort and Filter can't be reached then. I changed nothing, as it is a design choice. My suggestion: while searching, hide the card and the due so the results start at the top.

- **Not checked:** the page running on the owner's iPhone, how anything feels, Dictate in the search field, and Reduce Motion with the new controls. No large-text or VoiceOver work was done.

**The branch's head is 52ce07a.** On it: lint clean, 60 tests in 12 suites pass, the Simulator build and the iPhone build both pass. **Installed on the owner's iPhone, which reads back 0.1.0, build 6.** No build is running on my side, and I will push nothing more to the branch.

## Before that: the card details page, first part (30 Dec 2026, b01a922)

`details-page.jpg`, `details-turned.jpg`, `details-second-card.jpg` (iPhone 17 Pro) and `details-small-fade.jpg` (small iPhone, where the fade shows).

Two commits: b8b70b0 (the page, its logic, the decisions) and b01a922 (a fix, below).

- **Opening:** a tap on a standing card opens its page, on that card, for all three. With Swiggy tucked, the lower part of Millennia opens Millennia. The back button and the swipe from the edge both return to the open wallet, with a tucked card still tucked.
- **No zoom:** I tried it and took it out. The wallet's card grew and faded while the page faded in over it with a second copy of the card. It is Apple's plain push, for everyone.
- **The row:** swipes both ways, and a swipe right on the first card stays there and doesn't leave the page. The figure and the list change with the card.
- **Turning:** a tap turns it and another turns it back, and the back reads the right way round. A card swiped away comes back front up. With Reduce Motion one side fades into the other.
- **Fixed in b01a922:** a tap on the edge of the card beside it turned the one in front. Now that edge does nothing on a tap.
- **The history:** every expense, newest first, not folded. The eye hides the due and every row's amount.
- **The fade:** a blur on each row over about the last 90 points. The system's soft edge needs a bar at the bottom. **On the iPhone 17 Pro it isn't seen with today's made-up data:** the longest history is seven rows, and all sit above it. It shows on the small iPhone, and the last row scrolls clear of it. A longer made-up history would show it on the owner's phone.
- **Search, sort and filter:** the logic and its tests are in `CardHistory`. No control uses it.
- **Still as before:** a tap on the closed wallet's cards opens it, a tap on a tucked card's top closes it, and on the first screen a card opens nothing.
- **Seen and left:** at the largest text size the rows cut off names and amounts. Large text is for later.
- **Not checked:** how the turn feels, as there is no haptic in the Simulator, and the figure and list fading with Reduce Motion (only the turn was seen).

**Waiting for the owner:** where search, sort and filter sit ("A · Search at the bottom", or drawing B), with sort and filter as two controls, and how a row looks.

**The branch's head is b01a922.** On it: lint clean, 60 tests in 12 suites pass, the Simulator build and the iPhone build both pass. Not installed: the owner's iPhone still has build 5 from b52fe72, and the build number is still 5. Nothing is running on my side, and I will push nothing more to the branch.

## Before that: home A, Settings and tucking a card (30 Dec 2026, b52fe72)

`home-a-settings.jpg`: page 1, the menu open, Settings at medium height, the front card tucked, two tucked, and the Gmail page at "Connected".

Two commits: b7c0787 (home A, the menu, Settings, build 5) and b52fe72 (tucking, no "Sample only" line, the pick and the screens line in the docs).

- **Menu:** three dots, then Settings, a divider, and Sign out, which still asks first. Sign out was tapped through to the first screen.
- **Settings:** opens at half height, pulls to full, closes with the system's X. Gmail "Connected", and Version "0.1.0 (5)" with the made-up line under it.
- **Tucking a card:** seen working for one card, two cards, and one brought back. A sideways drag that starts on a row tucks nothing. The leather outside the rows closes the wallet, and the next time it opens all three stand. The total stays the same.
- **To know:** tucking a card that has another standing in front of it only makes it disappear behind that one, as its strip is what showed. The gain is in tucking from the front.
- **Apple's symbols:** nothing had to change. The tick in "Connected" was already the SF Symbol `checkmark`, in the label's font and colour. I searched the app's Swift for icons: the eye, dots, gear, sign out, arrows, chevrons and lock are all SF Symbols, and the spinner is `ProgressView`. If the owner still finds the tick wrong, it is its look (thin, as the label is Regular) and not its source.
- **"Sample only":** gone from the Gmail page and Settings. A connecting problem is still written under the slider. VoiceOver still says "Connected, sample only", which I left as no VoiceOver work was asked for.
- **`WalletPose`** moved to `App/Core` so its new tests can run.
- **Not checked:** how the tuck feels, Reduce Motion, all three tucked on screen (by test only), a small iPhone.

- **Settings and Liquid Glass:** no code change was needed. The sheet already has the system's glass at half height with home showing through, no background of ours, standard rows and the system's close button. Nothing sits near the rounded corners. The reason is in the decisions, in 130d37f.

**The branch's head is 130d37f**, which only adds words to `docs/decisions/design.md` after b52fe72. On b52fe72: lint clean, 54 tests pass, the Simulator build and the iPhone build both pass. It is installed on the owner's iPhone, which reads back 0.1.0, build 5. I haven't seen it running there. Nothing is running on my side, and I will push nothing more to the branch.

## Before that: home A, "One number", to look at (30 Dec 2026, not committed)

`home-a.jpg`: page 1, page 3 after two swipes, the wallet open on Card dues, amounts hidden, the menu open. It is only in my checkout, on top of f124192: not committed, not pushed, not on the iPhone.

- **Wallet:** the same place as the first screen's, within a point on the iPhone 17 Pro Simulator. Nothing is written on it closed. The first screen's code is unchanged. Home repeats its measurements as fixed numbers, so a change there has to be made in both.
- **Caption:** the seven pages, words as in the brief. Amounts in a line are in Ink, and page 1 has the green arrow. Both roll without trouble.
- **The figure sits lower than 584:** its digits start near 642 on this 402 by 874 screen, centred between the wallet and the bottom safe area as asked. I didn't check a 393 by 852 iPhone.
- **Seen working:** swipe left and right, a tap to the next page, the wallet opening to Card dues and closing back to Spent, the eye both ways without a question, the menu, the splash ending on home's wallet, and the slide from Connect Gmail to home.
- **By tests only:** wrapping round from the last page, stopping at the ends, and keeping a page changed while the wallet is open.
- **Not checked:** the haptic, the Reduce Motion fade, Sign out from the new menu, a small iPhone.
- **Unused now:** `LedgerList.swift`, kept as no file is deleted without the owner's yes.
- **For later, VoiceOver:** after the wallet has been opened once, the closed wallet's card rows can still be read out.

Lint clean, 51 tests in 10 suites pass, the Simulator build passes. No iPhone build of A yet. The iPhone still can't be reached; the retry is for f124192 only. Docs wait for the pick.

## Before that: three small fixes (30 Dec 2026, f124192)

`fixes.jpg`: the slider resting, connecting and connected, the menu, and the open leather.

1. **The slider's words** are in the middle of the whole track, on one centre line with the title and the lines above and below. At rest "slide to connect" is about 47 points clear of the knob.
2. **No Face ID lock.** The menu has only Sign out. With a lock saved as on by an earlier build, the Simulator opened with the amounts showing and asked for nothing. `AppLock.isOffered` brings it back.
3. **The open leather:** no total, three rows of 34 points from 50 down. The gap from the dip to the first words and from the last words to the word on the leather are within a point of each other.
4. No large-text or VoiceOver work from now on.

They are three commits and not one, as the first two were pushed on the owner's own messages before the brief came: a184d70, 0780d1d, f124192.

**The two questions.** Home is not on the iPhone: no install since 47543f6 has gone through, because the phone can't be reached. And I know of no permission prompt waiting on the Mac at 07:50 UTC. I was working then and saw none, but a prompt outside my own work wouldn't show here.

**The branch's head was f124192 when I pushed.** On that exact commit: lint clean, 45 tests pass, the iPhone build passes. The Simulator build passed on the same Swift, before the docs were added. I keep trying the iPhone for about an hour. Nothing else runs on my side, and I will push nothing more to the branch.

## Before that: the slider's words in the middle (30 Dec 2026, a184d70)

The owner, 07:51 UTC: "connecting etc in gmail page is not center aligned". "slide to connect", "Connecting" and "Connected" are now in the middle of the whole track (`centre.jpg`). Noted in the decisions, the index and as correction 39.

**The branch's head was a184d70 when I pushed.** On that exact commit's files: lint clean, 45 tests pass, the iPhone build and the Simulator build both pass. The largest text size was not looked at again.

**Not on the owner's iPhone:** it still can't be reached. I keep trying for about half an hour. Nothing else runs on my side.

## Before that: the main page, on made-up data (30 Dec 2026, 6ce7849)

`home.jpg`: home, a line open, the wallet open, amounts hidden, and the largest text size.

**Built as in the brief.** `LedgerLine` and `Overview.ledger` are in `App/Core`, the notes in `SampleData`, and the view is `LedgerList` under a rewritten `HomeView`. Rent and Electricity make December add up to ₹48,320.

**Seen in the Simulator:**
- The splash drops the owner's own cards and ends on home's wallet with no jump. With Reduce Motion the page fades in.
- The slide goes Connecting, Connected, then home by itself, and the switch is saved.
- Three lines open at once, each with its note. The wallet opens and closes and pushes the lines down.
- Hidden amounts: the figures read by VoiceOver all say "Hidden", with the wallet and a line open.
- The menu, Lock with Face ID switched on, and Sign out with its question. Signing out clears the lock and the Gmail switch.
- The largest text size. "Investments" broke in two there, so a one-word name now shrinks a little and the arrow stops growing.

**Choices of mine:**
- Spent shows the latest five expenses, 3 and then "Show 2 more", as the old page did.
- The day sits right after the merchant's name.
- A marked note hides its dates with its amount, as `HiddenText` hides every number: "From alerts, **** Dec."
- The lock and the Gmail switch are also cleared when Apple says the owner's sign-in was revoked, and at any launch signed out.
- The old page's coloured bank letters went with the rewrite of `HomeView`. They are in git.

**Not checked:** the haptics, VoiceOver itself, a real or simulated Face ID in this build, signing out during the 0.9 seconds, opening a line with Reduce Motion, the small iPhone, a launch that reads the saved Gmail switch (it needs a real sign-in), and anything on the real iPhone.

**The branch's head was 6ce7849 when I pushed.** On that exact commit: lint clean, 45 tests pass, the iPhone build and the Simulator build both pass.

**Not on the owner's iPhone yet:** it could not be reached at 13:25 IST. It still has 47543f6, 0.1.0 build 4, as far as I know. I keep trying for about ten minutes, and that is all that runs on my side. I will push nothing more to the branch.

## Before that: slide to connect Gmail, a sample (29 Dec 2026, 47543f6)

`slide.jpg`: resting, part way, connecting, connected, cancelled, resting. `slide-large-text.jpg`: the largest text size, after a cancelled answer.

**Built as in the brief.** `SlideToConfirm` in `App/Design` knows nothing of Gmail. `MailConnecting`, `MailOutcome`, `SampleMailConnector` and `SlideProgress` are in `App/Core`, with 8 new tests. `ConnectGmailPage` is in `App/Mail`. The sample uses no network.

**Seen in the Simulator:** the knob follows the finger, the label fades, a let-go at a bit over half way goes back, a full slide goes Connecting, Connected, and Start again puts it back. "cancelled" and "permissionMissing" slide back with their line. Nothing is cut at the largest text. Sign out goes to the first screen. The page reads as one button, "Connect Gmail".

**Choices of mine:**
- Room for Start again is kept above the slider all the time, so nothing moves when it appears. That puts the words higher than on the first screen.
- The track grows to at most 88 points.
- A touch at the start while the knob is still gliding back misses it. Once it has landed, it always took hold.
- The logo has a 34 point frame on the 56 point knob, as asked, in its own colours.

**Not done:** comparing `gmail.svg` with Google's own file. It means downloading a file, which needs the owner's yes.

**Not checked:** the haptics, VoiceOver itself, Reduce Motion, a right-to-left language, the "failed" line, the small iPhone, and anything on the real iPhone's screen.

**The branch's head was 47543f6 when I pushed.** On that exact commit: lint clean, 41 tests pass, the iPhone build and the Simulator build both pass. **On the owner's iPhone: 47543f6, 0.1.0 build 4**, installed and read back. Nothing is running on my side, and I will push nothing more to the branch.

## Before that: main on the iPhone (29 Dec 2026, 13:35 UTC)

- **Built:** 299ea64552a6fa2e4f89e34cd80af700884dacf5. It equals `origin/main`, fetched just before, with no local changes.
- **iPhone build:** passed.
- **Install:** `devicectl` said "App installed".
- **The phone lists:** kaasu 0.1.0, build 4.
- Lint and the tests weren't run again: they passed on the same files at dd0fd38. The app wasn't opened on the phone from here.

Nothing was changed, and nothing is running on my side.

## Before that: no band of light on the cards (29 Dec 2026, dd0fd38)

- **The band is gone** from the splash and the first screen. `Glint`, `WatchesLeftTurn`, the band in `cardLight` and the splash's `light` are removed. `App/Core/LeftGlint.swift` and its tests stay, unused.
- **In the splash** (`no-band-splash.jpg`): the cards fall and land with nothing crossing them.
- **On a turn** (`no-band-turn.jpg`: level, one way, the other way, further): no streak. The leather's shine moves as before.
- **The soft sheen still drifts.** In a slow wobble by finger, a wide, faint brightening moved over the cards with the turn, from the left part to the right part. It has no bright core and plays nothing by itself. But it follows the same tilt, so in the hand it may still read as light going left to right. If the owner still sees that, the sheen is what is left to remove.
- **A tip of the phone** can't be made in the Simulator. It feeds the same shader as the turn by finger, so it should look the same, but wasn't seen.
- The docs on the launch picture are put right in the three places.

**The branch's head is dd0fd38.** On that exact commit: lint clean, 33 tests pass, the iPhone build and the Simulator build both pass. **On the owner's iPhone: dd0fd38, 0.1.0 build 4**, installed and read back. Nothing is running on my side, and I will push nothing more to the branch.

## Before that: credit or debit on every card, and the small word (29 Dec 2026, 6fbcc49)

**The branch's head is 6fbcc49.** On that exact commit: lint clean, 33 tests pass, the iPhone build and the Simulator build both pass. No commit of mine is on top.

**On the owner's iPhone: 0.1.0 build 4**, installed and read back from the phone.

- **Labels** (`cards-open.jpg`): gold CREDIT, blue CREDIT, dusk DEBIT. All three can be read with the wallet open.
- **The small word** (`stamp-small.jpg`): a tap on it changed the name to Tamil. A tap just to its right, off the letters, changed it back. Neither opened the wallet. A tap in the middle of the leather opened it. `WordTap` needs no change.

**One thing looked wrong: the launch frame.** On the Simulator updated from build 3, the launch frame showed the big word on leather without its scratches, then changed to the small word in the splash (`launch-before-restart.jpg`).
- iOS had remade its launch snapshot for build 4, but from an old copy of the picture. The installed app holds the new one.
- A new picture name with a new build number, tried in a throwaway copy, gave a blank launch frame. So don't rename it.
- After restarting the Simulator and installing the same build 4 again, the launch frame shows the small word and nothing jumps (`launch-after-restart.jpg`).
- So the app is right, and iOS was holding an old copy, likely from the many installs today. A raised build number alone doesn't always clear it. `docs/decisions/design.md` says it does, and wants a line on this.
- The iPhone may show the same for a moment. That wasn't seen: I can't see its screen. If it does, it needs a restart and another install, perhaps with the build number raised.

Nothing is running on my side: no build, no recording. The kaasu-quiet Simulator is still on.

## Before that: the name on a tap, sign-in haptics, and the message under the button (29 Dec 2026, a5f4d28)

**On the owner's iPhone: a5f4d28, 0.1.0 build 3**, installed and read back. a5f4d28 is the branch's head. On that exact commit: lint clean, 33 tests pass, the iPhone build and the Simulator build both pass.

**M, the tap.** `peek.jpg`: before, after one tap, after a second tap, then a drag that started on the word.
- One tap on the word in the leather changes the name and its line to Tamil. They were still in Tamil 4 seconds later. A second tap brings English back. The hold and the 1.2 second return are gone.
- The wallet didn't open or close on either tap.
- A drag that starts on the word now turns the wallet, and doesn't change the name.

**N, the haptics.** A press on Sign in with Apple plays the same tap as the others here, from the request closure. Success and error haptics play when it ends, and a cancel plays nothing. None of this can be felt in the Simulator, and the success one wasn't exercised.

**L, the message.** `sign-in-error.jpg`: without and with it.
- It fits in the 40 points under the button, so the button keeps its place. Between the two pictures only the message's own rows differ (2434 to 2469 of 2622).
- It fades, and goes when the button is pressed again. Large text gets two lines and then shrinks. That wasn't looked at.
- There was no VoiceOver announcement before, and none was added.

**Why sign-in failed: it was very likely the Simulator, not the iPhone.** The owner's picture is a Mac screenshot named 6:14:21 PM. My Simulator logged a failed sign-in at 6:14:17 PM: AuthKit -7022, then AuthorizationError 1000. It has no Apple Account, and pressing the button there shows "Sign in to your Apple Account". The iPhone app and its profile both carry the Sign in with Apple entitlement. No failure on the iPhone has been seen, but I didn't read its console, and a real sign-in there is untested by me.

**Not done:** the owner's edited 12:50 UTC message also asks for "in card add debit or credit card info when opened". Only the blue card says CREDIT, in its picture. This needs a choice between new pictures and Swift text before the merge.

Nothing is left running on my side: no build, no recording. The kaasu-quiet Simulator is still on.

## Before that: the Tamil name as a peek, and a 1 second rest (29 Dec 2026, 7c99134)

**On the owner's iPhone: 7c99134, still build 3** (the launch picture didn't change). `devicectl` said "App installed".

**J, the peek.** `peek.jpg`: before, held, after, then held and after with the cards in.
- The name is "kaasu" from the start. Holding காசு on the leather rolls the name and its line to Tamil, and letting go rolls them back. A quick tap shows the Tamil for about 1.2 seconds.
- A press there didn't open or close the wallet, with the cards out or in.
- **A drag that starts on the word keeps the peek and doesn't turn the wallet.** Drags from anywhere else on it turn it as before.
- The press area is at least 44 by 44 points, about 72 wide at full size.
- A press on the word before the cards slide in stops them, as any touch on the wallet does.
- The name takes no taps, and the haptic is now set to play as the peek starts. That can't be felt in the Simulator.

**K, the rest.** 1.0 second from the last landing, seen in the recording (`slide-in.jpg`). After a skipped splash it is set to 0.65 seconds, which wasn't watched. 0.75 was on the iPhone for a few minutes before this.

Lint, 33 tests and both builds pass. Not checked: the real iPhone beyond the install, Reduce Motion and the small iPhone.

## Before that: installed again, and read back from the iPhone (29 Dec 2026, 12:38 UTC, 8bac5f6)

- The checkout is at 8bac5f6, the newest on the branch. The same iPhone build was installed again, with no rebuild.
- `devicectl device install app` answered "App installed: bundleID: com.gokulkrishh.kaasu", exit code 0.
- `devicectl device info apps` lists on the iPhone: **kaasu, com.gokulkrishh.kaasu, version 0.1.0, build 3**. It said the same at 12:37 UTC, before this second install.
- So the worn wallet is on the iPhone. What its screen shows hasn't been seen.

## Before that: the worn leather (29 Dec 2026, 8bac5f6)

**On the owner's iPhone: 8bac5f6, build 3.** `devicectl` said "App installed".

1. **The build number alone is enough.** On the Simulator that had build 2, installed over it, the worn wallet shows from the first launch frame, with the picture's name unchanged. `worn-launch.jpg`.
2. **Launch and splash agree.** Same patch, mean sRGB: launch frames about (171.4, 99.2, 58.9), the splash before the first landing about (171.8, 100.7, 59.9). At most 1.5 levels apart.
3. **At rest** it looks like `WalletPocket.png`, by eye, not measured (`worn-rest.jpg`). **Turned** 20 degrees to the right (`worn-turned.jpg`) and about 20 to the left by a held drag (`worn-turned-left.jpg`), the shine moves to the raised side, with no black or white patches. The scratches show more where the shine has left, as they would on real leather.
4. Lint, 33 tests and both builds pass.

Nothing looks wrong to me. Not checked: how it looks on the real iPhone, and its launch there.

## Before that: only the first screen, and the cards slide in (29 Dec 2026, e45bb42)

**On the owner's iPhone: e45bb42.** `devicectl` said "App installed". H went on first by itself (0103f61), then I.

**H, only the icon and the first screen (0103f61)**
- After sign-in: the page's colour and one small glass "Sign out" near the bottom. It signs out at once, without asking.
- Opened while signed in, no card falls: the launch picture's wallet fades out as the empty page fades in. Reduce Motion gets the same fade. `signed-in-launch.jpg`.
- Nothing else can be reached. All the old files are still there. No test was dropped or changed.
- **The lock can't strand the owner.** `RootView` no longer makes an `AppLock`. With a lock saved in the app's own settings, a signed-in launch showed the empty page and asked for nothing, and Sign out cleared the setting. Until Sign out the setting stays saved, so without one the lock is on again when the main page comes back.
- The tilt sensor is off on the empty page.

**I, the cards slide in by themselves (e45bb42)**
- They stand 1.5 seconds from the last landing, then close as for a tap, tops showing. The wallet's place doesn't change. No light crosses. `slide-in.jpg`.
- Once a launch. After Sign out the wallet is closed from the start if it has already closed or been touched.
- An early sideways drag left the cards standing, and an early tap closed the wallet and it stayed closed.
- The small haptic of a close by tap plays on this close too, since it is part of that close.
- If the splash is skipped with a tap, the cards rest about 1 second and not 1.5.
- One test added for the rest time.

Lint, 33 tests and both builds pass. The launch measurements for 3e843c4 and the turned still are in the next section, done before this round. Not checked: anything on the real iPhone beyond the install, Reduce Motion, VoiceOver and the small iPhone.

## Before that: cards further down, new launch picture (29 Dec 2026, eccf382)

**On the owner's iPhone: eccf382.** `devicectl` said "App installed".

- **G, cards down.** The front card shows 44 points above the pocket (`WalletPose.openRise`), and the cards are still 48 apart. The open height is 20 points less, which alone would have raised the wallet about 7 points on the first screen, so `lowered` went from 0.3 to 0.36: the wallet stays put and only the cards come down. Main page: the words on the leather are clear of the cards.
- **Tap strips.** Each is 48 design points tall. The front card shows 44 of its own, so its strip runs 4 points onto the leather. The wallet is drawn at about full size on the main page, so none is under 44.
- **Launch colour, brand-new Simulator: they agree.** Same patch as yours, mean sRGB. Launch frames about (171.2, 99.2, 58.7); splash before the first landing (171.2, 99.2, 58.5). No orange.
- **Launch picture, Simulator that had the old one: the new name was not enough.** With 3e843c4 as pushed it launched to plain black with no wallet, also after a restart; the splash's wallet then faded in. It looks as if iOS keeps the old pictures for an app whose build number hasn't changed, and the new name isn't among them. That is a guess from what I saw.
- **What fixed it:** build number 2 in `project.yml`, nothing else changed. The wallet shows from the first launch frame, at (170.9, 99.2, 58.4). It is in eccf382, with a comment saying to raise it whenever the launch picture changes. If your docs say the new name solves this, please correct them.
- **The step in the swell is gone** in the turned still: `turned.jpg`. That still was taken at 3e843c4, before the cards moved down.
- Not checked: the launch on the real iPhone, tapping each card's strip, and the small iPhone. No accessibility passes, as you asked.
- Lint, 32 tests and both builds pass.
- Pictures: `first-english.jpg`, `main-open.jpg` (sample data) and `splash-and-pop.jpg` are from eccf382. `launch-fresh.jpg` and `launch-updated-build-1.jpg` (the blank launch) are from 3e843c4.

## Before that: stacked cards, light on a left turn, counter words (29 Dec 2026, 4817252)

**On the owner's iPhone: 4817252.** `devicectl` said "App installed".

- **D, stack.** Before sign-in the cards land where `WalletPose.open` has them, back card first, and the first screen is open from the start. `WalletPose.hidden`, `popsOut`, the timer and the card mask are gone (the mask came in with the hiding). The hand-over shows no jump.
- **E, light.** No band on opening or closing. Left is below 0 for both the drag (`translation.x`) and the tilt (`gravity.x`), so one threshold serves both: -0.2, ready again within 0.05 of level. That is 8 degrees by hand but only about 5 degrees of a phone tip, because `TiltLight` multiplies. The rules are in `App/Core/LeftGlint.swift`, with three tests. A second band never starts while one is crossing.
- The band has its own modifier, apart from the sheen: I expected the finger's unanimated moves to cut it short if they shared one.
- If the phone stays tipped, the resting pose drifts to it after some seconds, which counts as level, so the next tip left plays again.
- **F, words.** The system's `numericText` works across Geist and Anek Tamil, letter by letter, so nothing was built by hand. It counts down going back to Tamil. The line under the name is now set at one size where both languages fit.
- Seen in the Simulator: the splash, the swap both ways, a drag left (one band), a drag right (none), a close and an open by tap (none).
- Not checked: tipping a real phone (the Simulator has no motion sensor), the signed-in splash and main page this round, Reduce Motion. No accessibility passes, as you asked.
- Lint, 32 tests and both builds pass.
- Pictures: `splash-and-pop.jpg` (now the stack; there is no pop), `word-swap.jpg`, `left-glint.jpg` (row 1 drag left, row 2 drag right, rows 3 and 4 close and open).
- Still open, yours: the old launch picture, the orange launch picture, the step in the swell.

## Before that: plain cards before sign-in (29 Dec 2026, e7f80de)

**On the owner's iPhone: e7f80de.** `devicectl` said "App installed".

- Signed out, the splash and the first screen draw CardPlainGold, CardPlainBlue and CardPlainDusk. Signed in, every card keeps its marks. `WalletArt` takes a `plain` flag; `SplashView`'s `hides` became `isSignedIn`, which sets both the plain cards and how far they go in. It matches the decision as written, so no line was added there.
- Seen in the Simulator: the splash, pop-out and first screen with no bank or network marks, the wallet lower, the slow light on the pop-out; the main page with marks, and the Swiggy card with HDFC BANK on the left and no Swiggy logo.
- Not looked at this round: closing and opening by tap (seen last round, that code is unchanged), the signed-in splash, the card page, and anything on the real iPhone. No accessibility passes, as you asked.
- For you to judge: the plain blue card keeps "CREDIT" in the Millennia card's own lettering, and its pattern of small icons. The decision's list of what a plain card loses doesn't mention either.
- Lint, 29 tests and both builds pass.
- Pictures: `first-english.jpg`, `main-open.jpg` (sample data) and `splash-and-pop.jpg` are from this commit. The others are older and still show bank names.
- Still open, yours: the old launch picture, the orange launch picture, the step in the swell.

## Before that: slower light on the cards (29 Dec 2026, a3d92f0)

The owner: "card glitter is too fast", "when closing and opening wallet".

- The band of light has its own animation in `WalletArt.swift`: 1.4 seconds, eased at both ends, no bounce, each card 0.1 seconds after the one before. It is on each card for about 0.6 seconds. The cards move as before.
- Seen in a recording on an iPhone 17 Pro Simulator: the pop-out in full, a close, and the start of an open by tap. The splash's falling cards are unchanged.
- Closing: the cards are down before the light has crossed, so most of it shows on the strips above the leather.
- Lint, 29 tests and both builds pass. Installed on the owner's iPhone: the first try lost its connection, the second said "App installed".
- The lower wallet (8db57c1, below) was already in when your note came: 65% of the spare height above it, 35% below, against your 62 and 38. I left it. It now also fits an iPhone SE at the largest text size, in English.
- Both are in `docs/design.md`'s corrections (24 and 25) and `docs/decisions/design.md`.
- Not checked: the real iPhone, and Reduce Motion since this change (the code gives the band no animation there).
- No picture shows the slower light. The cards on the first screen are unchanged.

## Before that: the wallet sits lower (29 Dec 2026, 8db57c1)

The owner, 11:51 UTC: "move the position of wallet little down pls".

- The first screen's wallet is 30 points lower on an iPhone 17 Pro and about 7 lower on an iPhone SE, where there is little room to spare. The splash lands on it with no jump.
- Lint, 29 tests and both builds pass. Installed on the owner's iPhone: `devicectl` said "App installed".
- One number sets it: `lowered` in `SignUpView.swift`, 0.3 (0 is the middle).
- Not checked: the real iPhone.
- `first-english.jpg` shows it. The other pictures are from before the move.
- Still open: the three faults listed below under "What looked wrong".

# Before that: the redrawn leather, stitches and icon

Round of 29 Dec 2026. Code at 589aceb on `claude/project-thread-egqr1m`.

## Result

- `Shaders.metal` compiled as written. No code was changed.
- `swift-format lint --strict` passes. `swift test`: 29 tests in 6 suites pass. The Simulator and iPhone builds pass.
- 589aceb is installed on the owner's iPhone. `devicectl` said "App installed".

## Looked at in the Simulator (iPhone 17 Pro, iOS 26.4)

- **At rest:** the wallet looks the same as `WalletPocket.png`. Compared by eye, not pixel by pixel.
- **Turned, and dragged by hand:** the shine moves across the leather and springs back. No black or white patches, no banding.
- **Both languages, the splash and the cards popping out:** right.
- **Home Screen:** the icon's stitches are fine. காசு is smaller and still reads, but only just.

## What looked wrong

1. **The launch picture can be an old one.** The Simulator that had kaasu before kept showing the old wallet, even after the app was removed and installed again and the Simulator restarted. A brand-new Simulator shows the new one. The built `Assets.car` holds the new `LaunchWallet`, so it is not a stale build: iOS keeps the old picture. The owner's iPhone may do the same.
   Suggested, not tested: give the image a new name whenever the art changes (`UIImageName` in `Info.plist`, and `leather.py`).
2. **The launch picture is more orange than the splash's wallet,** on the brand-new Simulator too, so the colour shifts as the splash starts. The first frames of `splash-and-pop.jpg` show it. A guess at the cause: iOS puts the sRGB numbers on a P3 screen without converting them.
   Suggested, not tested: save the launch picture converted to Display P3, with its profile embedded. That should look right either way.
3. **The turned wallet shows a step.** At 20 degrees the raised middle of the leather ends in a fairly straight, visible edge just inside the right-hand stitches, with a squarish lower right corner. It reads as a panel, not a swell. A wider, softer fall-off would help. See `turned-crop.png`.

1 and 2 need changes in `scripts/art` and the pictures, so they are left for the coordinator. Once pushed, they can be tested on a brand-new Simulator and on one that holds the old picture.

## Not checked

- Anything on the real iPhone: the light as it is tipped, smoothness, the haptics, and which launch picture it shows.
- An iPhone SE, the largest text size and the main page with this art.
- VoiceOver, and skipping the splash with a tap since the cards began to hide.
- A tap on the wallet before the cards pop out: tried once, and the result could not tell the tap from the timer.

## Earlier round, in case that note was lost too

- f1a44c9: the cards go in out of sight and pop out 1.5 seconds into the first screen; a tap is felt as each one lands.
- 3f1b1c1: the line under the name changes language with it.
- d24d084: a tap on the name is felt. At the largest text size on an iPhone SE the line under the name ran under the sign-in button; it now takes two lines at most. Long comments rewrapped.
- With Reduce Motion nothing falls, and the cards appear at the same 1.5 seconds without moving.

`stitch-crop.png` and `icon-crop.png` on this branch are from before this art.
