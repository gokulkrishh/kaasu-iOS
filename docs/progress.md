# Progress

Where kaasu stands. Update it when a screen is done or a decision is made, so the next session starts from here. The why behind each: `docs/decisions.md`.

Designs: [the canvas](https://claude.ai/artifact/L1TNCk2EkgsKT9QpmVMLRy), private to the owner, made-up data only.

## App

**Shown now** (owner, 30 Dec 2026): a demo on made-up data, with no server and no Gmail. The icon, the launch picture, the splash, the first screen, the sample page to connect Gmail, the main page, a card's page, add card and Settings. The Face ID lock is written but not offered for now. Build 26 is the one on the owner's iPhone (31 Dec 2026). Build 27, which is build 26 with the fix for Remove, was built and signed on the Mac and never installed. What came after it is in `main`, compiles and was seen in the Simulator: "Build 26", "Build 27" and "After build 27", below.

**The app stops here** (owner, 31 Dec 2026): "i am not building this app any further". Everything written is in `main` (owner, the same day: "get it merged to main"). Nothing below is being worked on.

**Written but not shown:** Search and Needs review. Their files are still in the project. They don't come back as pages of their own (owner, 30 Dec 2026). What is said below about looking at them was true before they were unhooked.

| Part | State |
|---|---|
| First screen, in direction A | Written (29 Dec 2026): dark only, Geist, the tan leather drawn as a hide with small stitches modelled as thread, the cards falling into a stack, "kaasu" rolling over to காசு with its line on a tap on the word on the leather, and back on another, and the light that moves, in Metal. The owner tries it on their iPhone before the next page starts |
| Connect Gmail | A sample for now (29 Dec 2026): the slider works and is felt as it slides, and its answer is made up. Once it says Connected, the main page follows, and it is not asked again until Sign out. No Google sign-in, and no mail is read. How the real one works is still to be decided. Written again (30 Dec 2026): the first screen's wallet stays on the page, closed, with its blank cards tucked in. The slider pushes their tops in, the owner's cards come back up to the same place at Connected, and the main page takes the wallet's and the name's place in one frame. The slider has the size and the look of iOS's "slide to power off". The app's name is at the top left and the line under the title is one line. The main page's Settings button is at the top right, and stays as that page arrives. Its logic is tested. The first version compiled as written and ran in the Simulator, where the wallet blinked as home came and the knob turned milky under a finger. Both were written again. That version, with the three dots, compiled and was filmed on the Mac: the top right holds as home arrives, and the wallet moved one pixel, which is cured. In build 21, with the Settings button, where blank cards still stood in the wallet. The cards stay tucked in, filmed on both iPhones: nothing moves as the main page comes. In build 25. Written since (30 Dec 2026): slid to the end, the slider closes to a blue circle in the middle, with a spinner while Gmail connects and a tick once it has. Its sums and times are tested. Compiled and seen in the Simulator on the Mac (31 Dec 2026), connecting and failing, where it was right. In build 26 |
| Main screen, wallet, lock | Made simpler (30 Dec 2026), on made-up data: three numbers under the wallet, spent today, this week and this month, in build 15. They replace the paging and the six tiles of build 12, whose files are kept. A tap on a card's name on the leather tucks that card in. The app's name is at the top left (30 Dec 2026). The plus stands by itself beside the eye and the Settings button (a gear since 30 Dec 2026, in place of the three dots and their menu), and opens add card. In build 25 as that. Written since, in a cloud session (30 Dec 2026): the five latest spends under the three numbers, the cards' dues in their place while the wallet is open, no rows on the leather, and the wallet a little higher on home so the rows fit. Its logic is tested. Compiled and seen in the Simulator on the Mac (31 Dec 2026), where it was right, after a fault at launch and a black frame after Disconnect Gmail and Sign out were cured. Written after that (31 Dec 2026): with the wallet open the spends stay under the cards' dues, and that list scrolls. Seen on the Mac with three, four and five cards and on the small iPhone. The last spend stopped under the home indicator there, which is cured. In build 26 |
| Splash | Written with three Metal shaders. Its timing is tested. It ends with the cards standing out in a stack, and a tap is felt as each one lands. The cards then slide into the wallet by themselves. Signed in, nothing falls: home opens with the cards already in (30 Dec 2026) |
| App icon | Redrawn (29 Dec 2026) in the tan leather, with small stitches and a small காசு low on it |
| Card details page | Built (30 Dec 2026), on made-up data: the row of cards, turning one over, and under each card what is due, what was spent today, this week and this month, and its activity with search, sort and filter. A swipe on the cards or anywhere under them goes to the next card. In it only the rows move, and the figures roll to the next card's. Search opens from its button alone. The rows are by month, 5 each with Show more, with no lines, and blur into the bottom of the screen. In build 22. Hidden amounts are stars as big as the numbers, and nothing moves as they change, here and on the main page. In build 24. One swipe goes one card on the cards too, in build 25. Written since: the page's own top bar, where Back's glass turns into the search field and the cards go up softly under it in one movement, and a bin next to Search that takes out a card the owner added while the page stays, on the card next to it. A card with nothing to show says so in the middle of the empty space, with a brass coin that rolls in over the words, and a card with no statement has no line about it (31 Dec 2026). Seen in the Simulator on the Mac that day, also on the small iPhone. In build 26, without the menu that corrects a category (Categories, below) |
| Search in plain words, on a card's page | Written (30 Dec 2026). In build 26 with the rules alone. On the Mac (31 Dec 2026) the model, which by then only named a kind of spend, had 33 of 40 phrases right, and 5 came back with a kind nobody had typed, so it isn't asked for now (`docs/decisions/product.md`). Typing "shopping over" closed the app there, which is cured |
| Search, Needs review | Not shown for now. Approved (owner, 29 Dec 2026) and written, in the earlier look |
| Add card | In build 15, and tried on a real card (30 Dec 2026): the scanning and the drop into the wallet were liked, the page after was not. Second round written: the card is drawn from its photo, a list of rows, the back with a tap, buttons that stay. Run on made-up cards in the Simulator, where nothing private was left on a drawn card. In build 17. The fixes from that run are in builds 18 and 23: lighter edges, the chip always found, "—" on the back where no name was read. Checked again on ten made-up cards, with nothing private left. Next: a real card, by the owner. Then a steadier scanner and a button that says what is happening (30 Dec 2026), with a spinner, and Skip at the top right. Tried on the made-up cards: 170 scans in a row without the crash the camera had, and nothing private kept. In build 25, tried on a real card: the front was taken as the back too, and credit wasn't filled in. Both are written, with the button white in every state. The face is made closer to the real card (30 Dec 2026): the room's light taken out, artwork kept on patterned cards, a pattern put back where the number was, five photos joined. On the Mac (31 Dec 2026) nothing private could be read on the kept pictures of twelve made-up cards, and the steps were right with the made-up card. The patch where the number was still shows on rings and on a picture. In build 26. Next: a real card, by the owner |
| Categories | Written (30 Dec 2026): each shop is sorted by rules, then by Apple's model on the iPhone, and a tap on a row's symbol corrects it. Measured (31 Dec 2026): the rules are nearly always right, the model about half the time, so the rules know more shops now. In build 26 without the menu that corrects one: on the Mac each drew as a warning sign in its row and opened nothing. In `main` after build 27, and seen in the Simulator: the menus lie over the rows. A third list of shops was measured for three ways of asking the model, and nothing was changed after it ("After build 27", below) |
| Reading bank emails | Written (30 Dec 2026), and nothing calls it yet: Gmail isn't connected. Tested on 71 made-up emails, none checked against a real one. With Apple's model on the Mac (31 Dec 2026), 69 were read right, 2 asked about and none wrong. It compiles. Next: compare the wording with real emails, by the owner, once Gmail is connected (`docs/research/reading-emails.md`) |
| Dark mode | Approved with them. The colours are in the app |
| Settings | Built (30 Dec 2026) and seen in the Simulator, in build 15: a full sheet from the Settings button, with the account, Gmail with Disconnect in a menu (or "Not connected", from the Connect Gmail page, seen in the Simulator on 30 Dec 2026), Hide amounts as one setting with the eye, Sign out in a group of its own, and at the bottom a small wallet, its cards a little out, that opens with a tap and the build number. Privacy Policy and Terms and Conditions have rows but no words yet |
| All expenses ("See all") | Not designed |

**The app compiles** (29 Dec 2026). On the owner's Mac with Xcode 27.3 (27C47), for the Simulator: no errors, no warnings from our own files, the Metal shaders included. The 22 logic tests and the style check pass there too. Not checked: Xcode 27.2, the version `project.yml` names.

**The first screen in direction A compiles too** (29 Dec 2026), on the same Mac: the build, 28 logic tests and the style check pass. In the Simulator it was looked at with the cards out, with them back in, turned, through the splash and through the name's change. One fault was found and fixed: the end of "kaasu" was cut off for a few frames as it rose.

**Every screen has been looked at in the Simulator** (29 Dec 2026), on an iPhone 17 Pro with iOS 26.4, in light, dark and the largest text size: splash (light, normal text only), sign-up, the lock step (since removed), main, card page, Search, Add with each kind (since removed), and Needs review, open and locked. Main, Search, Add and the splash were also looked at on iOS 27.2, in light.

- Worked: the wallet, cards, Search, adding an expense, naming an email in Needs review, and a simulated Face ID (no match stays locked, a match unlocks, going Home locks again). No real amount was in any locked screen's accessibility tree.
- Fixed: text cut off or overlapping at the largest size, the Search X staying on Search, text running through the clock, disabled answers that looked tappable, Add's fields having no VoiceOver name, and the Apple button keeping its old look.
- After the lock step and Add were removed (same day, iOS 26.4, light and dark), tapped: each card in the open wallet opens its own page, the eye, the lock switch on and off with a simulated Face ID, going Home and back, a relaunch, and Sign out, which turns the lock off. Sign-up and the open wallet were also looked at on an iPhone SE and at the largest text size. The splash meets sign-up's wallet with no jump on the iPhone 17 Pro.
- The wallet that opens and turns, and the smaller "Show more", tapped and dragged on iOS 26.4 in light, dark, the largest text size and (the wallet) on an iPhone SE: slow and fast turns, scrolling that starts on the wallet, a card opened right after a turn, and a tap just outside the glass. With Reduce Motion the wallet stays still on both screens, and a drag isn't a tap.
- Not checked: a real Face ID, the Keychain and Sign in with Apple with a real account, VoiceOver itself, Reduce Motion elsewhere, tapping to skip the splash, and how the light, the turning and the movement feel on a phone.

The data is made up and the day is fixed at 29 Dec 2026. Changes are cleared when the app closes.

## Build 26

Build 26 (`2259ed0`, 0.1.0 (26)) is on the owner's iPhone since 31 Dec 2026. It has everything written after build 25 (`81f9ffb`), in cloud sessions from the night of 30 Dec 2026 (owner: "Carry over all the work in cloud. I will check it in tomorrow."). The next morning the owner let the Mac check it and install it ("Finish checks, then install"). kaasu was no longer on the iPhone when the Mac came to install it, so the app starts fresh there: the owner signs in and connects again, and a card added before has to be added again. Xcode Cloud built nothing: the one workflow written down for it uploads to TestFlight (`docs/xcode-cloud.md`), so none was started.

| In it | Where | `design.md` |
|---|---|---|
| Categories for spends. The tap that corrects one is left out, below | PR 16, `63bfdf0` | 110 |
| About 300 more shops known by rule | PR 21 | |
| Reading spends from bank emails (nothing calls it yet) | PRs 17 and 20 | |
| Search in plain words on a card's page, by the rules alone | PRs 18 and 22, `ffdd65f`, `2699121` | |
| A scanned card's face in its real colours | PR 14 | 108 |
| Add card: a white button, one side never taken twice, the kind read from the card | PR 15 | 111, 114, 115 |
| Home: the five latest spends, and the cards' dues while the wallet is open | `a82d724` | 104, 109 |
| Card page: its own top bar, the soft top, the search in one movement, a bin next to Search, and removing a card stays on the page | the Mac's `8af94e7`, merged here | 103, 112, 113 |
| Connect Gmail: the slider closes to a circle with a tick | PR 19 | 116 |
| Connect Gmail: the knob stays inside the closing track and the opening one, and the page follows home with no animation | PR 24, PR 25 | |
| A scanned card's picture runs on where the number was | PR 23 | |
| Home: the spends stay under the cards' dues while the wallet is open, and the list ends clear of the home indicator | `126f822`, `d03a56f` | 117 |
| Card page: nothing to show is said in the middle, and no line for a card with no statement | `126f822` | 118, 119 |
| Card page: a coin rolls in when a card has no spending, with a vel on its back | PR 26 | 120 |

**Checked on the Mac, 31 Dec 2026**, with made-up data, on Simulators made for the run with nothing signed in.

- **It compiles.** With Xcode, `8c9a22f` had no error and no warning. At `2259ed0` the Simulator build and the iPhone build pass, with 269 logic tests and the style check. Both pass on Linux too.
- **Nothing private stays on a scanned card.** On `8c9a22f`, twelve made-up cards were scanned and their kept pictures read again by Vision, at three sizes, with two sharpenings, two contrasts and four turns: no digit, name or date came back. Nothing that reads or keeps a card changed between that commit and the build. Known: the patch where the number was can still be seen on rings and on a picture (PR 29, below). With five pictures the app used 311 to 600 MB.
- **Search.** `scripts/search/run.sh` on 40 phrases: 19 of the first 20 were right, and 14 of the 20 new ones. Five of the new ones came back with a kind of spend that wasn't asked for: "haircut in december" as Health, "gas cylinder last month" as Fuel, "bike service in december" as Travel, "ravi last month" as Food and "important ones last month" as Bills. The model was to be switched off unless that count was near 0, so it is off (`docs/decisions/product.md`, "Search reads plain words").
- **Seen in the Simulator**, on an iPhone 17 Pro and an iPhone SE.
  - Home with three, four and five cards: closed, open, scrolled to its end, and on film.
  - A card's page, its search and the line that says what was read.
  - The bin's question, where a tap elsewhere keeps the card. Removing a card from the end of the row and from the middle: the next card comes forward, the page stays, the picture's file is gone, and the wallet has one fewer after a relaunch.
  - The coin and its vel, a tap on it, and a swipe that starts on it.
  - Add card with `-sampleCard`: the back's title, the Kind row filled in, the white button, no number on the drawn card, and Network left on "Add".
  - Connect Gmail connecting and failing, with the logo inside the track.
  - The small iPhone: home, a dues row that puts its card down, add card, a card's page and the coin.
  - Reduce Motion: home only fades. The coin lies there at once, and a tap fades it to its other side.
  - Pictures, two films and the Mac's report are on `claude/shots-egqr1m`: `build26-*` and `report.md`.
- **Three faults were found there, and cured before the install.**
  - The open wallet's last spend stopped under the home indicator. A list that ignores the bottom safe area gets no room from iOS, so the list's own bottom margin now has the indicator's height in it (`d03a56f`).
  - Typing "shopping over" closed the app, on the way to "shopping over 2000". With no word left, the look for "the 14th" read past the last one (`2699121`). A test now stops about 13,000 searches after every word.
  - The menu that corrects a category drew as a yellow square with a red "not allowed" sign on every row, and a tap opened nothing. The rows go through a `layerEffect` for the soft top and bottom, and SwiftUI can't draw a `Menu` inside one. The menu is left out of this build (`63bfdf0`) and its code is kept.
- **One fault is in build 26, on the iPhone.** The Mac found it after the install: tap the bin, tap Confirm and swipe to another card within about half a second, and the app removes the added card swiped to, not the one it asked about. A swipe to a bank's card removes none. Without a quick swipe the right card goes. It is cured on this branch (`7feffc0` and `f233658`, the Mac's) and not on the iPhone. Seen right there with made-up cards: a quick swipe to an added card, a quick swipe to a bank's card, Back right after Confirm, and Confirm while the coin rolls. The owner was asked on 31 Dec 2026 whether to install it as build 27, and told to wait a second after Confirm until then. They picked "Install the fix now": "Build 27", below. The Mac had installed before it finished the card page's list, where a swipe right after confirming was an item.
- **Small, and left as they are in builds 26 and 27.** At the open list's end the top's fade dims the upper half of the title "Recent activity". As the wallet closes, a fading dues row crosses that title for about a tenth of a second. The coin starts while the page is still sliding in, so it is cut at the page's left edge for a moment (PR 30, below).
- **Looked at after the install, and right**: Sign out, Connect Gmail with Reduce Motion, Reduce Transparency on home and on a card's page, and add card's button in its three states. From the second side to the finished card takes about 13 seconds in the Simulator.
- **Not looked at by anyone.** The app on the iPhone itself. A wallet with one card, or with an added card as the only one: the made-up data always has the bank's three. The swipe back from the left edge, and Back while the bin's question is open. That the coin stops drawing once it lies still. The Settings button's glass after Disconnect Gmail, from Settings on home: it formed again over about 0.3 seconds on 30 Dec, and build 26's report says nothing of it. The Gmail slider closing to its circle on the small iPhone, and a film of that closing and its tick on any iPhone. All but the first were looked at later that day: "After build 27", below.

## Build 27

Build 27 (`dc38b6f`, 0.1.0 (27)) is build 26 with the fix for Remove (`7feffc0`, `f233658`) and no other change to its code. On 31 Dec 2026 the owner was asked "Install build 27 to fix Remove deleting the wrong card?" and picked "Install the fix now". The Mac built it that day: 269 logic tests, the style check, the Simulator build and the iPhone build pass, and the iPhone build is signed and reads 0.1.0 (27).

**It is not on the iPhone.** The Mac installs only on words the owner types in the thread. The pick on the card reached it through a cloud session, which it doesn't take as the owner's word, so the owner was asked to type "Yes, install build 27 on my iPhone." there. Before that line came the owner stopped work on the app. So the iPhone keeps build 26 and its fault: after Confirm on the bin's question, wait a second before swiping. The signed build is kept on the Mac.

## After build 27

In `main` since 31 Dec 2026, on top of build 27, and on no iPhone. Written in cloud sessions that day for the faults and small things the Mac had found in build 26.

**Compiled and seen on the Mac, 31 Dec 2026** (`2f1a2df`): the style check, 275 logic tests, the Simulator build with no error and no warning, and an unsigned iPhone Release build pass. The Mac changed no code. Looked at on an iPhone 17 Pro and an iPhone SE Simulator, with made-up data. Its pictures, films and report are on `claude/shots-egqr1m` (`queue-*`, `report.md`).

1. **Add card's reading** (PR 27): "RuPay" is no longer taken as a bank's name, and "Sample Bank Credit Platinum" is read as "Platinum". Seen: so are the cards with the name above and the one turned half round.
2. **More everyday words for search's rules** (PR 28). A test stops a search after every word, and another types every word of the list letter by letter: neither closes the app, as "shopping over" did.
3. **Whole rings and clean hills where the number was** (PR 29). Seen: the rings are whole but for two small marks at the left edge, and the hills have soft smudges under the sun and along the ridges.
4. **The coin waits 0.7 seconds** (PR 30). Seen: it rolls in once the page is still.
5. **The category menu is back**, laid over the rows (`docs/decisions/product.md`, "Categories are automatic"). Seen: it opens from a row's symbol with the right kind ticked, the change shows on every row of that shop and on home, it stays after a relaunch, and a scroll or a swipe that starts on a symbol opens nothing.
6. **Home's open list** (`docs/decisions/design.md`, "The open wallet's list"). Seen with four and five cards and on the small iPhone: the title "Recent activity" is in full ink at the list's end, and no dues row crosses it as the wallet opens or closes.
7. **The Mac's two parked fixes** (`26e6c9a`): the next card's list comes in at its first row after a swipe from far down a long list, and a shop's name that nearly fits gets a little smaller before it is cut. Seen: with Reduce Motion the page fades out and in with no glide, and without it the glide is as it was filmed.
8. **Categories** (PR 31): the measure tries three ways of asking the model on a third list of shops, and a milk parlour is no longer taken for a salon. On that list of 111 names the rules know 23, all right. The model on the other 88: as the app asks now, 52 right and 15 wrong. With examples, 61 and 16. With examples and only the category, 60 and 12, and the fastest at 0.44 seconds a name. On the list before it, 117 names: 82 and 12, 90 and 17, 87 and 13. The app asks as before: nothing was changed after the measure.

**Nothing private stays on a scanned card, checked again** with PRs 27 and 29 in: fourteen made-up cards, the twelve of build 26's check and the hills and the rings with a made-up number. No number, date or holder's name is left on any kept picture, read by machine at twelve settings and four turns, and by eye. It ran on the Mac with the app's own code, not through an iPhone's camera.

**Also seen right there**, of what nobody had looked at in build 26: the Settings button's glass after Disconnect Gmail, the Gmail slider closing to its circle and drawing its tick on the small iPhone, Back and the swipe from the left edge while the bin's question is open (both only close it, and nothing is removed), a wallet with one card, closed, open, on its page and on Connect Gmail, and that the coin draws nothing once it lies still.

**Known, and left as they are.**

- A card's name the rules don't know is left out and its word is wiped from the picture: "Tamarind", "Voyager" and "Summit" on the made-up cards. Apple's model named each one right, and the rules that check its answer dropped it.
- With five cards home shows four spends on the iPhone 17 Pro and two on the small iPhone: only rows that fit whole under the wallet are shown.
- VoiceOver says "Open wallet, 1 cards" with one card.
- On Connect Gmail an added card shows the blue Millennia picture until Gmail is connected, then its own, so the colour in the wallet's notch changes as it connects.
- Search asks no model, and reads only what its rules know (`docs/decisions/product.md`).
- Nobody has looked at any of this on an iPhone itself, and no real card has been scanned with the last three rounds of add card.

**Only the owner, on the iPhone, with a real card.** Hold the front still, put it down and pick it up, turn it half round: none of these is taken as the back. Then the back, within about a second. Credit or debit is filled in from the card. The test of two repair models for scanned cards needs downloads to the Mac: LaMa and MI-GAN, and from PyPI onnxruntime, numpy and pillow with what they need. The owner typed "yes" in the thread on 31 Dec 2026, just after being asked for a yes to these downloads, but the Mac takes only a line of the owner's that names a download, and they have been asked for one twice. Nothing is downloaded. Its pictures and commands are in `lama-test/` at `62ea8d6` on `claude/project-thread-5iu0hz`, which is never merged.

## Server

Not started. The build phases are in `docs/research/data-sources.md`.

## Next

Nothing is next: the owner stopped work on the app on 31 Dec 2026. This is what was next until then, kept for whoever picks it up.

1. Install a build of `main` on an iPhone and try it there: nobody has. Build 27 is signed and kept on the Mac.
2. Set up the Xcode Cloud workflow, once, in Xcode (`docs/xcode-cloud.md`).
3. Upload the first TestFlight build.
4. Start the server and the first email parser.

## Still open for the owner

1. Which bank, investment, insurance and loan emails actually arrive. The owner checks their own inbox, not with an AI tool.
2. Whether bank alerts survive Gmail forwarding with their sender check intact.
3. Whether ICICI emails UPI payments made in Google Pay or PhonePe, tested after 7 January 2027.
4. Which country the Wise account is registered in, and whether it is personal or business.
5. Whether the bundle ID, `com.gokulkrishh.kaasu`, stays for the App Store. The owner chose it for development (29 Dec 2026). It can't change after the first upload.

The full list, with the test for each, is in the research report under "Open questions".
