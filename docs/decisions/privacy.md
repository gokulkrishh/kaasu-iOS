# Decisions: Privacy and sign-in

Who can see what. Part of `docs/decisions.md`, the index. Oldest first, add new ones at the end.

## No cloud AI sees the data (owner, 29 Dec 2026)

No emails, statements, balances or names go to a cloud AI, in the app or while building it. Apple's on-device model is allowed.

## Sign in with Apple only (owner, 29 Dec 2026)

No other way to sign in.

## Amounts hidden until Face ID (owner, 29 Dec 2026)

Blurred by default, with Face ID set up at sign-up. Proposed: the token and data key are released only after Face ID, with the iPhone's passcode as the fallback.

## What the lock hides (proposed, 29 Dec 2026)

- **The blurred digits aren't the real ones.** A blur can be undone when the font and size are known, so every digit is drawn as an 8 while locked (`HiddenText`).
- **A sentence with an amount in it is hidden too**, such as "$7,000 at ₹90.00" under US stocks. The first design left it showing. A test checks no visible note names an amount.
- **The month bars are one height while locked.** Their pattern would show through a blur.
- The app locks again whenever it goes to the background, and hides amounts in the app switcher.
- Face ID is asked for once the splash ends. After a cancel, the "Unlock with Face ID" button stays.

## Signing in before there is a server (proposed, 29 Dec 2026)

Sign in with Apple works on the phone alone. The app asks Apple for no name or email, keeps Apple's ID for the owner in the Keychain, and sends nothing. If the owner stops using it for kaasu in iPhone Settings, they are signed out at the next launch.

## Turning the lock off (proposed, 29 Dec 2026)

The lock is on unless the owner turns it off, at sign-up or later. Turning it off later asks for Face ID first, or anyone holding the unlocked phone could. With it off, the eye still hides amounts by hand.

The password for a locked statement isn't kept or sent. The made-up statement says not to type a real one.
