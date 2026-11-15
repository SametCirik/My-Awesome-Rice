-- If LuaRocks is installed, make sure that packages installed through it are
-- found (e.g. lgi). If LuaRocks is not installed, do nothing.
pcall(require, "luarocks.loader")

-- Standard awesome library
local gears = require("gears")
local awful = require("awful")
require("awful.autofocus")

-- Widget and layout library
local wibox = require("wibox")

-- Theme handling library
local beautiful = require("beautiful")

-- Menüler
local power_menu = require("power_menu")
local battery_widget = require("battery_widget")
local wifi_widget = require("wifi_widget")

-- Ses
local volume_osd = require("volume_osd")
local volume_widget = require("volume_widget")

-- Masaüstü Widget Ögeleri
local desktop_music = require("desktop_music")
local desktop_info = require("desktop_info")
local desktop_sysmon = require("desktop_sysmon")
local desktop_calendar = require("desktop_calendar")
local desktop_clock = require("desktop_clock")
local desktop_matrix = require("desktop_matrix")
local desktop_gif = require("desktop_gif")

-- Notification library
local naughty = require("naughty")
local menubar = require("menubar")
local hotkeys_popup = require("awful.hotkeys_popup")
local shortcut_manager = require("shortcut_manager")

-- Enable hotkeys help widget for VIM and other apps
-- when client with a matching name is opened:
require("awful.hotkeys_popup.keys")

-- {{{ Error handling
-- Check if awesome encountered an error during startup and fell back to
-- another config (This code will only ever execute for the fallback config)
if awesome.startup_errors then
    naughty.notify({ preset = naughty.config.presets.critical,
                     title = "Oops, there were errors during startup!",
                     text = awesome.startup_errors })
end

-- Handle runtime errors after startup
do
    local in_error = false
    awesome.connect_signal("debug::error", function (err)
        -- Make sure we don't go into an endless error loop
        if in_error then return end
        in_error = true

        naughty.notify({ preset = naughty.config.presets.critical,
                         title = "Oops, an error happened!",
                         text = tostring(err) })
        in_error = false
    end)
end
-- }}}

-- {{{ Variable definitions
-- Themes define colours, icons, font and wallpapers.
beautiful.init(os.getenv("HOME") .. "/.config/awesome/theme.lua")

-- This is used later as the default terminal and editor to run.
terminal = "konsole"
editor = os.getenv("EDITOR") or "nano"
editor_cmd = terminal .. " -e " .. editor

-- Default modkey.
modkey = "Mod4"

-- Table of layouts to cover with awful.layout.inc, order matters.
awful.layout.layouts = {
    awful.layout.suit.tile,
    awful.layout.suit.tile.left,
    awful.layout.suit.tile.bottom,
    awful.layout.suit.tile.top,
    awful.layout.suit.fair,
    awful.layout.suit.fair.horizontal,
    awful.layout.suit.spiral,
    awful.layout.suit.spiral.dwindle,
    awful.layout.suit.max,
    awful.layout.suit.max.fullscreen,
    awful.layout.suit.magnifier,
    awful.layout.suit.corner.nw,
}
-- }}}

-- {{{ Menu
-- Create a launcher widget and a main menu
myawesomemenu = {
   { "hotkeys", function() hotkeys_popup.show_help(nil, awful.screen.focused()) end },
   { "manual", terminal .. " -e man awesome" },
   { "edit config", editor_cmd .. " " .. awesome.conffile },
   { "restart", awesome.restart },
   { "quit", function() awesome.quit() end },
}

mymainmenu = awful.menu({ items = { { "awesome", myawesomemenu, beautiful.awesome_icon },
                                    { "open terminal", terminal }
                                  }
                        })

mylauncher = awful.widget.launcher({ image = beautiful.awesome_icon,
                                     menu = mymainmenu })

-- Menubar configuration
menubar.utils.terminal = terminal
-- }}}

-- Keyboard map indicator and switcher
mykeyboardlayout = awful.widget.keyboardlayout()

-- {{{ Wibar
-- Create a textclock widget
mytextclock = wibox.widget.textclock()

-- ===================================================================
-- Katlanabilir Sistem Tepsisi (Collapsible Systray) Widget Yapısı
-- ===================================================================
local my_systray = wibox.widget.systray()
my_systray:set_base_size(16)

local systray_container = wibox.container.margin(my_systray, 4, 6, 4, 4)
systray_container.visible = false

local close_btn = wibox.widget {
    markup = '<span foreground="#FF5555" weight="bold"> X </span>',
    visible = false,
    widget = wibox.widget.textbox
}

local toggle_btn = wibox.widget {
    markup = '<span foreground="#bbbbbb" weight="bold"> &gt; </span>',
    widget = wibox.widget.textbox
}

local is_expanded = false
local has_alert = false

local function update_systray_ui()
    if is_expanded then
        systray_container.visible = true
        close_btn.visible = true
        toggle_btn.markup = '<span foreground="#bbbbbb" weight="bold"> &lt; </span>'
        has_alert = false
    else
        systray_container.visible = false
        close_btn.visible = false
        if has_alert then
            toggle_btn.markup = '<span foreground="#FF8800" weight="bold"> &gt; </span>'
        else
            toggle_btn.markup = '<span foreground="#bbbbbb" weight="bold"> &gt; </span>'
        end
    end
end

toggle_btn:buttons(gears.table.join(
    awful.button({ }, 1, function()
        is_expanded = not is_expanded
        update_systray_ui()
    end)
))

close_btn:buttons(gears.table.join(
    awful.button({ }, 1, function()
        is_expanded = false
        update_systray_ui()
    end)
))

awesome.connect_signal("systray::update", function()
    if not is_expanded then
        has_alert = true
        update_systray_ui()
    end
end)
-- ===================================================================

local taglist_buttons = gears.table.join(
                    awful.button({ }, 1, function(t) t:view_only() end),
                    awful.button({ modkey }, 1, function(t)
                                              if client.focus then
                                                  client.focus:move_to_tag(t)
                                              end
                                          end),
                    awful.button({ }, 3, awful.tag.viewtoggle),
                    awful.button({ modkey }, 3, function(t)
                                              if client.focus then
                                                  client.focus:toggle_tag(t)
                                              end
                                          end),
                    awful.button({ }, 4, function(t) awful.tag.viewnext(t.screen) end),
                    awful.button({ }, 5, function(t) awful.tag.viewprev(t.screen) end)
                )

local tasklist_buttons = gears.table.join(
                     awful.button({ }, 1, function (c)
                                              if c == client.focus then
                                                  c.minimized = true
                                              else
                                                  c:emit_signal(
                                                      "request::activate",
                                                      "tasklist",
                                                      {raise = true}
                                                  )
                                              end
                                          end),
                     awful.button({ }, 3, function()
                                              awful.menu.client_list({ theme = { width = 250 } })
                                          end),
                     awful.button({ }, 4, function ()
                                              awful.client.focus.byidx(1)
                                          end),
                     awful.button({ }, 5, function ()
                                              awful.client.focus.byidx(-1)
                                          end))

local function set_wallpaper(s)
    if beautiful.wallpaper then
        local wallpaper = beautiful.wallpaper
        if type(wallpaper) == "function" then
            wallpaper = wallpaper(s)
        end
        gears.wallpaper.maximized(wallpaper, s, true)
    end
end

screen.connect_signal("property::geometry", set_wallpaper)

awful.screen.connect_for_each_screen(function(s)
    set_wallpaper(s)

    awful.tag({ "1", "2", "3", "4", "5", "6", "7", "8", "9" }, s, awful.layout.layouts[1])

    s.mypromptbox = awful.widget.prompt()
    s.mylayoutbox = awful.widget.layoutbox(s)
    s.mylayoutbox:buttons(gears.table.join(
                           awful.button({ }, 1, function () awful.layout.inc( 1) end),
                           awful.button({ }, 3, function () awful.layout.inc(-1) end),
                           awful.button({ }, 4, function () awful.layout.inc( 1) end),
                           awful.button({ }, 5, function () awful.layout.inc(-1) end)))

    local layoutbox_widget = wibox.widget {
        {
            s.mylayoutbox,
            margins = 3,
            widget = wibox.container.margin
        },
        bg = "#222222",
        shape = function(cr, width, height)
            gears.shape.rounded_rect(cr, width, height, 4)
        end,
        widget = wibox.container.background
    }

    s.mytaglist = awful.widget.taglist {
        screen  = s,
        filter  = awful.widget.taglist.filter.all,
        buttons = taglist_buttons
    }

    s.mytasklist = awful.widget.tasklist {
        screen  = s,
        filter  = awful.widget.tasklist.filter.currenttags,
        buttons = tasklist_buttons,
        style   = {
            shape = function(cr, width, height)
                gears.shape.rounded_rect(cr, width, height, 6)
            end,
            shape_border_width = 1,
            shape_border_color = "#FF8800",
            bg_focus = "#FF8800",
            fg_focus = "#111111",
            bg_normal = "#222222",
            fg_normal = "#bbbbbb",
        },
        layout   = {
            spacing = 10,
            layout  = wibox.layout.flex.horizontal
        },
        widget_template = {
            {
                {
                    {
                        awful.widget.clienticon,
                        margins = 4,
                        widget  = wibox.container.margin
                    },
                    {
                        id     = 'text_role',
                        widget = wibox.widget.textbox,
                    },
                    layout = wibox.layout.fixed.horizontal,
                },
                left  = 12,
                right = 12,
                widget = wibox.container.margin
            },
            id     = 'background_role',
            widget = wibox.container.background,
        },
    }

    s.mydesktopmusic = desktop_music.create(s)
    s.mydesktopinfo = desktop_info.create(s)
    s.mydesktopsysmon = desktop_sysmon.create(s)
    s.mydesktopcalendar = desktop_calendar.create(s)
    s.mydesktopclock = desktop_clock.create(s)
    s.mydesktopmatrix = desktop_matrix.create(s)
    s.mydesktopgif = desktop_gif.create(s)

    local power_icon = wibox.widget {
        image = gears.color.recolor_image(os.getenv("HOME") .. "/.config/awesome/Awesome-Icons/Power.png", "#bbbbbb"),
        resize = true,
        forced_width = 22,
        forced_height = 22,
        widget = wibox.widget.imagebox
    }
    local power_widget = wibox.container.margin(power_icon, 5, 5, 1, 0)
    power_widget:buttons(gears.table.join(
        awful.button({ }, 1, function () power_menu.toggle() end)
    ))

    -- 1. SOL ADA
    s.myleftwibox = wibox({
        screen = s,
        x = s.geometry.x + 15,
        y = s.geometry.y + 10,
        width = s.geometry.width * 0.753,
        height = 26,
        ontop = true,
        visible = true,
        bg = beautiful.wibar_bg or "#111111",
        fg = beautiful.wibar_fg or "#bbbbbb",
        border_width = beautiful.wibar_border_width or 2,
        border_color = beautiful.wibar_border_color or "#FF8800",
        shape = beautiful.wibar_shape
    })

    s.myleftwibox:struts({ top = 40 })

    s.myleftwibox:setup {
        layout = wibox.layout.align.horizontal,
        {
            layout = wibox.layout.fixed.horizontal,
            mylauncher,
            s.mytaglist,
            s.mypromptbox,
        },
        s.mytasklist,
        {
            layout = wibox.layout.fixed.horizontal,
            systray_container,
            close_btn,
            toggle_btn,
            wibox.container.margin(mykeyboardlayout, 4, 4, 0, 0),
            wibox.container.margin(mytextclock, 4, 4, 0, 0),
        }
    }

    -- 2. SAĞ ADA
    s.myrightwibox = wibox({
        screen = s,
        x = s.geometry.x + s.geometry.width - 265,
        y = s.geometry.y + 10,
        width = 250,
        height = 26,
        ontop = true,
        visible = true,
        bg = beautiful.wibar_bg or "#111111",
        fg = beautiful.wibar_fg or "#bbbbbb",
        border_width = beautiful.wibar_border_width or 2,
        border_color = beautiful.wibar_border_color or "#FF8800",
        shape = beautiful.wibar_shape
    })

    s.myrightwibox:struts({ top = 40 })

    s.myrightwibox:setup {
        layout = wibox.layout.align.horizontal,
        nil,
        {
            layout = wibox.layout.fixed.horizontal,
            wibox.container.margin(wifi_widget.widget, 10, 10, 2, 0),
            wibox.container.margin(volume_widget.widget, 0, 10, 2, 0),
            wibox.container.margin(battery_widget.widget, 0, 10, 6, 0),
        },
        {
            layout = wibox.layout.fixed.horizontal,
            wibox.container.margin(layoutbox_widget, 0, 12, 2, 2),
            power_widget,
        }
    }
end)
-- }}}

-- {{{ Mouse bindings
root.buttons(gears.table.join(
    awful.button({ }, 3, function () mymainmenu:toggle() end),
    awful.button({ }, 4, awful.tag.viewnext),
    awful.button({ }, 5, awful.tag.viewprev)
))
-- }}}

-- {{{ Key bindings
local shortcuts_path = gears.filesystem.get_configuration_dir() .. "Awesome-JSONs/shortcuts.json"
globalkeys, clientkeys = shortcut_manager.load(shortcuts_path, {
    terminal = terminal,
    volume_osd = volume_osd,
    mymainmenu = mymainmenu,
    menubar = menubar,
})

root.keys(globalkeys)

clientbuttons = gears.table.join(
    awful.button({ }, 1, function (c)
        c:emit_signal("request::activate", "mouse_click", {raise = true})
    end),
    awful.button({ modkey }, 1, function (c)
        c:emit_signal("request::activate", "mouse_click", {raise = true})
        awful.mouse.client.move(c)
    end),
    awful.button({ modkey }, 3, function (c)
        c:emit_signal("request::activate", "mouse_click", {raise = true})
        awful.mouse.client.resize(c)
    end)
)
-- }}}

-- {{{ Rules
awful.rules.rules = {
    { rule = { },
      properties = { border_width = beautiful.border_width,
                     border_color = beautiful.border_normal,
                     focus = awful.client.focus.filter,
                     raise = true,
                     keys = clientkeys,
                     buttons = clientbuttons,
                     screen = awful.screen.preferred,
                     placement = awful.placement.no_overlap+awful.placement.no_offscreen
     }
    },

    { rule_any = {
        instance = {
          "DTA",
          "copyq",
          "pinentry",
        },
        class = {
          "Arandr",
          "Blueman-manager",
          "Gpick",
          "Kruler",
          "MessageWin",
          "Sxiv",
          "Tor Browser",
          "Wpa_gui",
          "veromix",
          "xtightvncviewer"},

        name = {
          "Event Tester",
        },
        role = {
          "AlarmWindow",
          "ConfigManager",
          "pop-up",
        }
      }, properties = { floating = true }},

    { rule_any = {type = { "normal", "dialog" }
      }, properties = { titlebars_enabled = false }
    },

    -- CAVA Terminal İllüzyonu Kuralı
    { rule = { class = "cava_desktop" },
      properties = {
          floating = true,
          titlebars_enabled = false,
          border_width = 0,
          below = true,
          skip_taskbar = true,
          focusable = false,
          placement = function(c)
              local s = awful.screen.focused()
              c:geometry({
                  x = s.geometry.x + 65,
                  y = s.geometry.y + 492,
                  width = 330,
                  height = 176
              })
          end
      }
    },

    -- SC-Avatar BongoCat Kuralı
    { rule = { name = "sc-avatar" },
      properties = {
          floating = true,           -- Tiling yapısından çıkar
          ontop = true,              -- Her zaman üstte tut
          sticky = true,             -- Bütün çalışma alanlarında (tag) görün
          border_width = 0,          -- Kenarlık olmasın
          titlebars_enabled = false, -- Başlık çubuğu olmasın
          skip_taskbar = true,       -- Görev çubuğunda (tasklist) görünmesin
          focusable = false          -- Tıklanınca aktif pencere odağını çalmasın
      }
    },
}
-- }}}

-- {{{ Signals
client.connect_signal("manage", function (c)
    if awesome.startup
      and not c.size_hints.user_position
      and not c.size_hints.program_position then
        awful.placement.no_offscreen(c)
    end
end)

client.connect_signal("request::titlebars", function(c)
    local buttons = gears.table.join(
        awful.button({ }, 1, function()
            c:emit_signal("request::activate", "titlebar", {raise = true})
            awful.mouse.client.move(c)
        end),
        awful.button({ }, 3, function()
            c:emit_signal("request::activate", "titlebar", {raise = true})
            awful.mouse.client.resize(c)
        end)
    )

    awful.titlebar(c) : setup {
        {
            awful.titlebar.widget.iconwidget(c),
            buttons = buttons,
            layout  = wibox.layout.fixed.horizontal
        },
        {
            {
                align  = "center",
                widget = awful.titlebar.widget.titlewidget(c)
            },
            buttons = buttons,
            layout  = wibox.layout.flex.horizontal
        },
        {
            awful.titlebar.widget.floatingbutton (c),
            awful.titlebar.widget.maximizedbutton(c),
            awful.titlebar.widget.stickybutton   (c),
            awful.titlebar.widget.ontopbutton    (c),
            awful.titlebar.widget.closebutton    (c),
            layout = wibox.layout.fixed.horizontal()
        },
        layout = wibox.layout.align.horizontal
    }
end)

client.connect_signal("mouse::enter", function(c)
    c:emit_signal("request::activate", "mouse_enter", {raise = false})
end)

client.connect_signal("focus", function(c) c.border_color = beautiful.border_focus end)
client.connect_signal("unfocus", function(c) c.border_color = beautiful.border_normal end)

client.connect_signal("property::fullscreen", function(c)
    if c.fullscreen then
        if c.screen.myleftwibox then c.screen.myleftwibox.visible = false end
        if c.screen.myrightwibox then c.screen.myrightwibox.visible = false end
    else
        if c.screen.myleftwibox then c.screen.myleftwibox.visible = true end
        if c.screen.myrightwibox then c.screen.myrightwibox.visible = true end
    end
end)
-- }}}

-- =========================================
-- AKILLI BAŞLANGIÇ (ZOMBİ KORUMALI AUTOSTART)
-- =========================================
awful.spawn.with_shell("pgrep -u $USER -x picom > /dev/null || picom -b")
awful.spawn.with_shell("pgrep -u $USER -x xautolock > /dev/null || xautolock -time 5 -locker 'betterlockscreen -l blur' -detectsleep &")
awful.spawn.with_shell("pgrep -u $USER -x cava > /dev/null || alacritty --class cava_desktop -e cava &")
awful.spawn.with_shell("udiskie -t &")
awful.spawn.with_shell("systemctl --user enable --now opentabletdriver.service")       -- OpenTabletDriver servisini açmak için
-- awful.spawn.with_shell("systemctl --user disable --now opentabletdriver.service")   -- OpenTabletDriver servisini kapatmak için
awful.spawn.with_shell("pgrep -u $USER -x fcitx5 > /dev/null || fcitx5 -d &")

-- AwesomeWM Lua Çöp Toplayıcısı (GC)
gears.timer {
    timeout = 30,
    autostart = true,
    callback = function()
        collectgarbage("collect")
    end
}

-- =========================================================
-- MASAÜSTÜ WIDGET KONTROLÜ (Dashboard Mantığı)
-- =========================================================
local function set_dashboard_state(s, active)
    if active then
        if s.mydesktopmusic then s.mydesktopmusic.visible = true end
        if s.mydesktopinfo then s.mydesktopinfo.visible = true end
        if s.mydesktopcalendar then s.mydesktopcalendar.visible = true end
        if s.mydesktopclock then s.mydesktopclock.visible = true end
        if s.mydesktopgif then s.mydesktopgif.visible = true end

        if s.mydesktopsysmon then s.mydesktopsysmon:emit_signal("sysmon::start") end
        if s.mydesktopmatrix then s.mydesktopmatrix:emit_signal("matrix::start", true) end
    else
        if s.mydesktopmusic then s.mydesktopmusic.visible = false end
        if s.mydesktopinfo then s.mydesktopinfo.visible = false end
        if s.mydesktopcalendar then s.mydesktopcalendar.visible = false end
        if s.mydesktopclock then s.mydesktopclock.visible = false end
        if s.mydesktopgif then s.mydesktopgif.visible = false end

        if s.mydesktopsysmon then s.mydesktopsysmon:emit_signal("sysmon::stop") end
        if s.mydesktopmatrix then s.mydesktopmatrix:emit_signal("matrix::stop") end
    end

    -- cava_desktop penceresini sadece Tag #1'de görünür tut
    for _, c in ipairs(client.get(s)) do
        if c.class == "cava_desktop" then
            c.hidden = not active
        end
    end
end

tag.connect_signal("property::selected", function(t)
    local is_tag_one = (t.screen.selected_tag and t.screen.selected_tag.name == "1")
    set_dashboard_state(t.screen, is_tag_one)
end)

awful.screen.connect_for_each_screen(function(s)
    local is_tag_one = (s.selected_tag and s.selected_tag.name == "1")
    set_dashboard_state(s, is_tag_one)
end)
