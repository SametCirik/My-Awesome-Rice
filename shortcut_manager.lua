-- AwesomeWM JSON keyboard shortcut loader
-- File: ~/.config/awesome/shortcut_manager.lua

local gears = require("gears")
local awful = require("awful")
local hotkeys_popup = require("awful.hotkeys_popup")

local M = {}
local ctx = {}

-- Minimal JSON decoder. It intentionally supports the subset needed by
-- shortcuts.json, while remaining dependency-free (no luarocks package).
local json = {}

function json.decode(text)
    local pos = 1
    local len = #text

    local function fail(message)
        error("shortcuts.json: " .. message .. " at character " .. pos)
    end

    local function skip_ws()
        while pos <= len do
            local c = text:sub(pos, pos)
            if c == " " or c == "\t" or c == "\r" or c == "\n" then
                pos = pos + 1
            else
                return
            end
        end
    end

    local parse_value

    local function parse_string()
        if text:sub(pos, pos) ~= '"' then fail("expected string") end
        pos = pos + 1
        local out = {}
        while pos <= len do
            local c = text:sub(pos, pos)
            if c == '"' then
                pos = pos + 1
                return table.concat(out)
            elseif c == "\\" then
                pos = pos + 1
                if pos > len then fail("unfinished escape") end
                local e = text:sub(pos, pos)
                local map = { ['"']='"', ['\\']='\\', ['/']='/', ['b']='\b', ['f']='\f', ['n']='\n', ['r']='\r', ['t']='\t' }
                if map[e] then
                    out[#out+1] = map[e]
                    pos = pos + 1
                elseif e == "u" then
                    -- Basic \uXXXX support. UTF-8 conversion is included for
                    -- BMP code points, which is sufficient for our config text.
                    local hex = text:sub(pos + 1, pos + 4)
                    if not hex:match("^%x%x%x%x$") then fail("invalid unicode escape") end
                    local cp = tonumber(hex, 16)
                    if cp < 0x80 then
                        out[#out+1] = string.char(cp)
                    elseif cp < 0x800 then
                        out[#out+1] = string.char(0xC0 + math.floor(cp / 0x40), 0x80 + cp % 0x40)
                    elseif cp < 0x10000 then
                        out[#out+1] = string.char(0xE0 + math.floor(cp / 0x1000), 0x80 + math.floor(cp / 0x40) % 0x40, 0x80 + cp % 0x40)
                    end
                    pos = pos + 5
                else
                    fail("invalid escape")
                end
            else
                out[#out+1] = c
                pos = pos + 1
            end
        end
        fail("unterminated string")
    end

    local function parse_number()
        local start = pos
        local chunk = text:sub(pos):match("^-?%d+%.?%d*[eE]?[+-]?%d*")
        if not chunk or chunk == "" then fail("invalid number") end
        pos = start + #chunk
        return tonumber(chunk)
    end

    local function parse_array()
        pos = pos + 1 -- [
        local arr = {}
        skip_ws()
        if text:sub(pos, pos) == "]" then pos = pos + 1 return arr end
        while true do
            arr[#arr + 1] = parse_value()
            skip_ws()
            local c = text:sub(pos, pos)
            if c == "]" then pos = pos + 1 return arr end
            if c ~= "," then fail("expected ',' or ']'") end
            pos = pos + 1
            skip_ws()
        end
    end

    local function parse_object()
        pos = pos + 1 -- {
        local obj = {}
        skip_ws()
        if text:sub(pos, pos) == "}" then pos = pos + 1 return obj end
        while true do
            if text:sub(pos, pos) ~= '"' then fail("expected object key") end
            local key = parse_string()
            skip_ws()
            if text:sub(pos, pos) ~= ":" then fail("expected ':'") end
            pos = pos + 1
            skip_ws()
            obj[key] = parse_value()
            skip_ws()
            local c = text:sub(pos, pos)
            if c == "}" then pos = pos + 1 return obj end
            if c ~= "," then fail("expected ',' or '}'") end
            pos = pos + 1
            skip_ws()
        end
    end

    function parse_value()
        skip_ws()
        local c = text:sub(pos, pos)
        if c == '"' then return parse_string() end
        if c == "{" then return parse_object() end
        if c == "[" then return parse_array() end
        if text:sub(pos, pos + 3) == "true" then pos = pos + 4 return true end
        if text:sub(pos, pos + 4) == "false" then pos = pos + 5 return false end
        if text:sub(pos, pos + 3) == "null" then pos = pos + 4 return nil end
        if c:match("[-%d]") then return parse_number() end
        fail("unexpected token")
    end

    local result = parse_value()
    skip_ws()
    if pos <= len then fail("unexpected trailing data") end
    return result
end

local function read_file(path)
    local f, err = io.open(path, "r")
    if not f then error("Could not open " .. path .. ": " .. tostring(err)) end
    local data = f:read("*a")
    f:close()
    return data
end

local function mods_for(entry)
    local mods = {}
    for _, mod in ipairs(entry.mods or {}) do
        mods[#mods + 1] = (mod == "Mod4") and modkey or mod
    end
    return mods
end

local function tag_action(entry, action)
    return function()
        local screen = awful.screen.focused()
        local tag = screen.tags[entry.tag]
        if not tag then return end

        if action == "tag_view" then
            tag:view_only()
        elseif action == "tag_toggle" then
            awful.tag.viewtoggle(tag)
        elseif action == "tag_move" then
            if client.focus then client.focus:move_to_tag(tag) end
        elseif action == "tag_toggle_client" then
            if client.focus then client.focus:toggle_tag(tag) end
        end
    end
end

local global_actions = {
    show_help = function() hotkeys_popup.show_help(nil, awful.screen.focused()) end,
    screenshot = function() awful.spawn("spectacle") end,
    brightness_down = function() awful.spawn("brightnessctl set 5%-") end,
    brightness_up = function() awful.spawn("brightnessctl set +5%") end,
    volume_up = function() ctx.volume_osd.change("2%+") end,
    volume_down = function() ctx.volume_osd.change("2%-") end,
    volume_mute = function() ctx.volume_osd.change("toggle") end,
    tag_prev = awful.tag.viewprev,
    tag_next = awful.tag.viewnext,
    tag_history = awful.tag.history.restore,
    focus_next = function() awful.client.focus.byidx(1) end,
    focus_prev = function() awful.client.focus.byidx(-1) end,
    main_menu = function() ctx.mymainmenu:show() end,
    swap_next = function() awful.client.swap.byidx(1) end,
    swap_prev = function() awful.client.swap.byidx(-1) end,
    screen_next = function() awful.screen.focus_relative(1) end,
    screen_prev = function() awful.screen.focus_relative(-1) end,
    urgent_jump = awful.client.urgent.jumpto,
    history_previous = function()
        awful.client.focus.history.previous()
        if client.focus then client.focus:raise() end
    end,
    terminal = function() awful.spawn(ctx.terminal) end,
    rofi = function() awful.spawn("rofi -show drun") end,
    sc_rofi = function() awful.spawn.with_shell("~/.config/awesome/sc-rofi/sc-rofi.sh") end,
    thunar = function() awful.spawn("thunar") end,
    yazi = function() awful.spawn("alacritty -e yazi") end,
    awesome_restart = awesome.restart,
    awesome_quit = awesome.quit,
    master_width_inc = function() awful.tag.incmwfact(0.05) end,
    master_width_dec = function() awful.tag.incmwfact(-0.05) end,
    master_count_inc = function() awful.tag.incnmaster(1, nil, true) end,
    master_count_dec = function() awful.tag.incnmaster(-1, nil, true) end,
    column_count_inc = function() awful.tag.incncol(1, nil, true) end,
    column_count_dec = function() awful.tag.incncol(-1, nil, true) end,
    layout_next = function() awful.layout.inc(1) end,
    layout_prev = function() awful.layout.inc(-1) end,
    restore_minimized = function()
        local c = awful.client.restore()
        if c then c:emit_signal("request::activate", "key.unminimize", { raise = true }) end
    end,
    run_prompt = function() awful.screen.focused().mypromptbox:run() end,
    lua_prompt = function()
        awful.prompt.run {
            prompt = "Run Lua code: ",
            textbox = awful.screen.focused().mypromptbox.widget,
            exe_callback = awful.util.eval,
            history_path = awful.util.get_cache_dir() .. "/history_eval"
        }
    end,
    menubar = function() ctx.menubar.show() end,
    fcitx5_toggle = function() awful.spawn("fcitx5-remote -t") end,
    tag_view = function(entry) return tag_action(entry, "tag_view") end,
    tag_toggle = function(entry) return tag_action(entry, "tag_toggle") end,
    tag_move = function(entry) return tag_action(entry, "tag_move") end,
    tag_toggle_client = function(entry) return tag_action(entry, "tag_toggle_client") end,
}

action_handlers = global_actions -- kept global for debugging in Awesome's Lua console

local client_actions = {
    client_fullscreen = function(c) c.fullscreen = not c.fullscreen; c:raise() end,
    client_close = function(c) c:kill() end,
    client_floating = awful.client.floating.toggle,
    client_master = function(c) c:swap(awful.client.getmaster()) end,
    client_screen = function(c) c:move_to_screen() end,
    client_ontop = function(c) c.ontop = not c.ontop end,
    client_minimize = function(c) c.minimized = true end,
    client_maximize = function(c) c.maximized = not c.maximized; c:raise() end,
    client_maximize_vertical = function(c) c.maximized_vertical = not c.maximized_vertical; c:raise() end,
    client_maximize_horizontal = function(c) c.maximized_horizontal = not c.maximized_horizontal; c:raise() end,
}

function M.load(path, new_ctx)
    ctx = new_ctx or {}
    local text = read_file(path)
    local config = json.decode(text)
    assert(type(config) == "table", "shortcuts.json root must be an object")
    assert(type(config.shortcuts) == "table", "shortcuts.json must contain a 'shortcuts' array")

    local globalkeys = gears.table.join()
    local clientkeys = gears.table.join()
    local seen = {}

    for index, entry in ipairs(config.shortcuts) do
        assert(type(entry) == "table", "shortcut #" .. index .. " must be an object")
        assert(entry.scope == "global" or entry.scope == "client", "invalid scope for shortcut #" .. index)
        assert(type(entry.key) == "string" and entry.key ~= "", "missing key for shortcut #" .. index)
        assert(type(entry.action) == "string" and entry.action ~= "", "missing action for shortcut #" .. index)

        local mods = mods_for(entry)
        local action = (entry.scope == "client" and client_actions[entry.action]) or global_actions[entry.action]
        if entry.scope == "global" and (not action) and global_actions[entry.action] then action = global_actions[entry.action] end
        assert(action, "unknown action '" .. entry.action .. "' in shortcut #" .. index)

        local callback
        if entry.scope == "global" and (entry.action == "tag_view" or entry.action == "tag_toggle" or entry.action == "tag_move" or entry.action == "tag_toggle_client") then
            callback = action(entry)
        else
            callback = action
        end

        local meta = {
            description = entry.description or entry.action,
            group = entry.group or "custom",
        }

        local signature = table.concat(mods, "+") .. "|" .. entry.key
        local duplicate_scope = entry.scope
        if seen[duplicate_scope .. "|" .. signature] then
            io.stderr:write("Warning: duplicate shortcut: " .. duplicate_scope .. " " .. signature .. "\n")
        end
        seen[duplicate_scope .. "|" .. signature] = true

        if entry.scope == "global" then
            globalkeys = gears.table.join(globalkeys, awful.key(mods, entry.key, callback, meta))
        else
            clientkeys = gears.table.join(clientkeys, awful.key(mods, entry.key, callback, meta))
        end
    end

    return globalkeys, clientkeys
end

return M
