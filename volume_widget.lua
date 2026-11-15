local wibox = require("wibox")
local awful = require("awful")
local watch = require("awful.widget.watch")
local gears = require("gears")

-- OSD panelimizi çağırıyoruz ki fare tekerleğiyle sesi değiştirince ekranda görünsün
local volume_osd = require("volume_osd")

local volume_widget = {}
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

-- İkon Aracı
local vol_icon = wibox.widget {
    resize = true,
    forced_width = 22,
    forced_height = 22,
    widget = wibox.widget.imagebox
}

-- Ana Widget Konteyneri
volume_widget.widget = wibox.widget {
    vol_icon,
    layout = wibox.layout.fixed.horizontal
}

-- Arka planda wpctl ile sesi kontrol edip ikonu güncelleyen fonksiyon
local function update_vol(widget, stdout)
    if not stdout then return end
    
    -- wpctl çıktısını (Örn: "Volume: 0.45" veya "Volume: 0.45 [MUTED]") analiz ediyoruz
    local vol_str = string.match(stdout, "Volume: (%d+%.%d+)")
    local is_muted = string.match(stdout, "%[MUTED%]")

    local icon_name = "Sound_Mute.png"
    local color = "#bbbbbb"

    if vol_str then
        -- 0.45 ondalık değerini 100 ile çarpıp tam sayıya (45) çeviriyoruz
        local vol_num = math.floor(tonumber(vol_str) * 100 + 0.5)

        -- Mute durumunda kırmızı Mute ikonu
        if is_muted then
            icon_name = "Sound_Mute.png"
            color = "#ff0000"
        -- Ses 0 ise (ama mute değilse) Sound0 ikonu
        elseif vol_num == 0 then
            icon_name = "Sound0.png"
        -- Kademeli Ses İkonları
        elseif vol_num <= 33 then
            icon_name = "Sound1.png"
        elseif vol_num <= 66 then
            icon_name = "Sound2.png"
        else
            icon_name = "Sound3.png"
        end
    end

    -- İkonu önbellekten al ve uygula
    vol_icon.image = get_cached_icon(icon_name, color)
end

-- İkonun üzerindeki Fare Etkileşimleri
volume_widget.widget:buttons(gears.table.join(
    -- Sol Tık: Sesi Kapat/Aç (Mute Toggle)
    awful.button({ }, 1, function () volume_osd.change("toggle") end),
    -- Scroll Yukarı: Sesi %2 Artır
    awful.button({ }, 4, function () volume_osd.change("2%+") end),
    -- Scroll Aşağı: Sesi %2 Azalt
    awful.button({ }, 5, function () volume_osd.change("2%-") end)
))

-- Her 10 saniyede bir (1 değil) PipeWire üzerinden ses seviyesini kontrol et
watch("wpctl get-volume @DEFAULT_AUDIO_SINK@", 10, update_vol, vol_icon)

-- OSD'den gelen sinyal adını (update_voice_icon) eşleştirdik ve wpctl ile güncelledik
awesome.connect_signal("update_voice_icon", function()
    awful.spawn.easy_async("wpctl get-volume @DEFAULT_AUDIO_SINK@", function(stdout)
        update_vol(vol_icon, stdout)
    end)
end)

return volume_widget
