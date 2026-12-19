-- ServerPulse client: shows the status panel.
-- Created by BlckPhantom.
-- Nothing secret lives here; the server decides who gets what.

local panel_timer = nil

local function hide_panel()
    if panel_timer then
        clear_timer(panel_timer)
        panel_timer = nil
    end
    ui.hide("left")
end

net.on("serverpulse:panel", function(title, lines, seconds)
    local rows = {}
    rows[#rows + 1] = { spans = { { 0, title } } }
    rows[#rows + 1] = { spans = { { 0, string.rep("-", math.min(#title, 44)) } } }
    for _, line in ipairs(lines) do
        rows[#rows + 1] = { spans = { { 0, line } } }
        print("[serverpulse] " .. line)
    end
    rows[#rows + 1] = { spans = { { 0, "(/pulseclose to hide, F9 to copy)" } } }

    local widest = #title
    for _, line in ipairs(lines) do
        if #line > widest then widest = #line end
    end
    local columns = math.max(24, math.min(72, widest + 2))

    local ok = pcall(ui.show, "left", columns, rows)
    if not ok then
        ui.notify(title .. " - see F9 console", 6000)
        return
    end

    if panel_timer then clear_timer(panel_timer) end
    panel_timer = set_timeout((seconds or 20) * 1000, hide_panel)
end)

register_command("pulseclose", function()
    hide_panel()
end, { help = "Hide the ServerPulse panel" })
