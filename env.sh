base=${GODOT_TOOLS:-$(echo ~/Documents/Codex/2026-12-04/ref*/work)}
export JAVA_HOME="$base/android/jdk-17.0.17+10"
export PATH="$JAVA_HOME/bin:$base/android/sdk/build-tools/35.0.0:$PATH"
export XDG_DATA_HOME="$PWD/.local/data" XDG_CONFIG_HOME="$PWD/.local/config" XDG_CACHE_HOME="$PWD/.local/cache"
engine="$base/engine/Godot_v4.5.1-stable_linux.x86_64"
mkdir -p .local/{data,config}/godot
ln -sfn "$base/xdg/data/godot/export_templates" .local/data/godot/export_templates
printf '[gd_resource type="EditorSettings" format=3]\n[resource]\nexport/android/java_sdk_path = "%s"\nexport/android/android_sdk_path = "%s"\n' "$JAVA_HOME" "$base/android/sdk" >.local/config/godot/editor_settings-4.5.tres
if [ ! -f .local/debug.keystore ]; then
keytool -genkeypair -keystore .local/debug.keystore -alias androiddebugkey -keyalg RSA -validity 10000 -dname CN=Android -storepass android
fi
printf 'export/android/debug_keystore = "%s/.local/debug.keystore"\nexport/android/debug_keystore_pass = "android"\n' "$PWD" >>.local/config/godot/editor_settings-4.5.tres
