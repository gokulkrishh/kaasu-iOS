#!/bin/bash
# Xcode Cloud runs this after it clones the repository, before it builds (docs/xcode-cloud.md). The project is written
# from project.yml and never committed, so XcodeGen makes it here. Nothing here reads or prints a secret.
set -euo pipefail
cd "${CI_PRIMARY_REPOSITORY_PATH:?This runs only in Xcode Cloud}"

step() { echo "time: $1 $((SECONDS - ${2}))s"; }

# Homebrew comes with Xcode Cloud's Mac. Skip its self-update, which adds a minute.
start=$SECONDS
export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1 HOMEBREW_NO_ANALYTICS=1 HOMEBREW_NO_ENV_HINTS=1
command -v xcodegen >/dev/null || brew install --quiet xcodegen
step "XcodeGen install" "$start"

# The splash is drawn with Metal shaders, and Xcode ships the Metal compiler as a separate download.
start=$SECONDS
xcrun metal --version >/dev/null 2>&1 || xcodebuild -downloadComponent MetalToolchain
step "Metal Toolchain" "$start"

start=$SECONDS
xcodegen generate --quiet
step "project" "$start"
