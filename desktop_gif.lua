-- ============================================================
-- desktop-gif.lua
-- AwesomeWM GIF animasyon widget'ı
--
-- Konum : X=420, Y=350
-- Boyut : 350x320 px
--
-- GIF klasörü:
--    ~/.config/awesome/Awesome-GIFs/
--
-- JSON klasörü:
--    ~/.config/awesome/Awesome-JSONs/special_days.json
--
-- Kullanım:
--    O anki gün özel günse JSON'daki GIF, değilse
--    GIF_FILE değişkenine yazılan varsayılan GIF oynatılır.
-- ============================================================

local lgi = require("lgi")

local Gdk = lgi.require("Gdk", "3.0")
local GdkPixbuf = lgi.require("GdkPixbuf", "2.0")

local wibox = require("wibox")
local gears = require("gears")

local desktop_gif = {}

local BG = "#111111"
local ACCENT = "#FF8800"

local CONFIG_DIR = gears.filesystem.get_configuration_dir()
local GIF_DIR = CONFIG_DIR .. "Awesome-GIFs/"
local JSON_FILE = CONFIG_DIR .. "Awesome-JSONs/special_days.json"

-- ============================================================
-- VARSAYILAN GIF
-- ============================================================

local GIF_FILE = "fire.gif"

-- ============================================================
-- Yardımcılar
-- ============================================================

local function file_exists(path)
    local file = io.open(path, "rb")

    if file then
        file:close()
        return true
    end

    return false
end

-- Özel günlerin tutulduğu JSON dosyasını okuyan yardımcı fonksiyon
local function load_special_days()
    if not file_exists(JSON_FILE) then
        return {}
    end

    local file = io.open(JSON_FILE, "r")
    if not file then return {} end

    local content = file:read("*a")
    file:close()

    if not content or content == "" then return {} end

    local parsed = {}
    
    -- Herhangi bir JSON kütüphanesine ihtiyaç duymadan
    -- "MM-DD" ve "dosya_adi.gif" formatını eşleştirip tabloya alıyoruz
    for date, gif in content:gmatch('"(%d%d%-%d%d)"%s*:%s*"([^"]+%.gif)"') do
        parsed[date] = gif
    end

    return parsed
end

local function create_draw_widget(draw)
    local widget = wibox.widget.base.make_widget()

    widget.fit = function(_, _, _)
        return 346, 316
    end

    widget.draw = function(self, context, cr, width, height)
        draw(self, context, cr, width, height)
    end

    return widget
end

local function load_animation(path)
    local ok, animation_or_error = pcall(function()
        return GdkPixbuf.PixbufAnimation.new_from_file(path)
    end)

    if not ok then
        return nil, tostring(animation_or_error)
    end

    return animation_or_error, nil
end

-- ============================================================
-- Widget
-- ============================================================

function desktop_gif.create(s)

    local box = wibox({
        screen = s,

        width = 350,
        height = 320,

        x = s.geometry.x + 420,
        y = s.geometry.y + 350,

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

    local animation = nil
    local animation_iter = nil
    local current_frame = nil
    local timer = nil

    local gif_widget

    -- ========================================================
    -- GIF yolu ve Özel Gün Kontrolü
    -- ========================================================

    local function get_gif_path()
        -- Özel günleri JSON'dan yükle
        local special_days = load_special_days()
        
        -- Bugünün tarihini MM-DD formatında al (Örn: 23 Nisan için "04-23")
        local today = os.date("%m-%d")

        local selected_gif = GIF_FILE

        -- Eğer bugün özel bir günse ve o güne özel GIF bulunuyorsa onu seç
        if special_days[today] and special_days[today] ~= "" then
            selected_gif = special_days[today]
        end

        if not selected_gif or selected_gif == "" then
            return nil
        end

        return GIF_DIR .. selected_gif
    end

    -- ========================================================
    -- Timer kontrolü
    -- ========================================================

    local function stop_animation()
        if timer and timer.started then
            timer:stop()
        end
    end

    -- ========================================================
    -- Bir sonraki GIF frame'inin zamanlamasını ayarla
    -- ========================================================

    local function schedule_next_frame()

        if not timer or not animation_iter then
            return
        end

        local delay = animation_iter:get_delay_time()

        if not delay or delay < 0 then
            timer:stop()
            return
        end

        timer.timeout = math.max(delay / 1000, 0.010)

        if box.visible then
            timer:start()
        end
    end

    -- ========================================================
    -- Redraw
    -- ========================================================

    local function redraw()
        if gif_widget then
            gif_widget:emit_signal("widget::redraw_needed")
        end
    end

    -- ========================================================
    -- Animasyonu başlat / başa sar
    -- ========================================================

    local function start_animation()

        if not animation then
            return
        end

        stop_animation()

        animation_iter = animation:get_iter(nil)
        current_frame = animation_iter:get_pixbuf()

        redraw()

        schedule_next_frame()
    end

    -- ========================================================
    -- GIF yükle
    -- ========================================================

    local loaded_path = nil

    local function load_gif()
        local path = get_gif_path()

        if not path or not file_exists(path) then
            stop_animation()
            animation = nil
            animation_iter = nil
            current_frame = nil
            loaded_path = nil
            redraw()
            return false
        end

        -- Aynı GIF zaten bellekteyse tekrar diskten yükleyip RAM şişirme!
        if loaded_path == path and animation then
            start_animation()
            return true
        end

        stop_animation()
        animation = nil
        animation_iter = nil
        current_frame = nil
        collectgarbage("step", 200)

        local loaded_animation, load_error = load_animation(path)
        if not loaded_animation then
            redraw()
            return false
        end

        animation = loaded_animation
        loaded_path = path
        start_animation()
        return true
    end

    -- ========================================================
    -- GIF DRAW WIDGET
    -- ========================================================

    gif_widget = create_draw_widget(function(_, _, cr, width, height)

        cr:set_source_rgb(
            0x11 / 255,
            0x11 / 255,
            0x11 / 255
        )

        cr:paint()

        if not current_frame then
            return
        end

        local frame_width = current_frame:get_width()
        local frame_height = current_frame:get_height()

        if frame_width <= 0 or frame_height <= 0 then
            return
        end

        local scale = math.max(
            width / frame_width,
            height / frame_height
        )

        local draw_width = frame_width * scale
        local draw_height = frame_height * scale

        local offset_x = (width - draw_width) / 2
        local offset_y = (height - draw_height) / 2

        cr:save()

        cr:rectangle(
            0,
            0,
            width,
            height
        )

        cr:clip()

        cr:translate(
            offset_x,
            offset_y
        )

        cr:scale(
            scale,
            scale
        )

        Gdk.cairo_set_source_pixbuf(
            cr,
            current_frame,
            0,
            0
        )

        cr:paint()

        cr:restore()
    end)

    -- ========================================================
    -- Layout yerleşimi
    -- ========================================================

    box:setup({
        {
            gif_widget,
            strategy = "exact",
            width = 346,
            height = 316,
            widget = wibox.container.constraint,
        },
        halign = "center",
        valign = "center",
        widget = wibox.container.place,
    })

    -- ========================================================
    -- GIF timer
    -- ========================================================

    timer = gears.timer({
        timeout = 0.050,
        autostart = false,

        callback = function()

            if not animation_iter then
                return
            end

            if animation_iter:advance(nil) then

                current_frame =
                    animation_iter:get_pixbuf()

                redraw()
            end

            schedule_next_frame()
        end,
    })

    -- ========================================================
    -- Widget görünürlük kontrolü
    -- ========================================================

    box:connect_signal("property::visible", function()
        if box.visible then
            load_gif()
        else
            stop_animation()
            animation = nil
            animation_iter = nil
            current_frame = nil
            loaded_path = nil
            collectgarbage("collect")
        end
    end)

    -- ========================================================
    -- API
    -- ========================================================

    box.set_gif = function(filename)
        GIF_FILE = filename
        return load_gif()
    end

    box.get_gif = function()
        return GIF_FILE
    end

    box.set_gif_directory = function(directory)
        GIF_DIR = directory

        if GIF_DIR:sub(-1) ~= "/" then
            GIF_DIR = GIF_DIR .. "/"
        end

        return load_gif()
    end

    box.gif_widget = gif_widget

    return box
end

return desktop_gif
