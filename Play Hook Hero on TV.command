#!/bin/sh
# Double-click to play Hook Hero on a TV: starts a tiny local server and opens the game in TV mode.
# Plug the TV in over HDMI first, drag the browser window onto it, then click once (or press F) for full screen.
cd "$(dirname "$0")" || exit 1
PORT=8790
python3 -m http.server "$PORT" >/dev/null 2>&1 &
SERVER=$!
trap 'kill "$SERVER" 2>/dev/null' EXIT INT TERM
sleep 1
open "http://localhost:$PORT/hook-hero.html?tv=1"
echo "Hook Hero is running at http://localhost:$PORT/hook-hero.html?tv=1"
echo "Leave this window open while you play. Close it to stop the game server."
wait "$SERVER"
