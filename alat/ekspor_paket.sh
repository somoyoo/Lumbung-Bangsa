#!/bin/bash
# Membuat build/LumbungBangsa.exe dan .apk di Linux. Perlu: templat ekspor 4.4.1, java, apksigner, zipalign.
G=${GODOT:-/tmp/claude-0/s/323022667348/scratchpad/gd/Godot_v4.4.1-stable_linux.x86_64}
A=$(dirname "$(realpath "$0")"); K=~/.local/share/godot/keystores/debug.keystore; D=~/.sdk-godot
mkdir -p $D/build-tools/34.0.0 $D/platform-tools "$A/../build" ~/.config/godot $(dirname $K)
ln -sf "$(which apksigner)" $D/build-tools/34.0.0/apksigner; ln -sf "$(which zipalign)" $D/build-tools/34.0.0/zipalign
printf '#!/bin/sh\nexit 0\n' > $D/platform-tools/adb; chmod +x $D/platform-tools/adb
[ -f $K ] || keytool -genkeypair -keystore $K -storepass android -alias androiddebugkey -keypass android -keyalg RSA -validity 9999 -dname "CN=Android Debug,O=Android,C=US"
cat > ~/.config/godot/editor_settings-4.4.tres <<X
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/android_sdk_path = "$D"
export/android/java_sdk_path = "$(dirname "$(dirname "$(readlink -f "$(which java)")")")"
export/android/debug_keystore = "$K"
export/android/debug_keystore_user = "androiddebugkey"
export/android/debug_keystore_pass = "android"
X
cd "$A/../game"
$G --headless --path . --export-release Windows ../build/LumbungBangsa.exe 2>&1 | grep -iE "error|SCRIPT|fail|missing"
GODOT_ANDROID_KEYSTORE_RELEASE_PATH=$K GODOT_ANDROID_KEYSTORE_RELEASE_USER=androiddebugkey GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=android $G --headless --path . --export-release Android ../build/LumbungBangsa.apk 2>&1 | grep -iE "error|SCRIPT|fail|missing"
ls -la ../build; apksigner verify -v ../build/LumbungBangsa.apk | head -5
