#!/bin/bash
set -eo pipefail
source env.sh
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$PWD/.local/game.jks" GODOT_ANDROID_KEYSTORE_RELEASE_USER=brasas GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$(cat .local/pass)"
"$engine" --headless --path game --editor --quit
"$engine" --headless --path game --export-release Android "$PWD/.local/raw.apk"
v=$(sed -n 's/^config\/version="\(.*\)"/\1/p' game/project.godot)
f=apk/brasas-$v.apk
cp .local/raw.apk "$f"
apksigner verify "$f"
aapt dump badging "$f" | grep -E '^package:|native-code|INTERNET'
