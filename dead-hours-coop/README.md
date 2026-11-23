# Dead Hours Co-op

A 3D zombie shooter for up to 4 players in the same city, fighting the same waves.

## Play with a friend on the same Wi-Fi

1. Double-click **Start Dead Hours.command**. A Terminal window opens and the game opens in your browser.
   If macOS asks whether Python may accept incoming connections, click **Allow**.
2. Type your name and click **Create room**. You get a 4-letter room code and an address like `http://192.168.4.53:3000`.
3. Your friend opens that address on their computer, types the code and clicks **Join**.
4. Click **Start game**. Your friend clicks **Jump in**.

Keep the Terminal window open while you play. Closing it stops the server.

You can also start the server yourself:

    python3 server.py

## Play with a friend somewhere else

Their computer can't reach yours over the internet, so put the game on a free host instead:

1. Make a free account at github.com and create a new repository.
2. Upload everything in this folder to it, keeping the `public` folder.
3. Make a free account at render.com, choose **New > Blueprint**, and pick your repository.
   Render reads `render.yaml` and gives you an address like `https://dead-hours.onrender.com`.
4. You and your friend both open that address. One of you creates a room, the other joins with the code.

The free Render plan sleeps when nobody is playing, so the first visit can take about a minute to load.

## How co-op works

- The player who creates the room is the host. Their computer runs the zombies and sends their positions to everyone about 20 times a second.
- If the host leaves, the next player takes over and the game keeps going.
- Keep the host's game tab in front. Browsers slow down background tabs, which freezes the zombies for everyone.
- When your health hits zero you go down instead of dying. A teammate revives you by holding **E** next to you for 3 seconds.
  Clearing a wave also gets everyone back up. The game ends when the whole squad is down.
- Waves get bigger with more players. Kills, score and pickups are shared.

## Safe spots

- **Safe rooms.** Two concrete rooms with a glowing green doorway and a SAFE ROOM sign. Zombies cannot cross the doorway and cannot hurt you inside. You heal fast in there, and you can shoot out through the door.
- **Lookouts.** Three shipping containers with two wooden crates stacked beside them as steps. Jump onto the crates, then onto the roof. Zombies cannot climb, so they crowd around the bottom. Look for the orange beacon on the railing.
- You can also jump onto small crates around the city, but those are low enough for zombies to reach you.

## Skins and secret codes

Pick a skin on the start screen. Six skins are free for everyone. Five more show as `?` until someone types the right code into **Got a secret code?**

The codes live in `secret_codes.json` next to `server.py`. That file is never sent to anyone's browser, and the server checks every secret skin, so a friend can't unlock one by poking at the page.

To change or add codes, edit `secret_codes.json` and restart the server. Don't change the `secret` line: that would lock everyone out of skins they already unlocked.

If you put the game on GitHub for Render, make the repository **private**, or anyone could read the codes there.

## Controls

| Key | Action |
| --- | --- |
| W A S D | Move |
| Mouse | Look, left click fires |
| Shift | Sprint |
| Space | Jump |
| R | Reload |
| 1 2 3 or scroll wheel | Pistol, rifle, shotgun |
| F | Flashlight |
| E (hold) | Revive a teammate |
| Esc | Pause |

## Files

- `server.py` serves the game, relays messages between players and checks secret codes. It uses only Python's standard library.
- `secret_codes.json` holds your secret codes. Keep it to yourself.
- `public/index.html` is the whole game: Three.js graphics, procedural sound and the networking code.
