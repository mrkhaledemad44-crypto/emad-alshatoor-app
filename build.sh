#!/bin/bash
set -e
cd /home/sandbox/emad-app
export PATH=$(ls -d /tmp/dl/jdk-17*)/bin:$PATH
BT=$HOME/android-sdk/build-tools/34.0.0; AJ=$HOME/android-sdk/platforms/android-34/android.jar
rm -rf build assets_pkg/assets/www; mkdir -p build/gen build/cls assets_pkg/assets
cp -r www assets_pkg/assets/www
$BT/aapt2 compile --dir res -o build/res.zip
$BT/aapt2 link -o build/base.apk -I $AJ --manifest AndroidManifest.xml -A assets_pkg/assets --java build/gen build/res.zip --min-sdk-version 23 --target-sdk-version 34 --version-code 24 --version-name 24
javac -source 8 -target 8 -cp $AJ -d build/cls $(find src build/gen -name '*.java') 2>/dev/null
$BT/d8 --lib $AJ --output build build/cls/com/emad/shotor/*.class
cp build/base.apk build/app.apk; zip -q -j build/app.apk build/classes.dex
$BT/zipalign -f 4 build/app.apk build/aligned.apk
$BT/apksigner sign --ks ~/emad-keys/emad.jks --ks-pass pass:emadshotor --out build/Emad-Shotor.apk build/aligned.apk
$BT/apksigner verify build/Emad-Shotor.apk && cp build/Emad-Shotor.apk /downloads/Emad-Shotor.apk && ls -la /downloads/Emad-Shotor.apk
