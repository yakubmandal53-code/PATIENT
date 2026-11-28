#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

: "${ANDROID_PLATFORM_JAR:?Set the path to Android 35 android.jar}"
: "${ANDROID_BUILD_TOOLS:?Set the Android build-tools directory}"
: "${CM_KEYSTORE_PATH:?Set the signing keystore path}"
: "${CM_KEYSTORE_PASSWORD:?Set the keystore password}"
: "${CM_KEY_ALIAS:?Set the signing key alias}"
: "${CM_KEY_PASSWORD:?Set the signing key password}"
export CM_KEYSTORE_PASSWORD CM_KEY_PASSWORD

output=build/HASAN_POLYCLINIC_PATIENT_V51_TEST.apk
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p build "$work/classes" "$work/dex"
rm -f -- "$output"
"$ANDROID_BUILD_TOOLS/aapt2" compile --dir res -o "$work/res.zip"
"$ANDROID_BUILD_TOOLS/aapt2" link -o "$work/unsigned.apk" -I "$ANDROID_PLATFORM_JAR" --manifest AndroidManifest.xml "$work/res.zip"
find src -name '*.java' -print > "$work/sources.txt"
javac -source 8 -target 8 -proc:none \
  -bootclasspath "$ANDROID_PLATFORM_JAR:$ANDROID_BUILD_TOOLS/core-lambda-stubs.jar" \
  -d "$work/classes" @"$work/sources.txt"
find "$work/classes" -name '*.class' -print > "$work/classes.txt"
"$ANDROID_BUILD_TOOLS/d8" --min-api 29 --lib "$ANDROID_PLATFORM_JAR" --output "$work/dex" @"$work/classes.txt"
(cd "$work/dex" && zip -q ../unsigned.apk classes.dex)
"$ANDROID_BUILD_TOOLS/zipalign" -f 4 "$work/unsigned.apk" "$work/aligned.apk"
"$ANDROID_BUILD_TOOLS/apksigner" sign --ks "$CM_KEYSTORE_PATH" --ks-key-alias "$CM_KEY_ALIAS" \
  --ks-pass env:CM_KEYSTORE_PASSWORD --key-pass env:CM_KEY_PASSWORD --out "$output" "$work/aligned.apk"
"$ANDROID_BUILD_TOOLS/apksigner" verify --verbose "$output"
