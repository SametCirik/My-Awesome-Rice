local wibox = require("wibox")
local gears = require("gears")

local battery_widget = {}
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

-- İkon ve metin objelerimiz
local bat_icon = wibox.widget {
    resize = true,
    forced_width = 40,
    forced_height = 30,
    widget = wibox.widget.imagebox
}
local bat_text = wibox.widget.textbox()

-- Dışarı aktaracağımız ana bileşen
battery_widget.widget = wibox.widget {
    bat_icon,
    -- Yazıyı alttan 3px iterek ikona hizalıyoruz:
    wibox.container.margin(bat_text, 0, 0, 0, 6),
    layout = wibox.layout.fixed.horizontal
}

-- Yüzdeye göre ikonu güncelleyen fonksiyon (cat yerine doğrudan dosya okuma)
local function update_bat()
    local f = io.open("/sys/class/power_supply/BAT0/capacity", "r")
    local bat = f and tonumber(f:read("*a"):match("%d+")) or nil
    if f then f:close() end

    if not bat then -- Eğer pil bulunamazsa
        bat_icon.image = get_cached_icon("Battery0.png", "#ff0000")
        bat_text:set_markup("<span color='#ff0000'> ? </span>")
        return
    end

    -- Yüzdeye göre ikon seçimi
    local icon_name = "Battery5.png"
    if bat <= 15 then icon_name = "Battery0.png"
    elseif bat <= 35 then icon_name = "Battery1.png"
    elseif bat <= 55 then icon_name = "Battery2.png"
    elseif bat <= 75 then icon_name = "Battery3.png"
    elseif bat <= 95 then icon_name = "Battery4.png"
    end

    -- %15 ve altındaysa renk kırmızı olsun, değilse gri
    local color = (bat <= 15) and "#ff0000" or "#bbbbbb"

    -- Seçilen ikonu önbellekten renklendir ve uygula
    bat_icon.image = get_cached_icon(icon_name, color)
    bat_text:set_markup("<span color='" .. color .. "'> %" .. bat .. " </span>")
end

-- Başlangıçta bir kez çalıştır
update_bat()

-- Her 10 saniyede bir bash fork etmeden pili kontrol et
gears.timer {
    timeout = 10,
    autostart = true,
    callback = update_bat
}

return battery_widget
