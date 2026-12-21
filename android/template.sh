# Build a local copy of the standard Godot template with the updater bridge.
sdk_jar="${ANDROID_JAR:-../worktime/.tools/sdk/platforms/android-35/android.jar}"
out="$PWD/.local/updater"
mkdir -p "$out/dex" "$out/classes"
javac --release 8 -encoding UTF-8 -classpath "$sdk_jar" -d "$out/classes" android/*.java
d8 --release --min-api 24 --lib "$sdk_jar" --output "$out/dex" "$out"/classes/com/levymtmr/brasas/*.class
cp "$out/dex/classes.dex" "$out/classes2.dex"
cp "$XDG_DATA_HOME/godot/export_templates/4.5.1.stable/android_release.apk" "$out/template.apk"
zip -q -j -0 "$out/template.apk" "$out/classes2.dex"
