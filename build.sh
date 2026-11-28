#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
: "${ANDROID_PLATFORM_JAR:?Set the path to Android 35 android.jar}"
: "${ANDROID_BUILD_TOOLS:?Set the Android 35 build-tools directory}"
: "${ECJ_JAR:?Set the path to an Eclipse Java compiler JAR}"
: "${PATIENT_TEST_KEYSTORE:?Set the test signing keystore path}"
mkdir -p build/classes build/dex
"$ANDROID_BUILD_TOOLS/aapt2" compile --dir res -o build/res.zip
"$ANDROID_BUILD_TOOLS/aapt2" link -o build/resources.apk -I "$ANDROID_PLATFORM_JAR" --manifest AndroidManifest.xml build/res.zip
java -jar "$ECJ_JAR" -8 -proc:none -bootclasspath "$ANDROID_PLATFORM_JAR:$ANDROID_BUILD_TOOLS/core-lambda-stubs.jar" -d build/classes $(find src -name '*.java')
"$ANDROID_BUILD_TOOLS/d8" --min-api 29 --lib "$ANDROID_PLATFORM_JAR" --output build/dex $(find build/classes -name '*.class')
cp build/resources.apk build/unsigned.apk
(cd build/dex && zip -q ../unsigned.apk classes.dex)
"$ANDROID_BUILD_TOOLS/zipalign" -f 4 build/unsigned.apk build/aligned.apk
"$ANDROID_BUILD_TOOLS/apksigner" sign --ks "$PATIENT_TEST_KEYSTORE" --ks-key-alias patient-test --out build/HASAN_POLYCLINIC_PATIENT_V51_TEST.apk build/aligned.apk
"$ANDROID_BUILD_TOOLS/apksigner" verify --verbose build/HASAN_POLYCLINIC_PATIENT_V51_TEST.apk
