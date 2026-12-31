#!/bin/sh
# Measures the shop categories on this Mac. No Simulator and no xcodebuild. About two
# minutes: three ways of asking, one name at a time. Give it other lists to use those instead.
set -e
cd "$(dirname "$0")/../.."
out="$(mktemp -d)/measure"
xcrun swiftc -O -swift-version 6 -default-isolation MainActor -enable-upcoming-feature NonisolatedNonsendingByDefault \
    -parse-as-library -target arm64-apple-macos26.0 -o "$out" \
    $(find App/Core -name '*.swift') App/Model/PhoneModel.swift \
    App/Shops/ShopSorter.swift scripts/shops/measure.swift
"$out" "${@:-scripts/shops/names-third.txt}"
