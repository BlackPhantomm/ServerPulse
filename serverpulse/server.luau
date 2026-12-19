-- ServerPulse server: live player count, peaks, announcements.
-- Created by BlckPhantom. Free to use and modify; please keep this credit.
-- Writes a status snapshot to store.json for the companion relay,
-- which posts it to Discord and/or Fluxer (scripts have no web access).
-- Player keys are never written to the snapshot.

local cfg = Config or {}

local peak_all = store.get("peak_all") or 0
local peak_day = store.get("peak_day") or 0
local peak_day_stamp = store.get("peak_day_stamp") or ""
local announcement = store.get("announcement") or ""
local announcement_seq = store.get("announcement_seq") or 0

local joins = 0
local leaves = 0
local started_now = now()

----------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------

local function epoch()
    if os and os.time then
        local ok, t = pcall(os.time)
        if ok and type(t) == "number" and t > 1000000000 then
            return math.floor(t)
        end
    end
    return nil
end

local function day_stamp()
    if os and os.date then
        local ok, s = pcall(os.date, "%Y-%m-%d")
        if ok and type(s) == "string" then return s end
    end
    return ""
end

local function fmt_dur(seconds)
    seconds = math.max(0, math.floor(seconds or 0))
    local d = math.floor(seconds / 86400)
    local h = math.floor((seconds % 86400) / 3600)
    local m = math.floor((seconds % 3600) / 60)
    if d > 0 then return d .. "d " .. h .. "h" end
    if h > 0 then return h .. "h " .. m .. "m" end
    if m > 0 then return m .. "m" end
    return seconds .. "s"
end

local function trim(s)
    return (string.gsub(s or "", "^%s*(.-)%s*$", "%1"))
end

local function reply(id, text)
    if id == 0 then
        print("[serverpulse] " .. text)
    else
        notice(id, text)
    end
end

local function panel(id, title, lines)
    if id == 0 then
        print("[serverpulse] " .. title)
        for _, line in ipairs(lines) do print("[serverpulse] " .. line) end
    else
        net.emit(id, "serverpulse:panel", title, lines, cfg.panel_seconds or 20)
    end
end

----------------------------------------------------------------------
-- Status snapshot
----------------------------------------------------------------------

local function current_status()
    local list = players() or {}
    local names = {}
    if cfg.include_names then
        for _, p in ipairs(list) do
            if p.name then names[#names + 1] = p.name end
        end
        table.sort(names)
    end
    return {
        server_name = cfg.server_name or "FasterMP Server",
        online = #list,
        peak_today = peak_day,
        peak_all = peak_all,
        joins = joins,
        leaves = leaves,
        uptime_s = math.floor(now() - started_now),
        updated = epoch(),
        announcement = announcement,
        announcement_seq = announcement_seq,
        players = names,
    }
end

local function snapshot()
    local today = day_stamp()
    if today ~= "" and today ~= peak_day_stamp then
        peak_day_stamp = today
        peak_day = 0
    end
    local online = #(players() or {})
    if online > peak_day then peak_day = online end
    if online > peak_all then peak_all = online end

    store.set("peak_all", peak_all)
    store.set("peak_day", peak_day)
    store.set("peak_day_stamp", peak_day_stamp)
    store.set("announcement", announcement)
    store.set("announcement_seq", announcement_seq)
    store.set("status", current_status())
end

snapshot()
set_interval((cfg.snapshot_seconds or 15) * 1000, snapshot)

on("player_joined", function(p)
    joins = joins + 1
    snapshot()
end)

on("player_left", function(p)
    leaves = leaves + 1
    snapshot()
end)

----------------------------------------------------------------------
-- Commands
----------------------------------------------------------------------

local function pulse_lines()
    local s = current_status()
    local lines = {
        "Players online: " .. s.online,
        "Peak today: " .. s.peak_today .. "  |  All-time peak: " .. s.peak_all,
        "Joins this session: " .. s.joins .. "  |  Leaves: " .. s.leaves,
        "Server uptime: " .. fmt_dur(s.uptime_s),
        "Status posts: " .. tostring(cfg.log_destination or "none"),
    }
    if announcement ~= "" then
        lines[#lines + 1] = "Announcement: " .. announcement
    end
    return lines
end

register_command("pulse", function(source)
    panel(source, cfg.server_name or "ServerPulse", pulse_lines())
end, {
    help = "Server status: players online, peaks, uptime",
    restricted = not cfg.public_pulse,
})

register_command("pulseannounce", function(source, args, raw)
    local text = trim(raw:gsub("^%S+%s*", ""))
    if text == "" then
        reply(source, "Usage: /pulseannounce <text>  (or /pulseannounce clear)")
        return
    end
    if string.lower(text) == "clear" then
        announcement = ""
        announcement_seq = announcement_seq + 1
        snapshot()
        reply(source, "Announcement cleared.")
        return
    end
    if #text > 300 then text = string.sub(text, 1, 300) end
    announcement = text
    announcement_seq = announcement_seq + 1
    snapshot()
    reply(source, "Announcement set. It will post to "
        .. tostring(cfg.log_destination or "none") .. " via the relay.")
end, {
    help = "Set the server announcement (posts via relay)",
    restricted = true,
    usage = "/pulseannounce <text|clear>",
})

register_command("pulsehelp", function(source)
    panel(source, "ServerPulse commands", {
        "/pulse - players online, peaks, uptime",
        "/pulseannounce <text> - set announcement (admin)",
        "/pulseannounce clear - clear announcement (admin)",
        "/pulseclose - hide this panel",
        "Status posts: " .. tostring(cfg.log_destination or "none"),
        "ServerPulse created by BlckPhantom",
    })
end, { help = "ServerPulse command list" })

----------------------------------------------------------------------
-- Exports for other resources
----------------------------------------------------------------------

provide("online_count", function()
    return #(players() or {})
end)

provide("status", function()
    return current_status()
end)

print("ServerPulse v1.0.0 by BlckPhantom ready: "
    .. #(players() or {}) .. " online, all-time peak " .. peak_all)
