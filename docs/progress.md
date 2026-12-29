# Progress

Where kaasu stands. Update it when a screen is done or a decision is made, so the next session starts from here. The why behind each: `docs/decisions.md`.

Designs: [the canvas](https://claude.ai/artifact/L1TNCk2EkgsKT9QpmVMLRy), private to the owner, made-up data only.

## App

| Part | State |
|---|---|
| Main screen | Design approved (owner, 29 Dec 2026). Written in SwiftUI with made-up data. **Not compiled yet.** |
| Wallet | Written with the main screen. **Not compiled yet.** |
| Lock | Face ID, Touch ID or passcode, written. **Not tried on a phone.** |
| App icon | Drawn and in the app |
| Splash | Written with two Metal shaders. **Not compiled yet**; its timing is tested |
| Card page, Search, Add, Needs review, sign-up, Face ID step | Designed on the canvas (29 Dec 2026). Each needs the owner's yes before it is built |
| Dark mode | Colours are in the app. Drawn on the canvas for the main page, waiting for the owner's yes |
| Settings, all expenses | Not designed |

Checked so far, on Linux: 15 logic tests, the style check, that `project.yml` makes a valid project, and the screens' types against a small stand-in for SwiftUI. The real SwiftUI and the shaders need a Mac or Xcode Cloud to compile.

## Server

Not started. The build phases are in `docs/research/data-sources.md`.

## Next

1. Compile the app and fix what comes up.
2. Set up the Xcode Cloud workflow, once, in Xcode (`docs/xcode-cloud.md`).
3. Upload the first TestFlight build.
4. Build the remaining screens as the owner approves them.
5. Start the server and the first email parser.

## Still open for the owner

1. Which bank, investment, insurance and loan emails actually arrive. The owner checks their own inbox, not with an AI tool.
2. Whether bank alerts survive Gmail forwarding with their sender check intact.
3. Whether ICICI emails UPI payments made in Google Pay or PhonePe, tested after 7 January 2027.
4. Which country the Wise account is registered in, and whether it is personal or business.
5. The bundle ID, before the first upload.

The full list, with the test for each, is in the research report under "Open questions".
