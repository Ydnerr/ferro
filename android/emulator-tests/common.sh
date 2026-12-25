# What the tests in this folder share. $1 is an APK for x86_64 built with DEBUG_APK=1, so that
# `run-as` reaches the app's files. Screenshots and logs go to ./emulator.
set -u
P=io.github.ydnerr.ferro; ACTIVITY=$P/app.aerimusic.android.AeriActivity
HERE=$(cd "$(dirname "$0")" && pwd); OUT=emulator; mkdir -p $OUT
a() { adb shell "$@"; }
n=0; shot() { n=$((n + 1)); adb exec-out screencap -p > "$OUT/$(printf %02d $n)-$1.png"; }
open() { a am start -W -n $ACTIVITY; }
log() { a "run-as $P cat files/ferro.log"; }
# A file into the app's own: put <file> <where>
put() { adb push -q "$1" /data/local/tmp/put > /dev/null; a chmod 644 /data/local/tmp/put; a "run-as $P sh -c 'mkdir -p \$(dirname files/$2); cp /data/local/tmp/put files/$2'"; }
screen() { a wm size "$1"; a wm density "$2"; k=$(($2 / 16)); }
# Taps in points, of which the screen is 360 wide; `at` counts from under the status bar.
tap() { a input tap $(($1 * k / 10)) $(($2 * k / 10)); sleep "${3:-3}"; }
at() { tap "$1" $((top + $2)) "${3:-3}"; }
# One of Android's own buttons, by what it says.
press() {
  set -- $(a "uiautomator dump /data/local/tmp/ui.xml > /dev/null; cat /data/local/tmp/ui.xml" | grep -oP "text=\"$1\"[^>]*bounds=\"\[\K[0-9,\]\[]+" | head -1 | tr -s '][,' ' ')
  [ $# = 4 ] && a input tap $((($1 + $3) / 2)) $((($2 + $4) / 2)); sleep 3
}
back() { for _ in $(seq "${1:-1}"); do a input keyevent 4; sleep "${2:-2}"; done; }
inset() { a dumpsys window displays | grep -oP "ITYPE_$1 frame=\\[\\K[0-9,\\]\\[]+" | head -1 | tr -s '][,' ' '; }
bars() {
  set -- $(inset NAVIGATION_BAR); bottom=$((${2:-2304} * 10 / k)); tab=$((bottom - 28))
  set -- $(inset STATUS_BAR); top=$((${4:-72} * 10 / k))
}
# YouTube turns GitHub's servers away, so what plays is made here. Its cover comes off the web, as a song's does.
COVER=https://raw.githubusercontent.com/$(git -C "$HERE" remote get-url origin | sed -E 's|.*github\.com[/:]||; s|\.git$||')/$(git -C "$HERE" rev-parse HEAD)/android/emulator-tests/cover.jpg
song() {   # number, title, artist, seconds it says it has
  ffmpeg -v error -y -f lavfi -i "sine=frequency=$((220 * $1 + 220)):duration=${5:-20}" -c:a aac -b:a 128k "$1.m4a"; put "$1.m4a" "songs/$1.m4a"
  echo "\"test000000$1\":{\"path\":\"/data/user/0/$P/files/songs/$1.m4a\",\"duration_ms\":$4000,\"loudness_db\":null,\"track\":{\"id\":\"test000000$1\",\"title\":\"$2\",\"artists\":[{\"name\":\"$3\",\"id\":null}],\"album\":null,\"duration\":$4,\"thumbs\":[{\"url\":\"$COVER\",\"width\":900,\"height\":900}],\"track_nr\":null,\"plays\":null}}"
}

screen 1080x2376 480; a settings put system screen_off_timeout 1800000; a settings put global hide_error_dialogs 1
adb install -r -g "$1" || exit 1
a wm dismiss-keyguard
