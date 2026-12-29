# Decisions: Release

Building the app and getting it onto a phone. Part of `docs/decisions.md`, the index. Oldest first, add new ones at the end.

## Xcode Cloud builds the app (owner, 29 Dec 2026)

"lets get it out. Use xcode cloud for building". The set-up is in `docs/xcode-cloud.md`.

The 25 free hours a month are for the whole Apple team, so kaasu shares them with the owner's other app, which had used about 22 h 40 min of this month's by 25 Dec. So kaasu has one workflow, started only by a tag. Its logic tests run in the cloud session on Linux and cost no hours.

## TestFlight first, with made-up data (proposed, 29 Dec 2026)

The first build is the approved main screen on the owner's own iPhone, before there is a server. The page says its amounts are made up. Buttons whose screens aren't approved yet (Search, Add, Settings, See all) are left out, so no button does nothing.

## iOS 26 as the minimum (proposed, 29 Dec 2026)

Liquid Glass starts there. Built with the iOS 27 SDK.

## The bundle ID (proposed, 29 Dec 2026)

`com.gokulkrishh.kaasu`. It can't be changed once the app is in App Store Connect, so confirm it before the first upload.
