#!/bin/bash
# Double-click this file to start the Dead Hours co-op server.
cd "$(dirname "$0")"
( sleep 1.5; open "http://localhost:3000" ) &
python3 server.py
