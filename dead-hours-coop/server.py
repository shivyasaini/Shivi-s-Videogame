#!/usr/bin/env python3
"""Dead Hours co-op server.

Serves the game from ./public and relays WebSocket messages between the
players in a room. Standard library only: run it with `python3 server.py`.
The first player in a room is the host and runs the zombie simulation;
this server just passes messages along.
"""
import asyncio
import base64
import hashlib
import hmac
import json
import mimetypes
import os
import re
import secrets
import socket
import struct
import time
from pathlib import Path
from urllib.parse import unquote

PORT = int(os.environ.get("PORT", "3000"))
BIND = os.environ.get("HOST", "0.0.0.0")
PUBLIC = (Path(__file__).parent / "public").resolve()
GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11"
MAX_PLAYERS = 4
MAX_FRAME = 1 << 20          # 1 MB per message is far more than the game sends
MAX_BACKLOG = 4 << 20        # drop a client that stops reading

# Secret skins. The codes live in secret_codes.json next to this file, which is never sent to browsers.
CODES_FILE = Path(__file__).parent / "secret_codes.json"
FREE_SKINS = {"blue", "orange", "green", "purple", "red", "camo"}
DEFAULT_CODES = {"GOLDRUSH": "gold", "NEONNIGHT": "neon", "IAMTHEHORDE": "horde", "MOLTENCORE": "lava", "GHOSTMODE": "ghost"}


def load_codes():
    data = {}
    if CODES_FILE.exists():
        try:
            data = json.loads(CODES_FILE.read_text())
        except ValueError:
            print("  secret_codes.json is not valid JSON, so no secret codes work until it is fixed.")
            data = {"codes": {}}
    changed = False
    if not isinstance(data.get("secret"), str) or len(data["secret"]) < 16:
        data["secret"] = secrets.token_hex(16)
        changed = True
    if not isinstance(data.get("codes"), dict):
        data["codes"] = dict(DEFAULT_CODES)
        changed = True
    if changed:
        try:
            CODES_FILE.write_text(json.dumps(data, indent=2) + "\n")
        except OSError:
            pass
    codes = {re.sub(r"\s", "", str(k)).upper(): str(v) for k, v in data["codes"].items()}
    return data["secret"].encode(), codes


SECRET, CODES = load_codes()
SECRET_SKINS = set(CODES.values())
unlock_tries = {}


def skin_token(skin):
    return hmac.new(SECRET, skin.encode(), hashlib.sha256).hexdigest()[:32]


def checked_skin(skin, token):
    skin = str(skin or "")
    if skin in FREE_SKINS:
        return skin
    if skin in SECRET_SKINS and isinstance(token, str) and hmac.compare_digest(token, skin_token(skin)):
        return skin
    return "blue"


def try_unlock(ip, body):
    now = time.time()
    recent = [t for t in unlock_tries.get(ip, []) if now - t < 60]
    if len(recent) >= 8:
        unlock_tries[ip] = recent
        return {"ok": False, "msg": "Too many tries. Wait a minute and try again."}
    recent.append(now)
    unlock_tries[ip] = recent
    try:
        code = json.loads(body or b"{}").get("code", "")
    except (ValueError, AttributeError):
        code = ""
    skin = CODES.get(re.sub(r"\s", "", str(code)).upper()[:40])
    if not skin:
        return {"ok": False, "msg": "That code does nothing."}
    log(f"Someone unlocked the {skin} skin")
    return {"ok": True, "skin": skin, "token": skin_token(skin)}

rooms = {}
next_id = 1


class Room:
    def __init__(self, code):
        self.code = code
        self.players = {}
        self.host = None


class Player:
    def __init__(self, writer):
        self.writer = writer
        self.id = 0
        self.name = ""
        self.room = None
        self.alive = True
        self.skin = "blue"

    def send_raw(self, data: bytes, op: int = 0x1):
        if not self.alive:
            return
        n = len(data)
        if n < 126:
            head = struct.pack("!BB", 0x80 | op, n)
        elif n < 65536:
            head = struct.pack("!BBH", 0x80 | op, 126, n)
        else:
            head = struct.pack("!BBQ", 0x80 | op, 127, n)
        try:
            self.writer.write(head + data)
            if self.writer.transport.get_write_buffer_size() > MAX_BACKLOG:
                self.alive = False
                self.writer.transport.abort()
        except Exception:
            self.alive = False

    def send(self, obj):
        self.send_raw(json.dumps(obj, separators=(",", ":")).encode())


def lan_urls():
    urls = []
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("10.255.255.255", 1))  # no packet is sent; this only picks the outgoing interface
        ip = s.getsockname()[0]
        s.close()
        if not ip.startswith("127."):
            urls.append(f"http://{ip}:{PORT}")
    except OSError:
        pass
    return urls


def broadcast(room, obj, exclude=None):
    data = json.dumps(obj, separators=(",", ":")).encode()
    for q in list(room.players.values()):
        if q is not exclude:
            q.send_raw(data)


def log(msg):
    print(time.strftime("%H:%M:%S"), msg, flush=True)


def on_message(p, raw):
    global next_id
    try:
        m = json.loads(raw)
    except ValueError:
        return
    if not isinstance(m, dict):
        return

    if p.room is None:
        if m.get("t") != "join":
            return
        code = re.sub(r"[^A-Z0-9]", "", str(m.get("room", "")).upper())[:6]
        name = re.sub(r"[\x00-\x1f<>]", "", str(m.get("name", "")))[:14].strip() or "Survivor"
        if not code:
            return p.send({"t": "error", "msg": "Enter a room code."})
        room = rooms.get(code)
        if m.get("create"):
            if room:
                return p.send({"t": "error", "msg": "That room code is taken. Press Create room again."})
            room = rooms[code] = Room(code)
        elif room is None:
            return p.send({"t": "error", "msg": f"There is no room {code}. Check the code with your friend."})
        if len(room.players) >= MAX_PLAYERS:
            return p.send({"t": "error", "msg": f"Room {code} is full. It holds {MAX_PLAYERS} players."})
        p.id, next_id = next_id, next_id + 1
        p.name = name
        p.skin = checked_skin(m.get("skin"), m.get("token"))
        p.room = room
        room.players[p.id] = p
        if room.host is None:
            room.host = p.id
        p.send({
            "t": "welcome", "id": p.id, "room": code, "host": room.host, "skin": p.skin,
            "players": [{"id": q.id, "name": q.name, "skin": q.skin} for q in room.players.values()],
        })
        broadcast(room, {"t": "peer-join", "id": p.id, "name": name, "skin": p.skin}, exclude=p)
        log(f"{name} joined room {code} ({len(room.players)} in room)")
        return

    # Relay everything else to the room, tagged with the sender.
    m["from"] = p.id
    out = json.dumps(m, separators=(",", ":")).encode()
    to = m.get("to")
    if to is not None:
        q = p.room.players.get(to)
        if q:
            q.send_raw(out)
    else:
        for q in list(p.room.players.values()):
            if q is not p:
                q.send_raw(out)


def leave(p):
    room = p.room
    if room is None or p.id not in room.players:
        return
    del room.players[p.id]
    log(f"{p.name} left room {room.code} ({len(room.players)} left)")
    if not room.players:
        rooms.pop(room.code, None)
        return
    broadcast(room, {"t": "peer-leave", "id": p.id})
    if room.host == p.id:
        room.host = next(iter(room.players))
        broadcast(room, {"t": "host", "id": room.host})


async def websocket(reader, writer, headers):
    key = headers.get("sec-websocket-key")
    if not key:
        writer.close()
        return
    accept = base64.b64encode(hashlib.sha1((key + GUID).encode()).digest()).decode()
    writer.write((
        "HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n"
        f"Sec-WebSocket-Accept: {accept}\r\n\r\n"
    ).encode())
    sock = writer.get_extra_info("socket")
    if sock is not None:
        try:
            sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
        except OSError:
            pass
    p = Player(writer)
    frags = []
    try:
        while p.alive:
            b0, b1 = await asyncio.wait_for(reader.readexactly(2), 75)
            fin, op, masked, n = b0 & 0x80, b0 & 0x0F, b1 & 0x80, b1 & 0x7F
            if n == 126:
                n = struct.unpack("!H", await reader.readexactly(2))[0]
            elif n == 127:
                n = struct.unpack("!Q", await reader.readexactly(8))[0]
            if n > MAX_FRAME or not masked:
                break
            mask = await reader.readexactly(4)
            data = await reader.readexactly(n)
            if n:
                key_stream = (mask * (n // 4 + 1))[:n]
                data = (int.from_bytes(data, "big") ^ int.from_bytes(key_stream, "big")).to_bytes(n, "big")
            if op == 0x8:
                p.send_raw(b"", 0x8)
                break
            if op == 0x9:
                p.send_raw(data, 0xA)
                continue
            if op in (0x0, 0x1):
                frags.append(data)
                if fin:
                    msg = b"".join(frags)
                    frags = []
                    on_message(p, msg)
    except (asyncio.IncompleteReadError, asyncio.TimeoutError, ConnectionError, OSError):
        pass
    finally:
        p.alive = False
        leave(p)
        try:
            writer.close()
        except Exception:
            pass


async def serve_http(writer, method, path):
    status, ctype, body = 200, "text/plain; charset=utf-8", b""
    if path == "/health":
        body = b"ok"
    elif path == "/info":
        ctype, body = "application/json", json.dumps({"lan": lan_urls()}).encode()
    else:
        rel = unquote(path).lstrip("/") or "index.html"
        f = (PUBLIC / rel).resolve()
        if not f.is_relative_to(PUBLIC) or not f.is_file():
            status, body = 404, b"Not found"
        else:
            body = f.read_bytes()
            ctype = mimetypes.guess_type(f.name)[0] or "application/octet-stream"
            if ctype.startswith("text/") or ctype.endswith("javascript"):
                ctype += "; charset=utf-8"
    await respond(writer, status, ctype, body, method)


async def respond(writer, status, ctype, body, method="GET"):
    reason = "OK" if status == 200 else "Not Found"
    head = (
        f"HTTP/1.1 {status} {reason}\r\nContent-Type: {ctype}\r\nContent-Length: {len(body)}\r\n"
        "Cache-Control: no-cache\r\nConnection: close\r\n\r\n"
    )
    writer.write(head.encode() + (b"" if method == "HEAD" else body))
    try:
        await writer.drain()
    finally:
        writer.close()


async def handle(reader, writer):
    try:
        head = await asyncio.wait_for(reader.readuntil(b"\r\n\r\n"), 10)
        lines = head.decode("latin-1").split("\r\n")
        method, target, _ = lines[0].split(" ", 2)
    except Exception:
        writer.close()
        return
    headers = {}
    for line in lines[1:]:
        if ":" in line:
            k, v = line.split(":", 1)
            headers[k.strip().lower()] = v.strip()
    path = target.split("?", 1)[0]
    if path == "/ws" and headers.get("upgrade", "").lower() == "websocket":
        await websocket(reader, writer, headers)
    elif method == "POST" and path == "/unlock":
        try:
            n = max(0, min(int(headers.get("content-length", "0") or 0), 2048))
            body = await asyncio.wait_for(reader.readexactly(n), 10) if n else b""
        except (ValueError, asyncio.IncompleteReadError, asyncio.TimeoutError):
            body = b""
        peer = writer.get_extra_info("peername")
        ip = peer[0] if peer else "?"
        if os.environ.get("RENDER"):   # behind Render's proxy the real address is in this header
            ip = headers.get("x-forwarded-for", "").split(",")[0].strip() or ip
        await respond(writer, 200, "application/json", json.dumps(try_unlock(ip, body)).encode(), method)
    else:
        await serve_http(writer, method, path)


async def pinger():
    # Keeps connections alive through home routers and hosting proxies.
    while True:
        await asyncio.sleep(20)
        for room in list(rooms.values()):
            for p in list(room.players.values()):
                p.send_raw(b"", 0x9)


async def main():
    server = await asyncio.start_server(handle, BIND, PORT)
    asyncio.create_task(pinger())
    print("\n  Dead Hours co-op server is running.\n")
    print(f"  On this computer:     http://localhost:{PORT}")
    for url in lan_urls():
        print(f"  Friends on your Wi-Fi: {url}")
    print("\n  Press Ctrl+C to stop.\n", flush=True)
    async with server:
        await server.serve_forever()


if __name__ == "__main__":
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        pass
