# Decisions: Privacy and sign-in

Who can see what. Part of `docs/decisions.md`, the index. Oldest first, add new ones at the end.

## No cloud AI sees the data (owner, 29 Dec 2026)

No emails, statements, balances or names go to a cloud AI, in the app or while building it. Apple's on-device model is allowed.

## Sign in with Apple only (owner, 29 Dec 2026)

No other way to sign in.

## Amounts hidden until Face ID (owner, 29 Dec 2026)

Replaced the same day for the default: the lock is now off until it is turned on ("The lock is a switch in settings", below). With it on, amounts are hidden until Face ID. Proposed: the token and data key are released only after Face ID, with the iPhone's passcode as the fallback.

## What the lock hides (proposed, 29 Dec 2026)

- **No real digit is drawn.** Every whole number becomes four asterisks (`HiddenText`), so the size of an amount doesn't show either.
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

A hidden amount keeps its currency sign and ≈, and each whole number in it is exactly four asterisks: `≈ ₹****`. A small and a large amount look the same. VoiceOver says "Hidden". The month bars are one height and grey.

## The lock is a switch in settings (owner, 29 Dec 2026)

Not offered since 30 Dec 2026: "remvoe lock with face id for now" (owner). See "No Face ID lock for now" in `design.md`. When it comes back, the switch is on the Settings page.

About the Face ID step after sign-up: "no need for screen liek this. imo. They can just tutnr on the toggle to lock teh app in settings". The step is gone, and signing in opens the main page.

So the lock starts off, and amounts show, until "Lock with Face ID" is turned on in the menu behind the sliders button. This replaces "on by default". An iPhone that had chosen the lock before this has to turn it on again.
