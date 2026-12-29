# Progress

Where kaasu stands. Update it when a screen is done or a decision is made, so the next session starts from here. The why behind each: `docs/decisions.md`.

Designs: [the canvas](https://claude.ai/artifact/L1TNCk2EkgsKT9QpmVMLRy), private to the owner, made-up data only.

## App

| Part | State |
|---|---|
| Main screen, wallet, lock | Written |
| Splash | Written with two Metal shaders. Its timing is tested |
| App icon | Drawn and in the app |
| Sign-up, Face ID step, card page, Search, Add, Needs review | Approved (owner, 29 Dec 2026) and written |
| Dark mode | Approved with them. The colours are in the app |
| All expenses ("See all"), Settings | Not designed. The sliders button has the lock and Sign out |

**The app compiles, and nobody has looked at it running yet** (29 Dec 2026). On the owner's Mac with Xcode 27.3 (27C47), for the Simulator: no errors, no warnings from our own files, the Metal shaders included. The 29 logic tests and the style check pass there too. Not checked: Xcode 27.2, the version `project.yml` names; how anything looks or moves; Face ID, the Keychain and Sign in with Apple while running.

The data is made up and the day is fixed at 29 Dec 2026. What is added is cleared when the app closes.

## Server

Not started. The build phases are in `docs/research/data-sources.md`.

## Next

1. Look at every screen in the Simulator, in light, dark and the largest text size, and fix what comes up.
2. Set up the Xcode Cloud workflow, once, in Xcode (`docs/xcode-cloud.md`).
3. Upload the first TestFlight build.
4. Start the server and the first email parser.

## Still open for the owner

1. Which bank, investment, insurance and loan emails actually arrive. The owner checks their own inbox, not with an AI tool.
2. Whether bank alerts survive Gmail forwarding with their sender check intact.
3. Whether ICICI emails UPI payments made in Google Pay or PhonePe, tested after 7 January 2027.
4. Which country the Wise account is registered in, and whether it is personal or business.
5. The bundle ID, before the first upload.

The full list, with the test for each, is in the research report under "Open questions".
