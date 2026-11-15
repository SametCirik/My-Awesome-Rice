local wibox = require("wibox")
local awful = require("awful")
local gears = require("gears")
local text_calendar = require("text_calendar") -- Az önce yazdığımız çekirdek modül

local desktop_calendar = {}

function desktop_calendar.create(s)
    -- Takvim çekirdeğini oluştur
    local my_calendar = text_calendar.create()

    -- Yeşil dikdörtgenin olduğu yere (sağ tarafa) yeni bir kutu oluştur
    local cal_box = wibox({
        screen = s,
        width = 350,        -- 250'den 350'ye çıkardık (desktop_info ile aynı genişlik)
        height = 230,       -- Soldaki bilgi paneliyle aynı yükseklik (Hizalama için)
        x = s.geometry.x + 420, -- Bilgi panelinin (x=50 + width=350 + boşluk=20) hemen sağı
        y = s.geometry.y + 100, -- Bilgi paneliyle aynı Y ekseni hizasında
        bg = "#111111",
        border_width = 2,
        border_color = "#FF8800",
        shape = function(cr, w, h) gears.shape.rounded_rect(cr, w, h, 10) end,
        ontop = false,
        below = true,
        visible = false
    })

    -- Takvimi kutunun içine ortalayarak yerleştir
    cal_box:setup {
        {
            my_calendar,
            valign = "center",
            halign = "center",
            widget = wibox.container.place
        },
        margins = 5,
        widget = wibox.container.margin
    }

    return cal_box
end

return desktop_calendar
