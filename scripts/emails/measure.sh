#!/bin/sh
# Reads the made-up emails with Apple's on-device model on this Mac. No Simulator and no xcodebuild. About a minute.
set -e
cd "$(dirname "$0")/../.."
out="$(mktemp -d)/measure"
xcrun swiftc -O -D MEASURE -swift-version 6 -default-isolation MainActor \
    -enable-upcoming-feature NonisolatedNonsendingByDefault -enable-upcoming-feature InferIsolatedConformances \
    -parse-as-library -target arm64-apple-macos26.0 -o "$out" \
    App/Core/*.swift App/Core/Shops/*.swift App/Core/AddCard/*.swift App/Core/Search/*.swift App/Core/Emails/*.swift \
    App/Model/PhoneModel.swift App/Mail/EmailModel.swift Tests/KaasuTests/MadeUpEmails.swift scripts/emails/measure.swift
"$out"
