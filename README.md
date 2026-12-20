# ServerPulse

**Live server status for your Discord or Fluxer.**
Created by **BlckPhantom** · Free (MIT) · For FasterMP servers

Your community shouldn't have to launch the game to know if anyone's
on. ServerPulse posts your live player count, daily and all-time
peaks, uptime, and announcements straight to your Discord, your
Fluxer, or both — and tells everyone when the server goes down for
an update and when it's back.

## What the posts look like

```
## 📊 Server status
**Leonida Nights RP**
🟢 42 players online · Peak today 87 · All-time peak 112
Uptime 6h 14m · Joins this session 203
Online: Mia, Dre, TroubleTom, Zach, +38 more
📣 Event tonight 8 PM Eastern — car meet at the airport
-# ServerPulse by BlckPhantom · 12/18 19:42
```

Posts go out when:

- 🟢 the server comes online / 🔴 goes offline (restart, update, crash)
- 📣 an admin sets an announcement with `/pulseannounce`
- 🔥 a new daily peak is hit
- 📊 on a regular interval you choose (default every 30 minutes)

## In game

| Command | What it does |
| --- | --- |
| `/pulse` | Players online, peaks, uptime, announcement |
| `/pulseannounce <text>` | Set the announcement (admin, posts via relay) |
| `/pulseannounce clear` | Clear the announcement (admin) |
| `/pulsehelp` | Command list |
| `/pulseclose` | Hide the panel |

## Install

1. Copy the `serverpulse` folder into your server's `resources/`.
2. In the server console: `refresh`, then `start serverpulse`.
3. Set your server name and destination in
   `serverpulse/config.luau`, then `restart serverpulse`.

## Discord / Fluxer posting (relay)

FasterMP scripts have no web access, so posting is done by a tiny
companion relay running on the same machine as your server. It
watches the status snapshot and posts to the webhook(s) you choose:
Discord, Fluxer, or both. Fluxer accepts the same webhook format
as Discord.

1. Copy `relay/relay.example.json` to `relay/relay.json`.
2. Set `destination` to `"discord"`, `"fluxer"`, or `"both"` and
   paste your webhook URL(s) — create webhooks in your channel
   settings on Discord/Fluxer.
3. Run it: `python3 relay/serverpulse-relay.py`
   Keep it running as a service or scheduled task.

Tune in `relay.json`: post interval, offline detection time, peak
alerts on/off, bot name. Webhook URLs are secrets — `relay.json`
is already in `.gitignore`; never commit or share it.

## Config

`serverpulse/config.luau`: server name, destination shown in game,
public `/pulse` on/off, include player names in posts on/off,
snapshot rate, panel time.

Player keys are never written to the status snapshot or posted.
Names only, and only if you leave `include_names` on.

## Exports for other resources

```lua
call("serverpulse", "online_count")  --> 42
call("serverpulse", "status")        --> full status table
```

## Testing status

v1.0.0. Syntax- and logic-tested against a simulated FasterMP API
and a local webhook capture. Checked on a real FasterMP build 197
server: loads, every command, peaks and joins with test bots,
restart and saving all work, and the relay posted the live status.
Looking for the first live-server testers. If anything errors,
screenshot the server console or F9 with the command you ran and it
will get fixed fast.

## Runner notes

ServerPulse runs on FasterMP, and FasterMP is what players join your server
with. The runner a player uses to run the game on PC (Vodka, LarpCity,
or another one) sits under the game, not under this script, so this
script does not depend on it and needs no runner-specific setup.
This script is server-side with a simple text panel in game, so the runner does not change anything.
If something looks off for players on one runner but fine on another,
tell me which runner and version and what they saw, and I will look
into it.

Created by BlckPhantom

## License

MIT. Free to use, modify, and share for your server. Please keep
the BlckPhantom credit.

## Safety

Only download FasterMP from its own site and docs. Anyone selling
SixM access, keys, or a "GTA 6 PC" download is running a scam, and
fake GTA 6 downloads have carried password-stealing malware.
