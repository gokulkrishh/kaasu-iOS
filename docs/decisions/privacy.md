# Decisions: Privacy and sign-in

Who can see what. Part of `docs/decisions.md`, the index. Oldest first, add new ones at the end.

## No cloud AI sees the data (owner, 29 Dec 2026)

No emails, statements, balances or names go to a cloud AI, in the app or while building it. Apple's on-device model is allowed.

## Sign in with Apple only (owner, 29 Dec 2026)

No other way to sign in.

## Amounts hidden until Face ID (owner, 29 Dec 2026)

Replaced the same day for the default: the lock is now off until it is turned on ("The lock is a switch in settings", below). With it on, amounts are hidden until Face ID. Proposed: the token and data key are released only after Face ID, with the iPhone's passcode as the fallback.

## What the lock hides (proposed, 29 Dec 2026)

- **No real digit is drawn.** Every whole number becomes four asterisks (`HiddenText`), so the size of an amount doesn't show either. Since 30 Dec 2026 its width can hint at it: see "Asterisks, not a blur".
- **A sentence with an amount in it is hidden too**, such as "$7,000 at ₹90.00" under US stocks. The first design left it showing. A test checks no visible note names an amount.
- **The month bars are one height while locked.** Their heights would give the pattern away.
- The app locks again whenever it goes to the background, and hides amounts in the app switcher.
- Face ID is asked for once the splash ends. After a cancel, the "Unlock with Face ID" button stays.

## Signing in before there is a server (proposed, 29 Dec 2026)

Sign in with Apple works on the phone alone. The app asks Apple for no name or email, keeps Apple's ID for the owner in the Keychain, and sends nothing. If the owner stops using it for kaasu in iPhone Settings, they are signed out at the next launch.

## Turning the lock off (proposed, 29 Dec 2026)

Turning the lock off asks for Face ID first, or anyone holding the unlocked phone could. With it off, the eye still hides amounts by hand.

The password for a locked statement isn't kept or sent. The made-up statement says not to type a real one.

## Asterisks, not a blur (owner, 29 Dec 2026)

The owner's words: "Bluring is not good. It should be ** instead of blue." This replaces the blur the app first had.

A hidden amount is only asterisks, with no currency sign: "when hidden remove the currentcy as well" (owner, 30 Dec 2026). A ≈ or a minus in front stays, and each whole number is exactly four asterisks: `≈ ****`. A small and a large amount look the same. VoiceOver says "Hidden". The month bars are one height and grey.

Since "Hidden amounts are as big as the numbers" (owner, 30 Dec 2026, in `design.md`) an amount keeps its own width while hidden. It is still four stars for every amount, with no digit drawn. But what stands beside a longer amount can be a few points further away, which hints at its length (proposed: it is what keeps things from moving).

## The lock is a switch in settings (owner, 29 Dec 2026)

Not offered since 30 Dec 2026: "remvoe lock with face id for now" (owner). See "No Face ID lock for now" in `design.md`. When it comes back, the switch is on the Settings page.

About the Face ID step after sign-up: "no need for screen liek this. imo. They can just tutnr on the toggle to lock teh app in settings". The step is gone, and signing in opens the main page.

So the lock starts off, and amounts show, until "Lock with Face ID" is turned on in the menu behind the sliders button. This replaces "on by default". An iPhone that had chosen the lock before this has to turn it on again.

## What is kept of a scanned card (proposed, 30 Dec 2026)

What is kept: the card's face as kaasu drew it, the bank, the card's name, credit or debit, the network and the last four digits. On a card with a pattern or a picture the face is the bank's artwork from the photo, wiped. Never the photos themselves, the full number, the expiry, the holder's name or the CVV.

- **What of the photo reaches the face** (`CardDrawing`). On a plain card: the colours and edges of its large shapes, the letters of words known to be the bank's, and small marks without words. On a card with a pattern or a picture, the bank's artwork itself, since "I want the exact card" (owner, 30 Dec 2026). The number, the name and the dates are taken out of it first and filled from the rest of the card (`PatternRepair`, `EdgeRepair`, `PictureWipe`), always as whole boxes, never by the digits' shape. A test proves it for both: two cards that differ only there come out the same, byte for byte.
- **Up to five photos are joined into one**, to lose reflections. The same places are wiped, the result is read again like any other, and the photos stay in memory only until the page closes.
- **When in doubt, it goes.** A line stays only if all its words are ones banks print on cards (`CardVocabulary.swift`), or the back uses them to name the card. A person's name can't be told from a card's name by where it stands or by iOS: "PRIYA RAMAN", made up, got past both in the Simulator. The cost is that a card name kaasu doesn't know isn't drawn until the owner types it. If only part of the number is read, nothing on its line is drawn. If none is read on either side, a pattern has a hole in the place the card standard gives it.
- **Then it is read again**, as a stranger would. If anything private can be read, the card is drawn without its pattern, then without the word.
- **Which way up the card is** goes by the direction its words run, as Vision reads upside-down words just as well. The first Simulator run went by the number of letters, took a card for upside down and left the name on it.
- **It all happens on the iPhone.** Vision finds the card and reads it. Apple's on-device model picks out the bank and the card's name, from the picture on iOS 27 and from the words on iOS 26. Its answer counts only when it is printed on the card. Apple's server model is never used. An iPhone without Apple Intelligence goes by plain rules (`CardReader`).
- **Where it is.** No database (owner, 30 Dec 2026): one small file and a picture for each card, in the app's own folder. They are still there after the app closes. They are locked with the iPhone, are not in its backup, and go at Sign out or with "Remove card".
- The app switcher's picture never shows the camera or the photo.
