# Progress

Where kaasu stands. Update it when a screen is done or a decision is made, so the next session starts from here. The why behind each: `docs/decisions.md`.

Designs: [the canvas](https://claude.ai/artifact/L1TNCk2EkgsKT9QpmVMLRy), private to the owner, made-up data only.

## App

**Shown now** (owner, 30 Dec 2026): a demo on made-up data, with no server and no Gmail. The icon, the launch picture, the splash, the first screen, the sample page to connect Gmail, and the main page with its Settings button. The Face ID lock is written but not offered for now.

**Written but not shown:** Search and Needs review. Their files are still in the project. They don't come back as pages of their own (owner, 30 Dec 2026). What is said below about looking at them was true before they were unhooked.

| Part | State |
|---|---|
| First screen, in direction A | Written (29 Dec 2026): dark only, Geist, the tan leather drawn as a hide with small stitches modelled as thread, the cards falling into a stack, "kaasu" rolling over to காசு with its line on a tap on the word on the leather, and back on another, and the light that moves, in Metal. The owner tries it on their iPhone before the next page starts |
| Connect Gmail | A sample for now (29 Dec 2026): the slider works and is felt as it slides, and its answer is made up. Once it says Connected, the main page follows, and it is not asked again until Sign out. No Google sign-in, and no mail is read. How the real one works is still to be decided. Written again (30 Dec 2026): the first screen's wallet stays on the page, closed, with its blank cards tucked in. The slider pushes their tops in, the owner's cards come back up to the same place at Connected, and the main page takes the wallet's and the name's place in one frame. The slider has the size and the look of iOS's "slide to power off". The app's name is at the top left and the line under the title is one line. The main page's Settings button is at the top right, and stays as that page arrives. Its logic is tested. The first version compiled as written and ran in the Simulator, where the wallet blinked as home came and the knob turned milky under a finger. Both were written again. That version, with the three dots, compiled and was filmed on the Mac: the top right holds as home arrives, and the wallet moved one pixel, which is cured. In build 21, with the Settings button, where blank cards still stood in the wallet. The cards stay tucked in, filmed on both iPhones: nothing moves as the main page comes. In build 25. Written since (30 Dec 2026) and not compiled yet: slid to the end, the slider closes to a blue circle in the middle, with a spinner while Gmail connects and a tick once it has. Its sums and times are tested |
| Main screen, wallet, lock | Made simpler (30 Dec 2026), on made-up data: three numbers under the wallet, spent today, this week and this month, in build 15. They replace the paging and the six tiles of build 12, whose files are kept. A tap on a card's name on the leather tucks that card in. The app's name is at the top left (30 Dec 2026). The plus stands by itself beside the eye and the Settings button (a gear since 30 Dec 2026, in place of the three dots and their menu), and opens add card. In build 25 as that. Written since, in a cloud session (30 Dec 2026), and not compiled yet: the five latest spends under the three numbers, the cards' dues in their place while the wallet is open, no rows on the leather, and the wallet a little higher on home so the rows fit. Its logic is tested |
| Splash | Written with three Metal shaders. Its timing is tested. It ends with the cards standing out in a stack, and a tap is felt as each one lands. The cards then slide into the wallet by themselves. Signed in, nothing falls: home opens with the cards already in (30 Dec 2026) |
| App icon | Redrawn (29 Dec 2026) in the tan leather, with small stitches and a small காசு low on it |
| Card details page | Built (30 Dec 2026), on made-up data: the row of cards, turning one over, and under each card what is due, what was spent today, this week and this month, and its activity with search, sort and filter. A swipe on the cards or anywhere under them goes to the next card. In it only the rows move, and the figures roll to the next card's. Search opens from its button alone. The rows are by month, 5 each with Show more, with no lines, and blur into the bottom of the screen. In build 22. Hidden amounts are stars as big as the numbers, and nothing moves as they change, here and on the main page. In build 24. One swipe goes one card on the cards too, in build 25. Written since (30 Dec 2026), not compiled with Xcode or seen on a screen: a card the owner added is removed from a bin beside Search, and the page stays, on the card next to it |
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

## Written since build 25, and not compiled yet

Build 25 (`81f9ffb`) is the last state compiled with Xcode, and the one on the owner's iPhone. What follows it on `claude/project-thread-egqr1m` was written and merged in cloud sessions on the night of 30 Dec 2026 (owner: "Carry over all the work in cloud. I will check it in tomorrow."). There it passed what Linux can run: 248 logic tests, the style check, and a parse of every Swift file. No screen has been type-checked, run in a Simulator or put on the iPhone. Xcode Cloud built nothing: the one workflow written down for it uploads to TestFlight (`docs/xcode-cloud.md`), so none was started.

| Written | Where | `design.md` |
|---|---|---|
| Categories for spends, and a tap that corrects one | PR 16 | 110 |
| Reading spends from bank emails (nothing calls it yet) | PR 17 | |
| Search in plain words on a card's page | PR 18 | |
| A scanned card's face in its real colours | PR 14 | 108 |
| Add card: a white button, one side never taken twice, the kind read from the card | PR 15 | 111, 114, 115 |
| Home: the five latest spends, and the cards' dues while the wallet is open | `a82d724` | 104, 109 |
| Card page: a bin beside Search, and removing a card stays on the page | `984c2be` | 112, 113 |
| Connect Gmail: the slider closes to a circle with a tick | PR 19 | 116 |

**On the Mac, 31 Dec 2026, stopped partway.** All of it compiled with Xcode, with no warning. Seen on an iPhone 17 Pro Simulator:

- Home, closed and open, a card put down, the launch, and the way in from Connect Gmail. The launch, Disconnect Gmail and Sign out each had a fault on film and were cured.
- Connect Gmail's slider, connecting and failing. As the track closes, Gmail's logo is left outside it for about a tenth of a second while it fades, as decided.
- The small iPhone: only home with the wallet open.

Not looked at yet: four and five cards, a standing card opening its page, Reduce Motion, the rest on the small iPhone, and items 3, 5, 7, 8 and 9 below, except the measures in 8, 9 and 10, which are done. The last commit's screens were compiled and filmed, and the logic tests were last run on the one before it.

**For the Mac, in this order.** Made-up data only, a Simulator made for the run with nothing signed in, one xcodebuild at a time. Nothing goes on the iPhone until the owner says so again.

1. **Keep what is only on the Mac.** `~/Codelabs/kaasu-quiet` holds work that was never pushed: the start of the card page's own top bar, soft top and search fold (`design.md`, 103), and two parked fixes (an empty page for a moment after a swipe from far down a long list to a short one, and "Saravana Bhavan" cut short on the small iPhone). Commit each on a branch of its own and push that branch, never `main`, before anything else. Home's list and the card page's bin are already here, so they aren't written again.
2. **Compile it**: `xcodegen generate`, the Simulator build, `swift test` and the style check (`AGENTS.md`, Checks). An error goes to the thread that wrote the file, in the compiler's own words.
3. **Nothing private, before any install.** PR 14's read-again check on the ten made-up cards, and on `pattern.png` and `picture.png` from `829a4a9`. If anything private can be read on a kept picture, the new faces stay off the iPhone. Also the time and the most memory with five pictures.
4. **Home** (`-signedIn -mailConnected -skipSplash`, and with `-openWallet`). On an iPhone 17 Pro the wallet's bottom edge is 488 points down the screen, the three sums are on the same pixels with the wallet open and closed, and the fifth row ends above the home indicator. A tap on a row under "Card dues" puts that card down, and another brings it back. With four and five cards (five leave four rows, and the dues scroll). The small iPhone has three rows. A launch, where the wallet must not jump. From Connect Gmail: one wallet in every frame, which glides up once that page has gone. Disconnect Gmail and Sign out: the wallet comes down first. Hidden amounts. A standing card still opens its page. Reduce Motion.
5. **Card page**, with a card added by `-sampleCard`. The bin is left of Search in glass of its own, a bank's card has none, and it comes and goes once a swipe has ended. The question opens over the bin every time in ten tries, with "Confirm" in red, and a tap elsewhere keeps the card. Confirmed: the row glides to the card before it, the card's edge fades, and the page stays. The main page's wallet then has one card fewer, and after a relaunch the card and its picture are gone. With two added cards, removing the first brings the second into its place. A swipe right after confirming, and going back in the middle of it. If the question doesn't open every time from the top bar, tie it to the page and say so.
6. **Connect Gmail** (`-signedIn`, and with `-mailOutcome failed`). At rest the track looks as in build 25. Blue follows the knob, the track closes to a circle 0.2 seconds after letting go, the spinner shows, and the tick is drawn from its leading side. A failure opens the circle and sends the knob back. Reduce Motion fades only. Then the hand-over to the main page.
7. **Add card** (`-sampleCard`), as PR 15 lists: the front is taken, the title says to turn the card over, the back is taken, the Kind row is filled in, and the button is white with dark words and a dark spinner in all three states. The time from the scan to the finished card.
8. **Categories.** `scripts/shops/measure.sh`, with no Simulator: all it prints and the macOS version go to that thread. In the app, a tap on BigBasket's round symbol opens the menu with Groceries ticked. Changing Swiggy changes all its rows, also after a relaunch. A swipe or a scroll that begins on a symbol opens no menu. The symbol looks the same inside the blur at the bottom. If the menu fails there, it stays out of the iPhone build.
9. **Search in plain words.** `scripts/search/run.sh` (40 phrases, needs Apple Intelligence on the Mac): all it prints goes to that thread. In the app: "shopping over 2000", "food last week", "croma", and typing fast.
10. **Bank emails.** `scripts/emails/measure.sh` (71 made-up emails, and "Wrong" should be 0): all it prints goes to that thread.

**Only the owner, on the iPhone, with a real card.** Hold the front still, put it down and pick it up, turn it half round: none of these is taken as the back. Then the back, within about a second. Credit or debit is filled in from the card. The test of two repair models for scanned cards needs downloads to the Mac, and waits for the owner.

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
