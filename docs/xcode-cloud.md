# Xcode Cloud

Xcode Cloud builds kaasu on Apple's Macs and sends it to TestFlight (owner, 29 Dec 2026: "Use xcode cloud for building"). The set-up copies the owner's Uplink iPhone app, where it already works.

## The workflow

One workflow, named exactly `TestFlight`:

- **Start condition:** Tag Changes, tags beginning with `testflight-`. Nothing starts on a push or a pull request.
- **Action:** Archive, iOS, scheme Kaasu, prepared for TestFlight (internal testing only).
- **Environment:** the newest released Xcode and macOS.
- **Post-action:** TestFlight Internal Testing, with the owner as the tester. Internal testing needs no App Review.

`ci_scripts/ci_post_clone.sh` installs XcodeGen and the Metal Toolchain, then writes the project from `project.yml`.

## Setting it up, once

Apple only allows the first workflow to be made in Xcode, on a Mac ([Apple: Configuring your first Xcode Cloud workflow](https://developer.apple.com/documentation/xcode/configuring-your-first-xcode-cloud-workflow)). After that it can be edited in App Store Connect.

1. Get the project and open it:

   ```sh
   git clone https://github.com/gokulkrishh/kaasu-iOS.git && cd kaasu-iOS && xcodegen generate && open Kaasu.xcodeproj
   ```

2. Open the Report navigator (the last sidebar icon), then Cloud, then Get Started. Pick the Kaasu app.
3. Edit the workflow to match the list above.
4. Allow Apple's GitHub app on `gokulkrishh/kaasu-iOS` when asked. Let Xcode make the app record in App Store Connect, with the bundle ID `com.gokulkrishh.kaasu`.
5. The app uses Sign in with Apple. If Xcode shows a signing error, open the Kaasu target, then Signing & Capabilities, and let it register the App ID.
6. Start the first build.

## Uploading a build

Only when the owner says so. Push a tag on `main`'s latest commit: `testflight-<version>-<date>`, such as `testflight-0.1.0-2026-12-30`. Xcode Cloud signs with Apple's own cloud certificates, so no key of ours is there, and it sets the build number itself.

The result shows on the commit in GitHub, readable with `gh api repos/gokulkrishh/kaasu-iOS/commits/<sha>/check-runs`.

## Budget

The Apple Developer Program includes 25 compute hours a month for the whole team, so kaasu shares them with Uplink. Uplink's notes say 22 h 42 min were used by 25 Dec 2026, and that the hours reset on 20 Jan 2027. Until then about 2 hours are left for both apps' uploads.

- When the hours run out, builds wait for the next month. It can't become a bill unless a plan is bought. Never buy or suggest one.
- Compile on the Mac before tagging, so an hour isn't spent finding a typo.
- Run `swift test` in the cloud session, not in the workflow.
