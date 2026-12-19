-- ServerPulse configuration. Edit, then `restart serverpulse` in the server console.
-- Created by BlckPhantom.
Config = {
    -- Your server's display name, shown in game and in status posts.
    server_name = "My FasterMP Server",

    -- Where status posts go: "none", "discord", "fluxer", or "both".
    -- FasterMP scripts have no web access, so posting is done by the
    -- companion relay in the relay/ folder, running on the server
    -- host. Set the same destination + webhook URL(s) in
    -- relay/relay.json. This setting is what players/staff see in game.
    log_destination = "none",

    -- Let regular players use /pulse. Set false for admin-only.
    public_pulse = true,

    -- Include online player names in the status snapshot the relay
    -- posts. Set false to post counts only.
    include_names = true,

    -- How often the status snapshot is written for the relay, seconds.
    snapshot_seconds = 15,

    -- How long the /pulse panel stays on screen.
    panel_seconds = 20,
}
