#!/bin/sh
# Tries the plain-words search against Apple's model on this Mac. Made-up data only, and nothing leaves the Mac.
set -e
cd "$(dirname "$0")/../.."
out="$(mktemp -d)/phrases"
find App/Core -name '*.swift' -print0 | xargs -0 xcrun swiftc -parse-as-library -swift-version 6 \
    -default-isolation MainActor -target arm64-apple-macos26.0 -o "$out" \
    App/Model/PhoneModel.swift App/Card/Search/SpendSearcher.swift scripts/search/Phrases.swift
"$out"
