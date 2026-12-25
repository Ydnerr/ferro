#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
BT=${BT:-$ANDROID_HOME/build-tools/35.0.0}
PLATFORM=${PLATFORM:-$ANDROID_HOME/platforms/android-35/android.jar}
NDK=${NDK:-$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64}
out=$(pwd)/../build/native
mkdir -p "$out"/{classes,gen}
cp -r res "$out"
"$BT/aapt2" compile --dir "$out/res" -o "$out/res.zip"
# An ID of its own. The Java code keeps its package.
"$BT/aapt2" link -I "$PLATFORM" --manifest AndroidManifest.xml --java "$out/gen" -o "$out/base.apk" "$out/res.zip" \
    --rename-manifest-package io.github.ydnerr.ferro --version-code "${VERSION_CODE:-1}" \
    --version-name "$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml)" ${DEBUG_APK:+--debug-mode}
compiler=(javac -source 8 -target 8)
if [[ -n ${ECJ:-} ]]; then compiler=(java -jar "$ECJ" -1.8); fi
"${compiler[@]}" -encoding UTF-8 -classpath "$PLATFORM" -d "$out/classes" *.java "$out/gen/app/aerimusic/android/R.java"
"$BT/d8" --min-api 26 --lib "$PLATFORM" --output "$out" "$out"/classes/app/aerimusic/android/*.class
if [[ ${1:-} == java ]]; then exit 0; fi
target=${CARGO_TARGET_DIR:-"$PWD/target"}
cd "$out"
zip -q base.apk classes.dex
for arch in "${@:-aarch64}"; do
    abi=$arch
    if [[ $arch == aarch64 ]]; then abi=arm64-v8a; fi
    mkdir -p "lib/$abi"
    triple=$arch-linux-android
    "$NDK/bin/llvm-strip" --strip-unneeded "$target/$triple/${PROFILE:-debug}/libaeri.so" -o "lib/$abi/libaeri.so"
    if readelf -d "lib/$abi/libaeri.so" | grep -q libc++_shared; then
        cp "$NDK/sysroot/usr/lib/$triple/libc++_shared.so" "lib/$abi/"
    fi
    zip -q base.apk lib/"$abi"/*.so
done
"$BT/zipalign" -f -P 16 4 base.apk aligned.apk
# A release: the key in KEYSTORE, whose password is KEYSTORE_PASSWORD. Else a test, with a key made here.
key=${KEYSTORE:-../debug.jks}
if [[ -z ${KEYSTORE:-} ]]; then KEYSTORE_PASSWORD=android; fi
export KEYSTORE_PASSWORD
if [[ -z ${KEYSTORE:-} && ! -f $key ]]; then
    keytool -genkeypair -keystore "$key" -storepass android -alias debug -keypass android -keyalg RSA -validity 10000 -dname CN=AndroidDebug
fi
"$BT/apksigner" sign --ks "$key" --ks-pass env:KEYSTORE_PASSWORD --out Aeri-Native.apk aligned.apk
"$BT/apksigner" verify --verbose --print-certs Aeri-Native.apk
