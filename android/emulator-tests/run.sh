#!/bin/bash
# Ferro in an emulator the size of a phone. The second argument has the parts to run (functions below), or `all`.
. "$(dirname "$0")/common.sh"

start() {
  songs=$(for i in $(seq 0 9); do
    # One is a real song's name, to see its lyrics found and kept.
    [ "$i" = 1 ] && song 1 Evaluasi Hindia 197 || song "$i" "Song $i 日本語 🎵" "Singer $i" 20
  done | paste -sd,)
  echo "{$songs}" > downloads.json; put downloads.json downloads.json
  adb logcat -c; open; sleep 5; shot first-open; sleep 20; shot home; bars
}

screens() {
  at 200 28; a input text hindia; a input keyevent 66; sleep 10; shot results
  at 320 461; shot song-menu; tap 230 589 6; shot song-info; back
  at 80 186 10; shot artist; a input swipe 540 1700 540 700 250; sleep 3; shot artist-further
  at 80 576 10; shot album; back 2
}

# What plays: 3 is playing, 2 paused.
now() { echo "$(($(date +%s) - off)) s, $1: $(a dumpsys media_session | grep -A20 "package=$P" | grep -oP 'state=PlaybackState \{state=\K[^,]*|position=\K[0-9]+|description=.*' | head -4 | tr '\n' ' ')"; }

# More than three songs with the screen off, some in doze, then what a headset and a call do.
background() {
  tap 225 $tab 4; at 154 231 4; shot downloads; at 50 286 5; shot playing
  tap 150 $((tab - 60)) 5; shot player; at 331 36; shot player-menu; back
  tap 225 $((bottom - 27)); shot up-next; a input swipe 852 824 852 1390 1500; sleep 2; shot up-next-moved
  tap 135 $((bottom - 27)) 6; shot lyrics; tap 45 $((bottom - 27)) 2
  a cmd statusbar expand-notifications; sleep 3; shot notification; a cmd statusbar collapse; sleep 1
  a locksettings set-disabled false; a input keyevent 26; off=$(date +%s)
  { for _ in 1 2 3 4 5; do now "screen off"; sleep 8; done
    a dumpsys battery unplug; a dumpsys deviceidle force-idle > /dev/null
    for _ in 1 2 3 4 5; do now doze; sleep 8; done
    a dumpsys deviceidle unforce > /dev/null; a dumpsys battery reset
    for key in pause play next; do a cmd media_session dispatch $key; sleep 2; now "headset's $key"; done
    a cmd notification post -t Hello tag there > /dev/null; sleep 0.3; now "a notification"; sleep 3; log | grep -o "another app's sound: .*"
    adb emu gsm call 5551234; sleep 5; now "a call"; adb emu gsm cancel 5551234; sleep 4; now "the call over"
    a dumpsys power | grep -iE "aeri|mWakefulness="; } | tee $OUT/screen-off.txt
  a input keyevent 224; sleep 3; shot lock-screen; a wm dismiss-keyguard; sleep 4; shot unlocked
}

# Back leaves the app one step at a time and the song goes on; then turned on its side and back.
leaving() {
  back; shot back; tap 45 $tab 5; shot song-mix; back 4 1; sleep 2; shot launcher
  a input swipe 540 1900 540 500 200; sleep 3; shot app-drawer; echo "left: $(now "")" | tee -a $OUT/screen-off.txt
  open; sleep 4; shot reopened; a settings put system accelerometer_rotation 0
  a settings put system user_rotation 1; sleep 4; shot sideways; a settings put system user_rotation 0; sleep 4; shot upright
}

# Last session's song waits, paused: a tap on it in Song mix plays it.
again() {
  off=$(date +%s); { for tapped in "a song of Song mix" "the same one, after a restart"; do a input keyevent 3; sleep 3; a am force-stop $P; open; sleep 8; bars; at 120 218 6; now "$tapped"; done; } | tee $OUT/again.txt
  shot again
}

settings() {
  # A song of the phone's, paused: the message that one can't be played would lie over what's tapped.
  tap 225 $tab 4; at 154 231 4; at 50 286 2; a cmd media_session dispatch pause; sleep 9
  tap 315 $tab; shot settings; at 70 587; shot sound; a input swipe 540 1900 540 900 250; sleep 3; shot quality; back
  at 70 413; shot themes; at 109 236; shot dropdown; back 2
  a input swipe 540 1900 540 500 250; sleep 3; shot settings-end; tap 150 486; shot content; back; a input swipe 540 1900 540 500 250; sleep 3
  tap 150 614 4; shot about; a input swipe 540 1900 540 500 250; sleep 3; shot about-end; back 2
}

# YouTube turns GitHub's servers away, after up to 15 seconds: the message has a Sign in button, and Play asks again.
# The first result is a music video, of which there's only the sound.
refused() {
  turned() { log | grep -c "play .*refusing"; }
  open; sleep 2; tap 45 $tab; at 200 28; a input text hindia%sevaluasi; a input keyevent 66; sleep 10; shot song-results; was=$(turned)
  adb emu network delay 2000 > /dev/null; at 296 311 1; shot loading; adb emu network delay none > /dev/null; for _ in $(seq 40); do [ "$(turned)" -gt "$was" ] && break; sleep 0.5; done; sleep 1; shot refused
  tap 278 $((bottom - 205)) 9; shot sign-in; back; tap 278 $((tab - 60)) 1; shot asked-again; tap 150 $((tab - 60)) 0; shot cover-at-once; sleep 2; shot cover
  tap 36 $((bottom - 104)); tap 324 $((bottom - 104)) 12; shot shuffle-repeat; tap 315 $((bottom - 27)) 6; shot related; tap 45 $((bottom - 27)) 2; back 2
}

# What a frame costs, as the log has it: on a small screen, which the emulator's drawing holds up less.
frames() {
  screen 540x1188 240; sleep 5; bars
  cost() { echo "$1:"; log | grep 'frames a second' | tail -n "$2" | cut -d']' -f2; }
  swipes() { for _ in $(seq 8); do a input swipe 270 800 270 400 150; sleep 0.4; a input swipe 270 400 270 800 150; sleep 0.4; done; }
  { tap 45 $tab 5; swipes; cost "Home, swiped" 3; tap 225 $tab 4; at 154 231 4; at 50 286 5; swipes; cost "a list, swiped as a song plays" 3
    tap 150 $((tab - 60)) 12; cost "the player, left alone" 2; } | tee $OUT/frames.txt
  a "run-as $P ls -laR files" > $OUT/files.txt 2>&1; screen 1080x2376 480
}

# Light mode, and what an update shows first: What's new, from Ferro's own releases.
light() {
  a am force-stop $P; a "run-as $P cat files/app.ron" > app.ron; sed -i 's/"appearance": *"[a-z]*"/"appearance":"light"/' app.ron; put app.ron app.ron
  open; sleep 15; bars; shot light; tap 150 $((tab - 60)) 5; shot light-player; tap 324 $((bottom - 241)) 1; shot heart-signed-out; back; tap 315 $tab; shot light-settings
  a am force-stop $P; sed -E 's/("appearance": *)"[a-z]*"/\1"dark"/; s/("last_version": *)"[^"]*"/\1"0.4.9"/' app.ron > new.ron; put new.ron app.ron
  open; sleep 12; shot whats-new; tap 208 $((tab - 173))
}

# Dragged, the search suggestions have the keyboard close once, and a tap on the box has it back.
suggestions() {
  asked() { a dumpsys input_method | grep -oE 'SoftInputShowHide[A-Za-z]* ?#[0-9]+' | grep -oE '[0-9]+$' | sort -n | tail -1; }
  keyboard() { was=$(asked); "${@:2}"; sleep 2; echo "$1: asked $(($(asked) - was)) times, $(a dumpsys input_method | grep -m1 -oE 'mInputShown=[a-z]+')"; }
  a settings put secure show_ime_with_hard_keyboard 1; at 200 28; a input text love; sleep 5; shot suggestions
  { keyboard "dragged" a input swipe 540 1150 540 500 1500; keyboard "dragged again" a input swipe 540 1150 540 500 1500
    keyboard "the box tapped" at 200 28 1; keyboard "tapped again" at 200 28 1; keyboard "flung" a input swipe 540 1150 540 500 150; } | tee $OUT/keyboard.txt
  shot suggestions-dragged; at 150 240 8; shot suggestion-picked; a settings put secure show_ime_with_hard_keyboard 0
}

# Exports go to Download, next to a file of the same name that isn't Ferro's. Copies of picked files are gone after a start.
exports() {
  copy=cache/0f8fad5b-d9cb-469f-a165-70867728950e
  a "echo other > '/sdcard/Download/Ferro settings.json'; run-as $P sh -c 'mkdir -p $copy; echo > $copy/song.flac'"
  a am force-stop $P; a "run-as $P sh -c 'rm -f files/history*'"; open; sleep 12; bars; { echo "copies left: $(a "run-as $P ls cache" | grep -c 0f8fad5b)"; } | tee $OUT/exports.txt
  # Home's first playlist, where Song mix would be without the line above.
  at 100 288 8; shot playlist; tap 281 580; tap 190 486; tap 162 553; press OK; shot playlist-exported; tap 276 $((tab - 63)) 5; shot opened-folder; open; sleep 2
  tap 315 $tab; tap 150 110; a input text settings%sfile; sleep 2; back; tap 77 338; shot settings-export; press OK; shot settings-exported
  a "ls -l /sdcard/Download" | tee -a $OUT/exports.txt
}

# The phone's colours change with its wallpaper: Ferro stays open.
colours() {
  was=$(a pidof $P); a "settings put secure theme_customization_overlay_packages '{\"android.theme.customization.system_palette\":\"FF0000\",\"android.theme.customization.color_source\":\"preset\"}'"; sleep 8
  echo "the phone's colours changed: process $was, now $(a pidof $P)" | tee $OUT/colours.txt
}

# Built as an older version (the workflow's `version`): a strip on Home tells of the latest release until it's put away,
# and Settings keeps a dot. It asks GitHub once a day.
update() {
  open; bars; sleep 12; shot update-out; tap 110 $((bottom - 96)) 4; shot update-notes; back; shot update-seen; log | grep "update" > $OUT/update.txt
  a input keyevent 3; sleep 3; a am force-stop $P; a "run-as $P cat files/app.ron" | sed -E 's/"update_seen": *"[^"]*",?//' > seen.ron; put seen.ron app.ron
  open; sleep 12; shot update-again; tap 256 $((bottom - 96)) 8; shot update-download; a dumpsys window | grep mCurrentFocus >> $OUT/update.txt; back; open; sleep 2
  tap 315 $tab; a input swipe 540 1900 540 500 250; sleep 3; tap 150 $((bottom - 90)) 4; shot update-about; { echo "opened again:"; log | grep "update"; } >> $OUT/update.txt; cat $OUT/update.txt
}

start
parts=${2:-all}; [ "$parts" = all ] && parts="screens background leaving again settings refused frames light suggestions exports colours"
for part in $parts; do echo "== $part"; $part; done
log > $OUT/ferro.log
adb logcat -d -b main,system,crash,events | grep -E "ferro|aeri|AndroidRuntime|DEBUG  |Fatal|am_proc_died|am_kill|am_crash" | tail -400 > $OUT/logcat.txt
