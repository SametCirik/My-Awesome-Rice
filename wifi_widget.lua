local wibox = require("wibox")
local awful = require("awful")
local gears = require("gears")

local wifi_menu = require("wifi_menu")

local wifi_widget = {}
local icon_dir = os.getenv("HOME") .. "/.config/awesome/Awesome-Icons/"

-- İkon Önbelleği (Sızıntıyı Önler)
local icon_cache = {}
local function get_cached_icon(icon_name, color)
    local key = icon_name .. "_" .. color
    if not icon_cache[key] then
        icon_cache[key] = gears.color.recolor_image(icon_dir .. icon_name, color)
    end
    return icon_cache[key]
end

local wifi_icon = wibox.widget {
    resize = true,
    forced_width = 22,
    forced_height = 22,
    widget = wibox.widget.imagebox
}

wifi_widget.widget = wibox.widget {
    wifi_icon,
    layout = wibox.layout.fixed.horizontal
}

local function update_wifi()
    -- Çekirdeğin donanım istatistik dosyasını süreç başlatmadan (forksuz) oku
    local f = io.open("/proc/net/wireless", "r")
    local content = f and f:read("*a") or ""
    if f then f:close() end

    local icon_name = "WIFI0.png"
    local color = "#ff0000"

    -- Çıktıdaki "wlo1: 0000   55.  -55." formatından kalite değerini (55) yakala
    local link_quality = content:match(":%s*%x+%s+(%d+)%.")

    if link_quality then
        local sig = tonumber(link_quality) or 0
        color = "#bbbbbb"
        
        -- Linux'ta sinyal kalitesi genelde 70 üzerinden raporlanır
        if sig <= 20 then icon_name = "WIFI1.png"
        elseif sig <= 40 then icon_name = "WIFI2.png"
        else icon_name = "WIFI3.png" end
    end

    wifi_icon.image = get_cached_icon(icon_name, color)
end

-- Başlangıçta bir kez çalıştır
update_wifi()

-- Her 5 saniyede bir bash kullanmadan kontrol et
gears.timer {
    timeout = 5,
    autostart = true,
    callback = update_wifi
}

wifi_widget.widget:buttons(gears.table.join(
    awful.button({ }, 1, function ()
        wifi_menu.toggle()
    end)
))

return wifi_widget
