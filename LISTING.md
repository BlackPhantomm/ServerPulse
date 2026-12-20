# ServerPulse — listing copy

## GitHub repo description (short)

Live player count, peaks, uptime and announcements for FasterMP servers, posted to Discord and/or Fluxer. Free, MIT, by BlckPhantom.

## Fluxer tester post

```
# ServerPulse — live server status for Discord/Fluxer, looking for testers
**Created by BlckPhantom**

Hey all. I built **ServerPulse** for FasterMP and I'm looking for a couple of server owners to test it before I make it public for free.

Your community shouldn't have to launch the game to know if anyone's on. ServerPulse posts your live status straight to your Discord, your Fluxer, or both:

```
## 📊 Server status
**Leonida Nights RP**
🟢 42 players online · Peak today 87 · All-time peak 112
Uptime 6h 14m · Joins this session 203
Online: Mia, Dre, Zach, +39 more
📣 Event tonight 8 PM Eastern — car meet at the airport
```

**It posts when:**
- 🟢 your server comes online / 🔴 goes offline for a restart or update
- 📣 an admin sets an announcement with `/pulseannounce`
- 🔥 you hit a new daily peak
- 📊 on an interval you pick (default 30 min)

**In game:** `/pulse` shows players online, peaks, and uptime. Player names in posts can be turned off, counts only. Player keys are never posted.

**Install:** drop the `serverpulse` folder in `resources/`, `refresh`, `start serverpulse`, then run the small relay next to your server with your webhook URL. FasterMP scripts can't reach the web, so the relay does the posting — Discord and Fluxer both work.

**Honest status:** v1.0.0, tested against a simulated FasterMP API and a local webhook capture, and run on a real FasterMP build 197 server. I don't have a PC to live-test it myself. If anything errors, screenshot the console or F9 and I'll fix all the errors fast.

Once it's proven live, it goes public free under MIT. Testers get it first and get credited in the README. Reply here or DM me.
```

Runner note: works with FasterMP no matter which runner players use (Vodka, LarpCity, etc.) — the script does not depend on the runner. Created by BlckPhantom.
