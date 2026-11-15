local wibox = require("wibox")
local awful = require("awful")
local gears = require("gears")

local desktop_sysmon = {}

function desktop_sysmon.create(s)
    local sys_box = wibox({
        screen = s,
        width = 720,
        height = 350,
        x = s.geometry.x + 50,
        y = s.geometry.y + 690,
        bg = "#111111",
        border_width = 2,
        border_color = "#FF8800",
        shape = function(cr, w, h) gears.shape.rounded_rect(cr, w, h, 10) end,
        ontop = false,
        below = true,
        visible = false
    })

    local title = wibox.widget.textbox("<span color='#FF8800' font='Courier Prime Bold 16'>[ DONANIM MONİTÖRÜ ]</span>")

    local function create_radial_widget(label_text, icon_surface)
        local label = wibox.widget.textbox("<span color='#bbbbbb' font='Courier Prime Bold 12'><b>" .. label_text .. "</b></span>")
        local value_txt = wibox.widget.textbox("<span color='#bbbbbb' font='Courier Prime Bold 13'>0%</span>")

        local icon = wibox.widget {
            image = icon_surface,
            resize = true,
            forced_width = 45,
            forced_height = 45,
            widget = wibox.widget.imagebox
        }

        local radial = wibox.widget {
            {
                icon,
                valign = "center",
                halign = "center",
                widget = wibox.container.place
            },
            max_value = 100,
            value = 0,
            thickness = 12,
            start_angle = 1.5 * math.pi,
            rounded_edge = true,
            bg = "#222222",
            colors = {"#FF8800"},
            widget = wibox.container.arcchart
        }

        local radial_constrained = wibox.widget {
            radial,
            strategy = "exact",
            width = 130,
            height = 130,
            widget = wibox.container.constraint
        }

        local layout = wibox.widget {
            {
                label,
                valign = "center",
                halign = "center",
                widget = wibox.container.place
            },
            {
                radial_constrained,
                top = 10,
                bottom = 10,
                widget = wibox.container.margin
            },
            {
                value_txt,
                valign = "center",
                halign = "center",
                widget = wibox.container.place
            },
            layout = wibox.layout.fixed.vertical
        }

        return layout, radial, value_txt, icon
    end

    -- İkonları sadece BİR KEZ belleğe yükle ve renklendir (Sızıntıyı önler)
    local icons_path = os.getenv("HOME") .. "/.config/awesome/Awesome-Icons/"
    local cpu_surf = gears.color.recolor_image(icons_path .. "Cpu.png", "#555555")
    local ram_surf = gears.color.recolor_image(icons_path .. "Ram.png", "#555555")
    local disk_surf = gears.color.recolor_image(icons_path .. "Disk.png", "#555555")
    local temp_surf_normal = gears.color.recolor_image(icons_path .. "Temp.png", "#555555")
    local temp_surf_danger = gears.color.recolor_image(icons_path .. "Temp.png", "#ff0000")

    local cpu_layout, cpu_radial, cpu_val, _ = create_radial_widget("CPU", cpu_surf)
    local ram_layout, ram_radial, ram_val, _ = create_radial_widget("RAM", ram_surf)
    local disk_layout, disk_radial, disk_val, _ = create_radial_widget("DISK", disk_surf)
    local temp_layout, temp_radial, temp_val, temp_ico = create_radial_widget("TEMP", temp_surf_normal)

    local monitors_centered = wibox.widget {
        {
            cpu_layout,
            ram_layout,
            disk_layout,
            temp_layout,
            spacing = 45,
            layout = wibox.layout.fixed.horizontal
        },
        halign = "center",
        widget = wibox.container.place
    }

    sys_box:setup {
        {
            {
                title,
                halign = "center",
                widget = wibox.container.place
            },
            monitors_centered,
            layout = wibox.layout.fixed.vertical,
            spacing = 20
        },
        margins = 25,
        widget = wibox.container.margin
    }

    -- Tek bir birleşik komut ile CPU, RAM ve TEMP okuma (3 ayrı bash yerine tek süreç)
    local last_temp_state = "normal"
    local function update_fast_metrics()
        local cmd = [[bash -c "
            cpu=\$(vmstat 1 2 | tail -1 | awk '{print 100 - \$15}')
            ram=\$(free | awk '/Mem:/ {print int((\$2-\$7)/\$2 * 100)}')
            temp=\$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null || echo 0)
            echo \"\$cpu \$ram \$temp\"
        "]]

        awful.spawn.easy_async(cmd, function(stdout)
            local cpu_s, ram_s, temp_s = stdout:match("(%S+)%s+(%S+)%s+(%S+)")
            local cpu = tonumber(cpu_s) or 0
            local ram = tonumber(ram_s) or 0
            local temp = math.floor((tonumber(temp_s) or 0) / 1000)

            cpu_radial.value = cpu
            cpu_val:set_markup("<span color='#bbbbbb' font='Courier Prime Bold 13'>" .. cpu .. "%</span>")

            ram_radial.value = ram
            ram_val:set_markup("<span color='#bbbbbb' font='Courier Prime Bold 13'>" .. ram .. "%</span>")

            if temp > 100 then
                if last_temp_state ~= "meltdown" then
                    temp_radial.max_value = 200
                    temp_radial.bg = "#FF8800"
                    temp_radial.colors = {"#ff0000"}
                    temp_ico.image = temp_surf_danger
                    last_temp_state = "meltdown"
                end
                temp_val:set_markup("<span color='#ff0000' font='Courier Prime Bold 13'>" .. temp .. "°C</span>")
            elseif temp >= 80 then
                if last_temp_state ~= "danger" then
                    temp_radial.max_value = 100
                    temp_radial.bg = "#222222"
                    temp_radial.colors = {"#ff0000"}
                    temp_ico.image = temp_surf_danger
                    last_temp_state = "danger"
                end
                temp_val:set_markup("<span color='#ff0000' font='Courier Prime Bold 13'>" .. temp .. "°C</span>")
            else
                if last_temp_state ~= "normal" then
                    temp_radial.max_value = 100
                    temp_radial.bg = "#222222"
                    temp_radial.colors = {"#FF8800"}
                    temp_ico.image = temp_surf_normal
                    last_temp_state = "normal"
                end
                temp_val:set_markup("<span color='#bbbbbb' font='Courier Prime Bold 13'>" .. temp .. "°C</span>")
            end
            temp_radial.value = temp
        end)
    end

    local function update_disk()
        awful.spawn.easy_async([[bash -c "df / | tail -1 | awk '{print \$5}' | sed 's/%//'"]], function(stdout)
            local disk = tonumber(stdout) or 0
            disk_radial.value = disk
            disk_val:set_markup("<span color='#bbbbbb' font='Courier Prime Bold 13'>" .. disk .. "%</span>")
        end)
    end

    local fast_timer = gears.timer {
        timeout = 3,
        autostart = false,
        callback = update_fast_metrics
    }

    local disk_timer = gears.timer {
        timeout = 60,
        autostart = false,
        callback = update_disk
    }

    -- Tag #1 kontrol sinyalleri
    sys_box:connect_signal("sysmon::start", function()
        sys_box.visible = true
        update_fast_metrics()
        update_disk()
        if not fast_timer.started then fast_timer:start() end
        if not disk_timer.started then disk_timer:start() end
    end)

    sys_box:connect_signal("sysmon::stop", function()
        sys_box.visible = false
        if fast_timer.started then fast_timer:stop() end
        if disk_timer.started then disk_timer:stop() end
    end)

    return sys_box
end

return desktop_sysmon
