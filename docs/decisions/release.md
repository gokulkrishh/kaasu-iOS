# Decisions: Release

Building the app and getting it onto a phone. Part of `docs/decisions.md`, the index. Oldest first, add new ones at the end.

## Xcode Cloud builds the app (owner, 29 Dec 2026)

"lets get it out. Use xcode cloud for building". The set-up is in `docs/xcode-cloud.md`.

The 25 free hours a month are for the whole Apple team, so kaasu shares them with the owner's other app, which had used about 22 h 40 min of this month's by 25 Dec. So kaasu has one workflow, started only by a tag. Its logic tests run in the cloud session on Linux and cost no hours.

## TestFlight first, with made-up data (proposed, 29 Dec 2026)

The first build is the approved screens on the owner's own iPhone, before there is a server. The page says its amounts are made up. "See all" is left out until its screen is designed, so no button does nothing.

## iOS 26 as the minimum (proposed, 29 Dec 2026)

Liquid Glass starts there. Built with the iOS 27 SDK.

## The bundle ID (owner, 29 Dec 2026)

`com.gokulkrishh.kaasu`, for development. It is registered with the owner's developer team, with Sign in with Apple, so the app runs on their iPhone. It can't be changed once the app is in App Store Connect, so confirm it before the first upload.

## A check on GitHub's Mac, by hand only (proposed, 29 Dec 2026)

A cloud session runs on Linux and can't compile the screens, and Xcode Cloud's hours are kept for uploads. So `.github/workflows/checks.yml` runs the four checks in `AGENTS.md` on GitHub's Mac with Xcode 27.2, and a warning in our own files fails it too.

It has never run. GitHub refused the first try on 29 Dec 2026: "recent account payments have failed or your spending limit needs to be increased". The owner also turned GitHub Actions off for the Uplink iPhone app after its Mac minutes were billed (5 Dec 2026). So it starts only by hand, never on a push or a pull request, until the owner decides otherwise.
