#!/bin/bash
# Where the processor's time goes as a page is swiped: simpleperf, on the thread that draws.
. "$(dirname "$0")/common.sh"
adb root; sleep 3; adb wait-for-device; screen 540x1188 240; open; sleep 25; bars
record() {   # what to call it
  a "simpleperf record -p $(a pidof $P) -e cpu-clock -f 2000 --call-graph fp --duration 14 -o /data/local/tmp/perf.data" > /dev/null 2>&1 & sleep 2
  for _ in $(seq 11); do a input swipe 270 800 270 300 150; sleep 0.25; a input swipe 270 300 270 800 150; sleep 0.25; done; wait
  r() { a "simpleperf report -i /data/local/tmp/perf.data $*" 2>&1; }
  thread=$(r --sort tid | grep -E '^[ 0-9.]+%' | head -1 | awk '{print $2}')
  { echo "== $1, thread $thread"; r --sort tid | head -12; r --tids "$thread" --sort dso | head -16
    echo "-- by itself"; r --tids "$thread" --sort symbol | grep -E '^[ 0-9.]+%' | head -70
    echo "-- with what it calls"; r --tids "$thread" --children --sort symbol | grep -E '^[ 0-9.]+%' | head -260; } | cut -c1-230 > "$OUT/profile-$1.txt"
}
shot home; record home
at 200 28; a input text hindia; a input keyevent 66; sleep 10; shot results; record results
log > $OUT/ferro.log
