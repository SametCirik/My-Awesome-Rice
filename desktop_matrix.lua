-- ============================================================
-- desktop_matrix.lua
-- Lightweight Pure Lua + Pango/Cairo Matrix Digital Rain
--
-- GRID PLANI
--   Karakter:                  14 px
--   Sol / sağ margin:          18 px
--   Üst / alt margin:          24 px
--   Dikey karakter aralığı:     3 px
--   Yatay karakter aralığı:     8 px
--   Sütun:                     11
--   Satır:                     38
--
-- DAVRANIŞ
--   * Grid kesin olarak 11 x 38 ile sınırlıdır.
--   * 11. sütundan / 38. satırdan sonra yeni hücre çizilmez.
--   * Bir sütundaki karakter, baştan sona aynı akışta sabittir.
--   * Beyaz lider aşağı indikçe bir sonraki karaktere geçer.
--   * Liderin arkasındaki karakterler daha sonra değişmez.
--   * Kuyruk üst taraftan çıktıkça eski karakterler silinir.
--   * 11 x 38 karakter matrisi RAM'de tutulmaz.
--   * Her sütun için yalnızca küçük ve sabit boyutlu durum tutulur.
--   * Pango layout'ları karakter başına cache'lenir.
--   * Matrix timer'ı sadece tag #1 aktifken çalışır.
--   * Tag #1'e her dönüşte Matrix sıfırdan başlar.
-- ============================================================

local wibox = require("wibox")
local gears = require("gears")
local lgi = require("lgi")

local Pango = lgi.Pango
local PangoCairo = lgi.PangoCairo

local desktop_matrix = {}

-- ============================================================
-- RENKLER
-- ============================================================

local BG = "#111111"
local ACCENT = "#FF8800"

local MATRIX_ORANGE_R = 1.0
local MATRIX_ORANGE_G = 0.53
local MATRIX_ORANGE_B = 0.0

local HEAD_R = 1.0
local HEAD_G = 0.96
local HEAD_B = 0.88

-- ============================================================
-- GRID / PANEL
-- ============================================================

local BORDER = 2

local CHAR_SIZE = 14
local SIDE_MARGIN = 18
local VERTICAL_MARGIN = 24
local ROW_GAP = 3
local COL_GAP = 8

local GRID_COLS = 11
local GRID_ROWS = 38

local CELL_W = CHAR_SIZE + COL_GAP -- 22 px
local CELL_H = CHAR_SIZE + ROW_GAP -- 17 px

-- Sadece karakterlerin kapladığı gerçek alan.
local GRID_W =
    (GRID_COLS * CHAR_SIZE) + ((GRID_COLS - 1) * COL_GAP)

local GRID_H =
    (GRID_ROWS * CHAR_SIZE) + ((GRID_ROWS - 1) * ROW_GAP)

-- Marginler dahil border içindeki toplam içerik alanı:
--   genişlik  = 18 + 234 + 18 = 270 px
--   yükseklik = 24 + 643 + 24 = 691 px
--
-- Wibox border'ı ayrıca 2 px olduğundan dış ölçü:
--   274 x 695 px
local PANEL_W = GRID_W + (SIDE_MARGIN * 2) + (BORDER * 2)
local PANEL_H = GRID_H + (VERTICAL_MARGIN * 2) + (BORDER * 2)

local PANEL_X = 790
local PANEL_Y = 350

-- ============================================================
-- FONT
-- ============================================================

local HOME = os.getenv("HOME")

local FONT_PATH =
    HOME .. "/.config/awesome/assets/fonts/Noto_Sans_JP/static/NotoSansJP-Bold.ttf"

local FONT_FAMILY = "Noto Sans JP"
local FONT_SIZE = CHAR_SIZE

-- ============================================================
-- KARAKTER HAVUZU
-- ============================================================

local CHARS = {
    -- FULL-WIDTH KATAKANA
    "ア", "イ", "ウ", "エ", "オ",
    "カ", "キ", "ク", "ケ", "コ",
    "サ", "シ", "ス", "セ", "ソ",
    "タ", "チ", "ツ", "テ", "ト",
    "ナ", "ニ", "ヌ", "ネ", "ノ",
    "ハ", "ヒ", "フ", "ヘ", "ホ",
    "マ", "ミ", "ム", "メ", "モ",
    "ヤ", "ユ", "ヨ",
    "ラ", "リ", "ル", "レ", "ロ",
    "ワ", "ヲ", "ン",

    -- FULL-WIDTH HIRAGANA
    "あ", "い", "う", "え", "お",
    "か", "き", "く", "け", "こ",
    "さ", "し", "す", "せ", "そ",
    "た", "ち", "つ", "て", "と",
    "な", "に", "ぬ", "ね", "の",
    "は", "ひ", "ふ", "へ", "ほ",
    "ま", "み", "む", "め", "も",
    "や", "ゆ", "よ",
    "ら", "り", "る", "れ", "ろ",
    "わ", "を", "ん"
}

local CHAR_COUNT = #CHARS

local function get_random_char()
    return CHARS[math.random(1, CHAR_COUNT)]
end

-- ============================================================
-- FONT DOSYASI KONTROLÜ
-- ============================================================

local function font_file_exists()
    local file = io.open(FONT_PATH, "rb")

    if file then
        file:close()
        return true
    end

    return false
end

-- ============================================================
-- WIDGET
-- ============================================================

function desktop_matrix.create(s)
    if not font_file_exists() then
        local error_box = wibox({
            screen = s,
            width = PANEL_W,
            height = PANEL_H,
            x = s.geometry.x + PANEL_X,
            y = s.geometry.y + PANEL_Y,
            bg = BG,
            border_width = BORDER,
            border_color = ACCENT,
            visible = false,
            ontop = false,
            below = true,
            shape = function(cr, w, h)
                gears.shape.rounded_rect(cr, w, h, 10)
            end,
        })

        error_box:setup({
            {
                markup =
                    "<span foreground=\"#FF8800\">" ..
                    "Noto Sans JP fontu bulunamadı.\n\n" ..
                    FONT_PATH ..
                    "</span>",
                align = "center",
                valign = "center",
                widget = wibox.widget.textbox,
            },
            bg = BG,
            widget = wibox.container.background,
        })

        return error_box
    end

    -- ========================================================
    -- COLUMN STATE
    -- ========================================================

    -- Her sütunda sadece sabit boyutlu küçük durum tutuluyor.
    -- Karakter dizisi RAM'de ayrı bir tablo olarak tutulmuyor.
    --
    -- y:
    --   Beyaz liderin mevcut satırı.
    --
    -- length:
    --   Sütunun ekranda görünen kuyruk uzunluğu.
    --
    -- seed:
    --   O sütunun karakter dizisini belirleyen tohum.
    --
    -- origin_y:
    --   Bu yağmur akışının başladığı lider satırı.
    --   Aynı akıştaki her ekran hücresinin karakteri bu değer
    --   üzerinden deterministik olarak hesaplanır.
    --
    -- Bu sayede:
    --
    --   A
    --   B
    --   C
    --   {D}
    --
    -- ->
    --
    --   A
    --   B
    --   C
    --   D
    --   {E}
    --
    -- ->
    --
    --   .
    --   B
    --   C
    --   D
    --   {E}
    --
    -- gibi akar. Eski karakterler değişmez.
    local columns = {}

    local function reset_columns()
        for i = 1, GRID_COLS do
            local start_y = math.random(-GRID_ROWS, 0)

            columns[i] = {
                y = start_y,
                length = math.random(8, 20),
                seed = math.random(1, 2147483646),
                origin_y = start_y,
            }
        end
    end

    reset_columns()

    -- ========================================================
    -- PANGO
    -- ========================================================

    local font_description =
        Pango.FontDescription.from_string(
            string.format("%s Bold %d", FONT_FAMILY, FONT_SIZE)
        )

    -- En fazla karakter havuzu kadar entry.
    -- Büyüyerek RAM tüketmez.
    local layout_cache = {}

    local function get_layout(cr, char)
        local layout = layout_cache[char]

        if not layout then
            layout = PangoCairo.create_layout(cr)
            layout:set_font_description(font_description)
            layout:set_text(char, -1)
            layout_cache[char] = layout
        else
            PangoCairo.update_layout(cr, layout)
        end

        return layout
    end

    -- ========================================================
    -- SABİT KARAKTER SEQUENCE
    -- ========================================================

    -- Karakter, "kaç kare geçti" bilgisine göre değil,
    -- sütundaki sabit ekran sırasına göre hesaplanır.
    --
    -- Böylece karakter aşağı doğru kuyruk içinde yer değiştirirken
    -- kendisi değişmez.
    --
    -- Örneğin sequence:
    --
    --   A B C D E F ...
    --
    -- akarken:
    --
    --   A {B}
    --   A B {C}
    --   A B C {D}
    --   . B C D {E}
    --   . . C D E {F}
    --
    -- şeklinde görünür.
    local function get_stream_char(col, col_index, row_index)
        -- Bu yağmur akışındaki sıra numarası.
        local sequence_index = row_index - col.origin_y

        if sequence_index < 1 then
            sequence_index = 1
        end

        -- Küçük ve deterministik pseudo-random hash.
        local n =
            col.seed
            + (sequence_index * 7919)
            + (col_index * 104729)

        n = n % 2147483647
        n = (n * 48271) % 2147483647

        return CHARS[(n % CHAR_COUNT) + 1]
    end

    -- ========================================================
    -- CAIRO CANVAS
    -- ========================================================

    local matrix_canvas = wibox.widget.base.make_widget()

    matrix_canvas.draw = function(self, wibox_obj, cr, width, height)
        -- 11 x 38 grid sınırı.
        -- Margin dışına hiçbir şey çizilmez.
        cr:save()

        cr:rectangle(
            SIDE_MARGIN,
            VERTICAL_MARGIN,
            GRID_W,
            GRID_H
        )

        cr:clip()

        for col_index = 1, GRID_COLS do
            local col = columns[col_index]

            -- Yalnızca görünür olabilecek satırları dolaş.
            local first_row = math.max(1, col.y - col.length + 1)
            local last_row = math.min(GRID_ROWS, col.y)

            if first_row <= last_row then
                local x =
                    SIDE_MARGIN +
                    ((col_index - 1) * CELL_W)

                for row_index = first_row, last_row do
                    local dist = col.y - row_index

                    if dist >= 0 and dist < col.length then
                        local y =
                            VERTICAL_MARGIN +
                            ((row_index - 1) * CELL_H)

                        local char =
                            get_stream_char(
                                col,
                                col_index,
                                row_index
                            )

                        local layout = get_layout(cr, char)

                        if dist == 0 then
                            -- En alttaki beyaz lider.
                            cr:set_source_rgb(
                                HEAD_R,
                                HEAD_G,
                                HEAD_B
                            )
                        else
                            -- Liderden geçmiş, artık sabit karakter.
                            cr:set_source_rgb(
                                MATRIX_ORANGE_R,
                                MATRIX_ORANGE_G,
                                MATRIX_ORANGE_B
                            )
                        end

                        cr:move_to(x, y)
                        PangoCairo.show_layout(cr, layout)
                    end
                end
            end
        end

        cr:restore()
    end

    matrix_canvas.fit = function(self, context, width, height)
        return width, height
    end

    -- ========================================================
    -- ANİMASYON TIMER
    -- ========================================================

    -- 0.04 s = 25 FPS.
    -- Her tick'te lider tam 1 grid satırı ilerler.
    local anim_timer = gears.timer({
        timeout = 0.04,
        autostart = false,
        callback = function()
            for i = 1, GRID_COLS do
                local col = columns[i]

                col.y = col.y + 1

                -- Kuyruk tamamen 38 satırlık gridin altından çıktıysa
                -- yeni bir akış başlat.
                if (col.y - col.length) > GRID_ROWS then
                    local start_y = math.random(-12, 0)

                    col.y = start_y
                    col.length = math.random(8, 20)
                    col.seed = math.random(1, 2147483646)
                    col.origin_y = start_y
                end
            end

            matrix_canvas:emit_signal("widget::redraw_needed")
        end,
    })

    -- ========================================================
    -- OUTER PANEL
    -- ========================================================

    local box = wibox({
        screen = s,
        width = PANEL_W,
        height = PANEL_H,
        x = s.geometry.x + PANEL_X,
        y = s.geometry.y + PANEL_Y,
        bg = BG,
        border_width = BORDER,
        border_color = ACCENT,
        shape = function(cr, w, h)
            gears.shape.rounded_rect(cr, w, h, 10)
        end,
        ontop = false,
        below = true,
        visible = false,
    })

    box:setup({
        matrix_canvas,
        bg = BG,
        widget = wibox.container.background,
    })

    -- ========================================================
    -- MATRIX LIFECYCLE
    -- ========================================================
    --
    -- Burada wibox'a:
    --
    --   box.start_matrix = ...
    --   box.stop_matrix = ...
    --
    -- gibi yeni property'ler EKLEMİYORUZ.
    --
    -- Bunun yerine wibox'ın kendi signal mekanizmasını kullanıyoruz.
    -- Böylece __newindex / boolean expected hatası oluşmuyor.

    box:connect_signal("matrix::start", function(_, reset)
        if reset then
            reset_columns()
            matrix_canvas:emit_signal("widget::redraw_needed")
        end

        box.visible = true

        if not anim_timer.started then
            anim_timer:start()
        end
    end)

    box:connect_signal("matrix::stop", function()
        if anim_timer.started then
            anim_timer:stop()
        end

        box.visible = false
    end)

    box:connect_signal("matrix::toggle", function()
        if box.visible then
            box:emit_signal("matrix::stop")
        else
            box:emit_signal("matrix::start", true)
        end
    end)

    return box
end

return desktop_matrix
