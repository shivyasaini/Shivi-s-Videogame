#!/bin/sh
# Headless checks for Hook Hero using macOS JavaScriptCore. Usage: sh tests/run.sh [test names...]
cd "$(dirname "$0")/.." || exit 1
python3 -I tests/build.py >/dev/null || exit 1
JSC=/System/Library/Frameworks/JavaScriptCore.framework/Versions/A/Helpers/jsc
DIR="$(pwd)/tests"
fail=0
if [ $# -gt 0 ]; then names="$@"; else names="run title turbo portal zombie spidey super pend castle newstuff mp mp_none pets perks ghost powers kday storm storm2 storm3 sirshivya sirshivya2 mute xmas xmas2 sakura sakura2 gothic gothic2 pad master candy pirate worlds2 worlds3 worlds4"; fi
for t in $names; do
  out=$("$JSC" -e "var __dir='$DIR';" "$DIR/$t.js" 2>&1); code=$?
  last=$(printf '%s' "$out" | tail -1)
  if [ $code -ne 0 ] || printf '%s' "$out" | grep -q "Exception"; then fail=1; echo "FAIL $t"; printf '%s\n' "$out" | tail -4; else echo "ok   $t: $last"; fi
done
exit $fail
