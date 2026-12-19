#!/usr/bin/env python3
"""ServerPulse relay — live server status for Discord and/or Fluxer.

FasterMP scripts have no web access, so the in-game resource writes
a status snapshot to store.json and this companion, running on the
same machine as the server, posts it to the webhook(s) you choose
in relay.json: Discord, Fluxer, or both. Fluxer webhooks accept
the same payload format as Discord.

Posts happen when:
  - the server comes online / goes offline (snapshot goes stale)
  - an admin sets an announcement with /pulseannounce
  - a new daily peak is hit (optional)
  - on a regular interval (configurable, default 30 minutes)

Created by BlckPhantom. MIT licensed, same as ServerPulse.

Setup:
  1. Copy relay.example.json to relay.json and fill it in.
  2. python3 serverpulse-relay.py
"""

import json
import os
import sys
import time
import urllib.request
import urllib.error
from datetime import datetime

HERE = os.path.dirname(os.path.abspath(__file__))
CONFIG_PATH = os.path.join(HERE, "relay.json")
STATE_PATH = os.path.join(HERE, "relay-state.json")


def load_json(path, default):
    try:
        with open(path, "r", encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return default


def save_json(path, data):
    tmp = path + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(data, f)
    os.replace(tmp, path)


def fmt_dur(seconds):
    seconds = max(0, int(seconds or 0))
    d, rem = divmod(seconds, 86400)
    h, rem = divmod(rem, 3600)
    m = rem // 60
    if d:
        return f"{d}d {h}h"
    if h:
        return f"{h}h {m}m"
    if m:
        return f"{m}m"
    return f"{seconds}s"


def status_message(s, headline):
    lines = [
        f"## {headline}",
        f"**{s.get('server_name') or 'FasterMP Server'}**",
        f"🟢 **{s.get('online', 0)} players online** · "
        f"Peak today {s.get('peak_today', 0)} · All-time peak {s.get('peak_all', 0)}",
        f"Uptime {fmt_dur(s.get('uptime_s'))} · "
        f"Joins this session {s.get('joins', 0)}",
    ]
    names = s.get("players") or []
    if names:
        shown = ", ".join(names[:30])
        if len(names) > 30:
            shown += f", +{len(names) - 30} more"
        lines.append(f"Online: {shown}")
    if s.get("announcement"):
        lines.append(f"📣 {s['announcement']}")
    lines.append(f"-# ServerPulse by BlckPhantom · {datetime.now().strftime('%m/%d %H:%M')}")
    return "\n".join(lines)


def post_webhook(url, content, username):
    payload = json.dumps({"content": content, "username": username}).encode("utf-8")
    req = urllib.request.Request(
        url,
        data=payload,
        headers={"Content-Type": "application/json", "User-Agent": "serverpulse-relay/1.0"},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=15) as resp:
        return resp.status


def send_all(targets, content, username):
    ok = True
    for name, url in targets:
        try:
            post_webhook(url, content, username)
        except (urllib.error.URLError, OSError) as err:
            print(f"[serverpulse-relay] {name} webhook failed: {err}", file=sys.stderr)
            ok = False
    return ok


def main():
    cfg = load_json(CONFIG_PATH, None)
    if cfg is None:
        print("Missing relay.json — copy relay.example.json and fill it in.", file=sys.stderr)
        return 1

    destination = str(cfg.get("destination", "none")).lower()
    targets = []
    if destination in ("discord", "both") and cfg.get("discord_webhook"):
        targets.append(("Discord", cfg["discord_webhook"]))
    if destination in ("fluxer", "both") and cfg.get("fluxer_webhook"):
        targets.append(("Fluxer", cfg["fluxer_webhook"]))
    if not targets:
        print(
            "No destination configured. Set destination to discord, fluxer, or both "
            "and fill in the matching webhook URL in relay.json.",
            file=sys.stderr,
        )
        return 1

    store_path = cfg.get("store_path") or os.path.join(
        HERE, "..", "serverpulse", "store.json"
    )
    poll = max(2, int(cfg.get("poll_seconds", 10)))
    interval = max(60, int(cfg.get("post_interval_minutes", 30)) * 60)
    offline_after = max(30, int(cfg.get("offline_after_seconds", 120)))
    peak_alerts = cfg.get("peak_alerts", True)
    username = cfg.get("username") or "ServerPulse"

    state = load_json(STATE_PATH, {})
    was_online = state.get("was_online")
    last_post = state.get("last_post", 0)
    last_ann_seq = state.get("last_ann_seq")
    last_peak = state.get("last_peak", 0)

    print(
        f"[serverpulse-relay] watching {store_path}, posting to "
        + ", ".join(name for name, _ in targets)
    )

    while True:
        store = load_json(store_path, None)
        status = store.get("status") if isinstance(store, dict) else None
        now = time.time()

        fresh = False
        if isinstance(status, dict):
            updated = status.get("updated")
            if updated:
                fresh = (now - updated) <= offline_after
            else:
                # No server clock: fall back to file modification time.
                try:
                    fresh = (now - os.path.getmtime(store_path)) <= offline_after
                except OSError:
                    fresh = False

        if fresh and isinstance(status, dict):
            headline = None
            if was_online is False:
                headline = "🟢 Server is back online"
            elif was_online is None:
                headline = "🟢 Server online"
            elif (status.get("announcement_seq") or 0) != (last_ann_seq or 0) \
                    and last_ann_seq is not None:
                headline = "📣 Announcement"
            elif peak_alerts and (status.get("peak_today") or 0) > last_peak \
                    and last_peak > 0:
                headline = f"🔥 New peak today: {status.get('peak_today')} players"
            elif now - last_post >= interval:
                headline = "📊 Server status"

            if headline and send_all(targets, status_message(status, headline), username):
                last_post = now
                print(f"[serverpulse-relay] posted: {headline}")

            was_online = True
            last_ann_seq = status.get("announcement_seq") or 0
            last_peak = max(last_peak, status.get("peak_today") or 0)
        else:
            if was_online:
                name = (status or {}).get("server_name") or "FasterMP Server"
                msg = (
                    f"## 🔴 Server offline\n**{name}**\n"
                    "The server stopped reporting status. It may be restarting "
                    "for an update.\n"
                    f"-# ServerPulse by BlckPhantom · {datetime.now().strftime('%m/%d %H:%M')}"
                )
                if send_all(targets, msg, username):
                    print("[serverpulse-relay] posted: server offline")
                last_peak = 0
            was_online = False

        save_json(STATE_PATH, {
            "was_online": was_online,
            "last_post": last_post,
            "last_ann_seq": last_ann_seq,
            "last_peak": last_peak,
        })
        time.sleep(poll)


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        print("\n[serverpulse-relay] stopped")
