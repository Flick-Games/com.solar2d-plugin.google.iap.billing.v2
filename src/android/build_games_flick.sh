#! /bin/bash
# Builds the Android plugin and deploys it as the games.flick plugin.google.iap.billing.v2
# Android package in ~/Solar2DPlugins, the same way the other games.flick plugins are deployed.
# Needs JDK 17: Android Studio's is used when present (the shell's JAVA_HOME is often an older JDK, which fails
# with "No matching variant of com.android.tools.build:gradle"). Set BILLING_JAVA_HOME to use another.
set -e
cd "$(dirname "$0")"

PLUGIN_NAME=google.iap.billing.v2
DEST="$HOME/Solar2DPlugins/games.flick/plugin.$PLUGIN_NAME/android"
UPSTREAM_ASSETS=../../plugins/2025.3721/android
OUT=build/games_flick_output

STUDIO_JDK="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
if [ -n "$BILLING_JAVA_HOME" ]; then
    export JAVA_HOME="$BILLING_JAVA_HOME"
elif [ -d "$STUDIO_JDK" ]; then
    export JAVA_HOME="$STUDIO_JDK"
fi

./gradlew :plugin:assembleRelease --no-daemon --console=plain

FILE=plugin/build/outputs/aar/plugin-release.aar
if [ ! -f "$FILE" ]; then
    echo "$FILE does not exist."
    exit 1
fi

rm -rf "$OUT"
mkdir -p "$OUT"
cp "$FILE" "$OUT/plugin-$PLUGIN_NAME.aar"
# the billing library version the app is built with comes from here: keep it equal to plugin/build.gradle
cp "$UPSTREAM_ASSETS/corona.gradle" "$OUT/corona.gradle"
# upstream ships a jar; we ship the aar, so the metadata format differs
sed "s/format = 'jar'/format = 'aar'/" "$UPSTREAM_ASSETS/metadata.lua" > "$OUT/metadata.lua"
grep -q "format = 'aar'" "$OUT/metadata.lua"

PLUGIN_VERSION=$(grep -o "billingclient:billing:[0-9.]*" plugin/build.gradle)
grep -q "$PLUGIN_VERSION" "$OUT/corona.gradle" || { echo "corona.gradle and plugin/build.gradle name different billing library versions"; exit 1; }

if [ -f "$DEST/data.tgz" ]; then
    STAMP=$(date +%Y_%m_%d_%H%M)
    mkdir -p "$DEST/../old/android_$STAMP"
    mv "$DEST/data.tgz" "$DEST/../old/android_$STAMP/data.tgz"
    echo "previous android/data.tgz archived to old/android_$STAMP"
fi
mkdir -p "$DEST"
(cd "$OUT" && COPYFILE_DISABLE=true tar -czvf data.tgz --exclude=".*" --exclude="*.tgz" *)
mv "$OUT/data.tgz" "$DEST/data.tgz"
echo "deployed: $DEST/data.tgz"
tar -tzf "$DEST/data.tgz"
