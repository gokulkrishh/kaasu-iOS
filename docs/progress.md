# Progress

Where kaasu stands. Update it when a screen is done or a decision is made, so the next session starts from here. The why behind each: `docs/decisions.md`.

Designs: [the canvas](https://claude.ai/artifact/L1TNCk2EkgsKT9QpmVMLRy), private to the owner, made-up data only.

## App

**Shown now** (owner, 30 Dec 2026): a demo on made-up data, with no server and no Gmail. The icon, the launch picture, the splash, the first screen, the sample page to connect Gmail, and the main page with its Settings button. The Face ID lock is written but not offered for now.

**Written but not shown:** Search and Needs review. Their files are still in the project. They don't come back as pages of their own (owner, 30 Dec 2026). What is said below about looking at them was true before they were unhooked.

| Part | State |
|---|---|
| First screen, in direction A | Written (29 Dec 2026): dark only, Geist, the tan leather drawn as a hide with small stitches modelled as thread, the cards falling into a stack, "kaasu" rolling over to காசு with its line on a tap on the word on the leather, and back on another, and the light that moves, in Metal. The owner tries it on their iPhone before the next page starts |
| Connect Gmail | A sample for now (29 Dec 2026): the slider works and is felt as it slides, and its answer is made up. Once it says Connected, the main page follows, and it is not asked again until Sign out. No Google sign-in, and no mail is read. How the real one works is still to be decided. Written again (30 Dec 2026): the first screen's wallet stays on the page, closed, with its blank cards tucked in. The slider pushes their tops in, the owner's cards come back up to the same place at Connected, and the main page takes the wallet's and the name's place in one frame. The slider has the size and the look of iOS's "slide to power off". The app's name is at the top left and the line under the title is one line. The main page's Settings button is at the top right, and stays as that page arrives. Its logic is tested. The first version compiled as written and ran in the Simulator, where the wallet blinked as home came and the knob turned milky under a finger. Both were written again. That version, with the three dots, compiled and was filmed on the Mac: the top right holds as home arrives, and the wallet moved one pixel, which is cured. In build 21, with the Settings button, where blank cards still stood in the wallet. The cards stay tucked in, filmed on both iPhones: nothing moves as the main page comes. In build 25. Written since (30 Dec 2026): slid to the end, the slider closes to a blue circle in the middle, with a spinner while Gmail connects and a tick once it has. Its sums and times are tested. Compiled and seen in the Simulator on the Mac (31 Dec 2026), where it was right. Not on the iPhone yet |
| Main screen, wallet, lock | Made simpler (30 Dec 2026), on made-up data: three numbers under the wallet, spent today, this week and this month, in build 15. They replace the paging and the six tiles of build 12, whose files are kept. A tap on a card's name on the leather tucks that card in. The app's name is at the top left (30 Dec 2026). The plus stands by itself beside the eye and the Settings button (a gear since 30 Dec 2026, in place of the three dots and their menu), and opens add card. In build 25 as that. Written since, in a cloud session (30 Dec 2026): the five latest spends under the three numbers, the cards' dues in their place while the wallet is open, no rows on the leather, and the wallet a little higher on home so the rows fit. Its logic is tested. Compiled and seen in the Simulator on the Mac (31 Dec 2026), where it was right, after a fault at launch and a black frame after Disconnect Gmail and Sign out were cured. Written after that (31 Dec 2026), and not compiled: with the wallet open the spends stay under the cards' dues, and that list scrolls. Not on the iPhone yet |
| Splash | Written with three Metal shaders. Its timing is tested. It ends with the cards standing out in a stack, and a tap is felt as each one lands. The cards then slide into the wallet by themselves. Signed in, nothing falls: home opens with the cards already in (30 Dec 2026) |
| App icon | Redrawn (29 Dec 2026) in the tan leather, with small stitches and a small காசு low on it |
| Card details page | Built (30 Dec 2026), on made-up data: the row of cards, turning one over, and under each card what is due, what was spent today, this week and this month, and its activity with search, sort and filter. A swipe on the cards or anywhere under them goes to the next card. In it only the rows move, and the figures roll to the next card's. Search opens from its button alone. The rows are by month, 5 each with Show more, with no lines, and blur into the bottom of the screen. In build 22. Hidden amounts are stars as big as the numbers, and nothing moves as they change, here and on the main page. In build 24. One swipe goes one card on the cards too, in build 25. Written since, and not on the iPhone: the page's own top bar, where Back's glass turns into the search field and the cards go up softly under it in one movement, and a bin next to Search that takes out a card the owner added while the page stays, on the card next to it. Seen in the Simulator on an iPhone 17 Pro (30 Dec 2026). Brought together since with the search in plain words and the category menu. Written after that (31 Dec 2026): a card with nothing to show says so in the middle of the empty space, and a card with no statement has no line about it. None of this is compiled |
| Search in plain words, on a card's page | Written (30 Dec 2026). The merged app compiled with it on the Mac (31 Dec 2026), and 11 of 20 phrases were right there. Since then the model only names a kind of spend, which hasn't been tried on the Mac yet: `scripts/search/run.sh` has the 20 and 20 new ones |
| Search, Needs review | Not shown for now. Approved (owner, 29 Dec 2026) and written, in the earlier look |
| Add card | In build 15, and tried on a real card (30 Dec 2026): the scanning and the drop into the wallet were liked, the page after was not. Second round written: the card is drawn from its photo, a list of rows, the back with a tap, buttons that stay. Run on made-up cards in the Simulator, where nothing private was left on a drawn card. In build 17. The fixes from that run are in builds 18 and 23: lighter edges, the chip always found, "—" on the back where no name was read. Checked again on ten made-up cards, with nothing private left. Next: a real card, by the owner. Then a steadier scanner and a button that says what is happening (30 Dec 2026), with a spinner, and Skip at the top right. Tried on the made-up cards: 170 scans in a row without the crash the camera had, and nothing private kept. In build 25, tried on a real card: the front was taken as the back too, and credit wasn't filled in. Both are written, with the button white in every state, and not yet built. The face is made closer to the real card (30 Dec 2026): the room's light taken out, artwork kept on patterned cards, a pattern put back where the number was, five photos joined. Tested on Linux with made-up cards, not yet compiled with Xcode |
| Categories | Written (30 Dec 2026): each shop is sorted by rules, then by Apple's model on the iPhone, and a tap on a row's symbol corrects it. Measured (31 Dec 2026): the rules are nearly always right, the model about half the time, so the rules know more shops now. Next: measure three ways of asking the model, and see the menu in the Simulator |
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

## Written since build 25

Build 25 (`81f9ffb`) is the one on the owner's iPhone. What follows it on `claude/project-thread-egqr1m` was written and merged in cloud sessions from the night of 30 Dec 2026 (owner: "Carry over all the work in cloud. I will check it in tomorrow."). Nothing of it has been on the iPhone. On 31 Dec 2026 the owner let the Mac finish the checks and install it ("Finish checks, then install"). Xcode Cloud built nothing: the one workflow written down for it uploads to TestFlight (`docs/xcode-cloud.md`), so none was started.

| Written | Where | `design.md` |
|---|---|---|
| Categories for spends, and a tap that corrects one | PR 16 | 110 |
| About 300 more shops known by rule | PR 21 | |
| Reading spends from bank emails (nothing calls it yet) | PRs 17 and 20 | |
| Search in plain words on a card's page | PR 18 | |
| Search: the model only names a kind of spend | PR 22 | |
| A scanned card's face in its real colours | PR 14 | 108 |
| Add card: a white button, one side never taken twice, the kind read from the card | PR 15 | 111, 114, 115 |
| Home: the five latest spends, and the cards' dues while the wallet is open | `a82d724` | 104, 109 |
| Card page: its own top bar, the soft top, the search in one movement, a bin next to Search, and removing a card stays on the page | the Mac's `8af94e7`, merged here | 103, 112, 113 |
| Connect Gmail: the slider closes to a circle with a tick | PR 19 | 116 |
| Connect Gmail: the knob stays inside the closing track and the opening one, and the page follows home with no animation | PR 24, PR 25 | |
| A scanned card's picture runs on where the number was | PR 23 | |
| Home: the spends stay under the cards' dues while the wallet is open | `126f822` | 117 |
| Card page: nothing to show is said in the middle, and no line for a card with no statement | `126f822` | 118, 119 |

**Compiled on the Mac, 31 Dec 2026, up to `012ee93`.** All of it compiled with Xcode with no warning, and no file of the app had to change for that. The Mac then stopped partway through its looks, as the owner had asked for the work to stay in cloud sessions. Seen on an iPhone 17 Pro Simulator:

- Home, closed and open, a card put down, the launch, and the way in from Connect Gmail. The launch, Disconnect Gmail and Sign out each had a fault on film and were cured.
- Connect Gmail's slider, connecting and failing. As the track closes, Gmail's logo is left outside it for about a tenth of a second while it fades, as decided. Changed since (PR 24).
- The small iPhone: only home with the wallet open.

**Merged since, in cloud sessions, and not compiled.** 256 logic tests, the style check and a parse of every Swift file pass on Linux. No screen of these has been type-checked or run:

- The card page's own top bar, soft top and bin. The Mac wrote them on build 25 (`claude/egqr1m-mac-build-26`) and saw them on the iPhone 17 Pro Simulator. Here they are brought together with the search in plain words and the category menu, which were written without them. The cloud's own bin in the system's bar (`984c2be`) gave way to the Mac's.
- Search, where the model only names a kind of spend (PR 22). Its answer has other fields now.
- More shop names (PR 21), which is logic only.
- A scanned card's picture (PR 23): the edges of its shapes are joined up where the number was, and the rest is copied from beside it as before. Logic only, and it changes what is kept of a card, so item 3 is run on it.
- Home's open wallet with the spends under the dues, and a card's page with nothing to show (`126f822`, 31 Dec 2026).
- Connect Gmail after the Mac's look (PR 24, PR 25): the knob goes to the middle as the track closes, the knob comes back out of the circle at the opening track's pace if Gmail doesn't connect, and after home the page changes with no animation, for the Settings button's glass.

Not looked at by anyone yet: four and five cards, a standing card opening its page, Reduce Motion, the rest on the small iPhone, add card after PR 15, the category menu and the search in the app, and the read-again check in item 3.

**For the Mac, in this order.** The owner said it may run again on 31 Dec 2026, and that the build may go on the iPhone if the checks are right. Made-up data only, a Simulator made for the run with nothing signed in, one xcodebuild at a time. Nothing goes on the iPhone before item 3 has passed on the very commit that is installed: if this branch has moved since item 3 was run, it is run again (PR 23 changed what is kept of a scanned card).

1. **Start from this branch.** The Mac's own two branches are pushed. `claude/egqr1m-mac-build-26` is merged here, so it isn't merged again. `claude/egqr1m-mac-parked-faults` is item 11.
2. **Compile it**: `xcodegen generate`, the Simulator build, `swift test` and the style check (`AGENTS.md`, Checks). An error goes to the thread that wrote the file, in the compiler's own words. The card page's files and `SpendSearcher.swift` are the ones that changed.
3. **Nothing private, before any install.** PR 14's read-again check on the ten made-up cards, and on `pattern.png` and `picture.png` from `829a4a9`. With `EdgeRepair` in, a picture's edges run on under the number, so `picture.png` has to be made again. It passed on all twelve kept pictures for build 26 (31 Dec 2026). The repair of rings and hills changed after that, so it is run again before a later build. If anything private can be read on a kept picture, the new faces stay off the iPhone. Also the time and the most memory with five pictures.
4. **Home**, what is left: four and five cards (five leave four rows), a standing card still opens its page, Reduce Motion, and the small iPhone with the wallet closed. New on 31 Dec: with the wallet open the list is the cards' dues and then Recent activity. Closed, the page is as it was, to the pixel. Open with three cards, the first spend is whole under the dues and the next fades into the bottom of the screen. The list scrolls to the last spend, which then stands clear of the home indicator, and the top fades once a row is under it. A tap on a card's row still puts the card down. Opening and closing: the spends move down and the dues come in, and back. Closing a scrolled list: it goes to its top first. The same with one card, four and five, on the small iPhone, and with Reduce Motion.
5. **Card page**, with a card added by `-sampleCard`. At rest everything under the bar is where build 25 has it. New on 31 Dec: on the added card "No spending yet." is half way between the Activity row and the bottom of the screen, also as the page opens, during a swipe from the card beside it, and on the small iPhone. "Nothing matches." is half way between the Activity row and the keyboard. The added card has no "No statement yet", and the sums and the Activity row are where a bank's card has them, also during a swipe between the two. Search opens and closes in one movement from the top of the page, and at once from further down. Back, the swipe from the left edge and the swipe from anywhere all go back. The cards, the figures, the Activity row, the rows, Show more and the line that says what a search was read as blur into the top as they pass under the bar. The bin is left of Search in glass of its own, and a bank's card has none. The question opens over the bin every time in ten tries, with "Confirm" in red, and a tap elsewhere keeps the card. Confirmed: the next card comes to the front and the page stays, from the end of the row and from the middle, with two added cards. The main page's wallet then has one card fewer, and after a relaunch the card and its picture are gone. Going back with the question open, and a swipe right after confirming. The small iPhone, Reduce Motion and Reduce Transparency.
6. **Connect Gmail**, again (PR 24, PR 25), also with `-mailOutcome failed`. As the track closes, Gmail's logo is inside it in every frame, and fades on its way to the middle. Say which pace it has: with the closing end, 5 points inside it, or in the middle before that end is. Both are right, and the film for the owner is drawn the first way. When Gmail doesn't connect, the knob comes out of the circle and is inside the opening track all the way back, and the cards come up with it. After Disconnect Gmail the Settings button's glass is whole from that page's first frame, and its words still fade in. After Sign out from home the first screen is as it was at `012ee93`. If the glass still forms, `docs/decisions/design.md` has what to try next ("Home lists the latest spends"). With Reduce Motion the slider only fades, both ways.
7. **Add card** (`-sampleCard`), as PR 15 lists: the front is taken, the title says to turn the card over, the back is taken, the Kind row is filled in, and the button is white with dark words and a dark spinner in all three states. The time from the scan to the finished card.
8. **Categories.** `scripts/shops/measure.sh` again, with no Simulator and no build beside it, about three minutes: it tries three ways of asking, and all it prints goes to that thread. In the app, a tap on BigBasket's round symbol opens the menu with Groceries ticked. Changing Swiggy changes all its rows, also after a relaunch. A swipe or a scroll that begins on a symbol opens no menu. The symbol looks the same inside the blur at the bottom and at the top. If the menu fails there, it stays out of the iPhone build.
9. **Search in plain words.** `scripts/search/run.sh` again (40 phrases, needs Apple Intelligence on the Mac): all it prints goes to that thread, and first the count of wrong answers that show a list nobody asked for. If that isn't near 0, the model is switched off before any build goes on the iPhone. In the app: "shopping over 2000", "food last week", "croma", and typing fast.
10. **Bank emails**: measured, 69 of 71 right and none wrong (`docs/research/reading-emails.md`). Nothing left.
11. **The two parked fixes** (`claude/egqr1m-mac-parked-faults`, written on build 23): the next card's list comes in at its top after a swipe from far down a long list, and a long shop name gets smaller before it is cut. Bring them onto today's code and film them again.

**Only the owner, on the iPhone, with a real card.** Hold the front still, put it down and pick it up, turn it half round: none of these is taken as the back. Then the back, within about a second. Credit or debit is filled in from the card. The test of two repair models for scanned cards needs downloads to the Mac: LaMa and MI-GAN, and from PyPI onnxruntime, numpy and pillow with what they need. The owner typed "yes" in the thread on 31 Dec 2026, just after being asked for a yes to these downloads, but the Mac takes only a line of the owner's that names a download, and they have been asked for one. The test comes after the build. Its pictures and commands are in `lama-test/` at `62ea8d6` on `claude/project-thread-5iu0hz`, which is never merged.

## Server

Not started. The build phases are in `docs/research/data-sources.md`.

## Next

1. Try the first screen on the owner's iPhone: Sign in with Apple, VoiceOver and Reduce Motion.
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
