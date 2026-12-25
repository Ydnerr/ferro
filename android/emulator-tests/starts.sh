#!/bin/bash
# Does Ferro always open? 14 starts, then 16 as the screen has just changed its size, then the
# phone's colours, font and dark mode change with it open: that has to be the same process.
. "$(dirname "$0")/common.sh"
state() { echo "$1: process $(a pidof $P) $(a dumpsys activity activities | grep -m1 -o 'topResumedActivity=.*' | cut -c1-110)"; }
a input keyevent 3; sleep 20; adb logcat -c; adb logcat -G 16M
{ for i in $(seq 14); do
    [ $((i % 3)) = 0 ] && a wm density $((420 + i * 4)); a am force-stop $P; open > /dev/null; sleep 7; state "start $i"
  done
  for i in $(seq 16); do
    screen 540x1188 240; sleep 4; screen 1080x2376 480; a am force-stop $P; [ $((i % 2)) = 0 ] && sleep 1
    open > /dev/null; sleep 7; state "new size $i"; [ -n "$(a pidof $P)" ] || log | cut -c1-300 | tail -40 | tee -a $OUT/failed.txt
  done
  for c in FF0000 00C853; do
    a "settings put secure theme_customization_overlay_packages '{\"android.theme.customization.system_palette\":\"$c\",\"android.theme.customization.accent_color\":\"$c\",\"android.theme.customization.color_source\":\"preset\"}'"
    sleep 8; state "colours $c"
  done
  a settings put secure font_weight_adjustment 300; sleep 6; state "bold font"
  a cmd uimode night yes; sleep 5; state "dark mode"; a settings put system font_scale 1.15; sleep 5; state "larger font"; } | tee $OUT/starts.txt
shot last
adb logcat -d -b main,system,crash,events | grep -E "[Ff]erro|aeri|AndroidRuntime|DEBUG  |Fatal|wm_relaunch|wm_destroy|am_proc_died|am_kill|am_crash|Zygote|EGL" | cut -c1-260 | tail -1500 > $OUT/logcat.txt
