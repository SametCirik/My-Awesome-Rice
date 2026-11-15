-- ============================================================
-- desktop_clock.lua
-- Bağımsız dijital saat widget'ı
--
-- Çalışan desktop_tools.lua içindeki saat bölümü korunmuştur.
-- Konum: X=790, Y=100, W=270, H=230
-- ============================================================

local wibox = require("wibox")
local gears = require("gears")

local desktop_clock = {}

local BG = "#111111"
local ACCENT = "#FF8800"
local FG = "#bbbbbb"
local MUTED = "#555555"
local FONT = "Courier Prime"

local function make_label(text, color, size, bold)
    local weight = bold and "Bold" or "Regular"
    return wibox.widget.textbox(
        string.format(
            "<span color='%s' font='%s %s %d'>%s</span>",
            color or FG, FONT, weight, size or 10, text or ""
        )
    )
end

function desktop_clock.create(s)
    local clock_box = wibox({
        screen = s,
        width = 270,
        height = 230,
        x = s.geometry.x + 790,
        y = s.geometry.y + 100,
        bg = BG,
        border_width = 2,
        border_color = ACCENT,
        shape = function(cr, w, h)
            gears.shape.rounded_rect(cr, w, h, 10)
        end,
        ontop = false,
        below = true,
        visible = false,
    })

    local clock_txt = make_label("00:00:00", ACCENT, 28, true)
    local date_txt = make_label("--- -- ----", FG, 11, false)
    local status_txt = make_label("[ LOCAL TIME ]", MUTED, 9, false)

    local function update_clock()
        clock_txt:set_markup(
            string.format(
                "<span color='%s' font='%s Bold 28'>%s</span>",
                ACCENT, FONT, os.date("%H:%M:%S")
            )
        )

        date_txt:set_markup(
            string.format(
                "<span color='%s' font='%s 11'>%s</span>",
                FG, FONT, os.date("%a  %d  %b  %Y")
            )
        )
    end

    update_clock()

    local timer = gears.timer {
        timeout = 1,
        autostart = false,
        callback = update_clock,
    }

    clock_box:setup {
        {
            {
                make_label("[ DIGITAL CLOCK ]", ACCENT, 12, true),
                valign = "center",
                halign = "center",
                widget = wibox.container.place,
            },
            {
                {
                    clock_txt,
                    valign = "center",
                    halign = "center",
                    widget = wibox.container.place,
                },
                {
                    date_txt,
                    valign = "center",
                    halign = "center",
                    widget = wibox.container.place,
                },
                {
                    status_txt,
                    valign = "center",
                    halign = "center",
                    widget = wibox.container.place,
                },
                layout = wibox.layout.fixed.vertical,
                spacing = 7,
            },
            layout = wibox.layout.fixed.vertical,
            spacing = 18,
        },
        margins = 20,
        widget = wibox.container.margin,
    }

    clock_box:connect_signal("property::visible", function()
        if clock_box.visible then
            update_clock()
            if not timer.started then
                timer:start()
            end
        else
            if timer.started then
                timer:stop()
            end
        end
    end)

    return clock_box
end

return desktop_clock
