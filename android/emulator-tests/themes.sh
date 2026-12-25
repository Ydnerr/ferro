#!/bin/bash
# Each theme's picture, for Settings › Themes: one song, with a cover, a title and lyrics made for it.
. "$(dirname "$0")/common.sh"
echo "{$(song 0 Mercusuar Ferro 60 60)}" > downloads.json; put downloads.json downloads.json
python3 - <<'PY'
import gzip, json
lines = ["Turn it up a little more", "Every word lights up right on the beat", "Sing it loud or sing it wrong", "Nobody here is keeping score",
         "Play it again before we go", "The sea is glowing, the night is slow", "Stay until the chorus ends"]
at = [0, 4500, 18000, 24000, 30000, 36000, 42000, 50000]
def line(n, text):
    words, length = text.split(), at[n + 1] - at[n] - 500
    parts = [dict(start=at[n] + (i + 1) // 2 * (length // len(words)), dur=0 if i % 2 else length // len(words), text=" " if i % 2 else words[i // 2], bg=False) for i in range(2 * len(words) - 1)]
    return dict(start=at[n], dur=length, text=text, parts=parts, agent=None, instrumental=False, translations=[], romanization=None, timed_roman=[])
lyrics = dict(lines=[line(n, t) for n, t in enumerate(lines)], sync="Word", provider="UnisonRich", language=None, songwriters=[], unison=None)
gzip.open("lyrics.json.gz", "wt").write(json.dumps(dict(version=1, video_id="test0000000", set=dict(sources=[lyrics]))))
PY
put lyrics.json.gz lyrics_custom/test0000000.json.gz; open; sleep 20; bars
tap 225 $tab 4; at 154 231 4; at 50 286 1; a cmd media_session dispatch pause; sleep 2; shot song
sleep 40; a am force-stop $P; a "run-as $P cat files/app.ron" > app.ron
# 960 points wide: the cover and the lyrics side by side. The phone's bars are cut off after, which leaves 1440x900.
screen 1440x1028 240; sleep 3
for t in aeri classic $(ls "$HERE/../themes/presets" | sed 's/\.json$//'); do
  a am force-stop $P; sed -E "s/(\"theme\": *)\"[^\"]*\"/\1\"$t\"/; s/(\"np_art\": *)\"1\"/\1\"0\"/" app.ron > one.ron; grep -q "\"$t\"" one.ron || echo "$t isn't set"
  put one.ron app.ron; open > /dev/null; sleep 6; a input keyevent 62; sleep 1; a input keyevent 42; sleep 7; adb exec-out screencap -p > "$OUT/theme-$t.png"
done 2>&1 | tee $OUT/themes.txt
log > $OUT/ferro.log
