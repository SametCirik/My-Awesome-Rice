local wibox = require("wibox")
local awful = require("awful")
local gears = require("gears")
local beautiful = require("beautiful")

local volume_osd = {}

-- Ses Panelinin Kendisi
local osd_wibox = wibox({
    width = 220,
    height = 40,
    ontop = true,
    type = "notification", -- <-- YENİ EKLENDİ (Tam ekran pencereleri ezmesi için)
    visible = false,
    bg = beautiful.wibar_bg or "#111111",
    border_width = beautiful.wibar_border_width or 2,
    border_color = beautiful.wibar_border_color or "#FF8800",
    shape = function(cr, w, h) gears.shape.rounded_rect(cr, w, h, 10) end
})

-- Panel İçi Araçlar: İkon, İlerleme Çubuğu ve Yüzde Metni
local icon_txt = wibox.widget.textbox("<span color='#FF8800' font='Courier Prime 11'><b>VOL</b></span>")
local vol_txt = wibox.widget.textbox("<span color='#bbbbbb'>0%</span>")

local osd_bar = wibox.widget {
    max_value     = 100,
    value         = 0,
    forced_height = 6,
    color         = "#FF8800",
    background_color = "#222222",
    shape         = gears.shape.rounded_bar,
    bar_shape     = gears.shape.rounded_bar,
    widget        = wibox.widget.progressbar,
}

-- Panelin Dizilimi
osd_wibox:setup {
    layout = wibox.layout.align.horizontal,
    {
        wibox.container.margin(icon_txt, 15, 10, 0, 0),
        valign = "center",
        widget = wibox.container.place
    },
    {
        osd_bar,
        valign = "center",
        widget = wibox.container.place
    },
    {
        wibox.container.margin(vol_txt, 10, 15, 0, 0),
        valign = "center",
        widget = wibox.container.place
    }
}

-- Paneli 2 Saniye Sonra Gizleyecek Zamanlayıcı (Timer)
local hide_timer = gears.timer {
    timeout = 2,
    single_shot = true,
    callback = function()
        osd_wibox.visible = false
    end
}

-- ANA FONKSİYON: Sesi değiştirir ve paneli ekrana getirir (wpctl ile güncellendi)
function volume_osd.change(step)
    local cmd = ""
    
    -- Gelen komut "toggle" ise sustur/aç, değilse sesi artır/azalt
    if step == "toggle" then
        cmd = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && wpctl get-volume @DEFAULT_AUDIO_SINK@"
    else
        -- "-l 1.0" parametresi sesin %100'ü geçip patlamasını engeller
        cmd = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ " .. step .. " && wpctl get-volume @DEFAULT_AUDIO_SINK@"
    end

    -- easy_async_with_shell kullanıyoruz çünkü "&&" ile arka arkaya iki komut bağladık
    awful.spawn.easy_async_with_shell(cmd, function(stdout)
        -- Çıktıyı analiz et (Örn: "Volume: 0.45" veya "Volume: 0.45 [MUTED]")
        local vol_str = string.match(stdout, "Volume: (%d+%.%d+)")
        local is_muted = string.match(stdout, "%[MUTED%]")

        if vol_str then
            -- 0.45 gibi bir değeri 100 ile çarpıp tam sayıya (45) çeviriyoruz
            local volume = math.floor(tonumber(vol_str) * 100 + 0.5)
            osd_bar.value = volume
            vol_txt:set_markup("<span color='#bbbbbb'>" .. volume .. "%</span>")

            -- Ses kapalıysa (Mute) kırmızı, açıksa turuncu yap
            if is_muted then
                osd_bar.color = "#ff0000"
                icon_txt:set_markup("<span color='#ff0000' font='Courier Prime 11'><b>MUT</b></span>")
            else
                osd_bar.color = "#FF8800"
                icon_txt:set_markup("<span color='#FF8800' font='Courier Prime 11'><b>VOL</b></span>")
            end
        end

        -- Paneli taskbarın altına ve tam ortaya hizala
        local s = awful.screen.focused()
        osd_wibox.x = s.geometry.x + (s.geometry.width - osd_wibox.width) / 2
        osd_wibox.y = s.geometry.y + 52
        osd_wibox.visible = true

        awesome.emit_signal("update_voice_icon")

        -- Eğer panel zaten açıksa timer'ı sıfırla ki süre uzasın
        if hide_timer.started then
            hide_timer:again()
        else
            hide_timer:start()
        end
    end)
end

return volume_osd
