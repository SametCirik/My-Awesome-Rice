local wibox = require("wibox")
local awful = require("awful")
local gears = require("gears")
local lgi = require("lgi")

local text_calendar = {}

-- =========================================================
-- YEREL COURIER PRIME FONTLARINI PANGO'YA YÜKLE
-- =========================================================

local font_dir = gears.filesystem.get_configuration_dir() .. "assets/fonts/"

local font_files = {
    font_dir .. "CourierPrime-Regular.ttf",
    font_dir .. "CourierPrime-Bold.ttf",
    font_dir .. "CourierPrime-Italic.ttf",
    font_dir .. "CourierPrime-BoldItalic.ttf"
}

local function load_local_fonts()
    local PangoCairo = lgi.PangoCairo
    local font_map = PangoCairo.FontMap.get_default()

    if not font_map then
        print("text_calendar: Pango font map bulunamadı.")
        return
    end

    if not font_map.add_font_file then
        print("text_calendar: add_font_file() desteklenmiyor.")
        return
    end

    for _, path in ipairs(font_files) do
        local ok, err = pcall(function()
            font_map:add_font_file(path)
        end)

        if ok then
            print("text_calendar: Font yüklendi -> " .. path)
        else
            print("text_calendar: Font yüklenemedi -> " .. path)
            print("Hata: " .. tostring(err))
        end
    end
end

load_local_fonts()


-- =========================================================
-- TAKVİM SABİTLERİ
-- =========================================================

local CELL_WIDTH = 40
local CELL_HEIGHT = 20

local FONT_REGULAR = "Courier Prime 14"
local FONT_BOLD = "Courier Prime Bold 14"

local COLOR_TODAY = "#FF8800"
local COLOR_NORMAL = "#bbbbbb"
local COLOR_OTHER = "#aa3333"


-- =========================================================
-- TEK BİR TAKVİM HÜCRESİ OLUŞTUR
-- =========================================================

local function create_cell()
    return wibox.widget {
        forced_width = CELL_WIDTH,
        forced_height = CELL_HEIGHT,

        align = "center",
        valign = "center",

        widget = wibox.widget.textbox
    }
end


-- =========================================================
-- SATIR OLUŞTUR
-- =========================================================

local function create_row()
    local row = {
        layout = wibox.layout.fixed.horizontal,
        spacing = 0
    }

    for i = 1, 7 do
        table.insert(row, create_cell())
    end

    return wibox.widget(row)
end


-- =========================================================
-- TAKVİM OLUŞTUR
-- =========================================================

function text_calendar.create()

    local current_month = tonumber(os.date("%m"))
    local current_year = tonumber(os.date("%Y"))

    -- -----------------------------------------------------
    -- AY DEĞİŞTİRME BUTONLARI
    -- -----------------------------------------------------

    local btn_prev = wibox.widget.textbox()
    local btn_next = wibox.widget.textbox()
    local header_date = wibox.widget.textbox()

    -- -----------------------------------------------------
    -- 7 SÜTUNLU TAKVİM GRID'I
    -- -----------------------------------------------------

    local header_row = create_row()

    local week_rows = {}

    for week = 1, 6 do
        week_rows[week] = create_row()
    end

    local calendar_body = {
        header_row,

        week_rows[1],
        week_rows[2],
        week_rows[3],
        week_rows[4],
        week_rows[5],
        week_rows[6],

        layout = wibox.layout.fixed.vertical,
        spacing = 0
    }

    -- -----------------------------------------------------
    -- TAKVİM BUTONLARI
    -- -----------------------------------------------------

    btn_prev:buttons(gears.table.join(
        awful.button({ }, 1, function()

            current_month = current_month - 1

            if current_month < 1 then
                current_month = 12
                current_year = current_year - 1
            end

            text_calendar.update(
                current_month,
                current_year,
                btn_prev,
                btn_next,
                header_date,
                header_row,
                week_rows
            )
        end)
    ))

    btn_next:buttons(gears.table.join(
        awful.button({ }, 1, function()

            current_month = current_month + 1

            if current_month > 12 then
                current_month = 1
                current_year = current_year + 1
            end

            text_calendar.update(
                current_month,
                current_year,
                btn_prev,
                btn_next,
                header_date,
                header_row,
                week_rows
            )
        end)
    ))

    -- -----------------------------------------------------
    -- ÜST BAŞLIK
    -- -----------------------------------------------------

    local header_layout = wibox.widget {
        btn_prev,
        header_date,
        btn_next,

        layout = wibox.layout.align.horizontal
    }

    -- -----------------------------------------------------
    -- SON WIDGET
    -- -----------------------------------------------------

    local final_widget = wibox.widget {
        {
            header_layout,

            halign = "center",
            widget = wibox.container.place
        },

        {
            calendar_body,

            halign = "center",
            widget = wibox.container.place
        },

        layout = wibox.layout.fixed.vertical,
        spacing = 10
    }

    -- -----------------------------------------------------
    -- İLK GÜNCELLEME
    -- -----------------------------------------------------

    text_calendar.update(
        current_month,
        current_year,
        btn_prev,
        btn_next,
        header_date,
        header_row,
        week_rows
    )

    return final_widget
end


-- =========================================================
-- TAKVİMİ GÜNCELLE
-- =========================================================

function text_calendar.update(
    month,
    year,
    btn_prev,
    btn_next,
    header_date,
    header_row,
    week_rows
)

    local real_today = os.date("*t")

    local is_current_real_month =
        (month == real_today.month and year == real_today.year)

    local month_name =
        os.date(
            "%b",
            os.time {
                year = year,
                month = month,
                day = 1
            }
        )


    -- =====================================================
    -- ÜST BAŞLIK
    -- =====================================================

    btn_prev:set_markup(
        string.format(
            "<span font='%s' color='%s'>&lt;   </span>",
            FONT_BOLD,
            COLOR_OTHER
        )
    )

    btn_next:set_markup(
        string.format(
            "<span font='%s' color='%s'>   &gt;</span>",
            FONT_BOLD,
            COLOR_OTHER
        )
    )

    header_date:set_markup(
        string.format(
            "<span font='%s' color='%s'>%s - %02d - %d</span>",
            FONT_BOLD,
            COLOR_NORMAL,
            month_name,
            real_today.day,
            year
        )
    )


    -- =====================================================
    -- HAFTANIN GÜNLERİ
    -- =====================================================

    local days_names = {
        "su",
        "mo",
        "tu",
        "we",
        "th",
        "fr",
        "sa"
    }

    for i = 1, 7 do

        local color = COLOR_NORMAL

        if is_current_real_month and i == real_today.wday then
            color = COLOR_TODAY
        end

        header_row.children[i]:set_markup(
            string.format(
                "<span font='%s' color='%s'>%s</span>",
                FONT_BOLD,
                color,
                days_names[i]
            )
        )
    end


    -- =====================================================
    -- TAKVİM HESAPLARI
    -- =====================================================

    local first_day =
        os.date(
            "*t",
            os.time {
                year = year,
                month = month,
                day = 1
            }
        )

    local starting_wday = first_day.wday

    local days_in_prev =
        os.date(
            "*t",
            os.time {
                year = year,
                month = month,
                day = 0
            }
        ).day

    local days_in_curr =
        os.date(
            "*t",
            os.time {
                year = year,
                month = month + 1,
                day = 0
            }
        ).day


    -- =====================================================
    -- 42 HÜCRELİ TAKVİM VERİSİ
    -- =====================================================

    local day_grid = {}

    -- Önceki ay
    local prev_start =
        days_in_prev - starting_wday + 2

    for i = 1, starting_wday - 1 do

        table.insert(
            day_grid,
            {
                day = prev_start,
                color = COLOR_OTHER,
                bold = false
            }
        )

        prev_start = prev_start + 1
    end


    -- Mevcut ay
    for i = 1, days_in_curr do

        local is_today =
            is_current_real_month and i == real_today.day

        table.insert(
            day_grid,
            {
                day = i,
                color = is_today and COLOR_TODAY or COLOR_NORMAL,
                bold = is_today
            }
        )
    end


    -- Sonraki ay
    local next_day = 1

    while #day_grid < 42 do

        table.insert(
            day_grid,
            {
                day = next_day,
                color = COLOR_OTHER,
                bold = false
            }
        )

        next_day = next_day + 1
    end


    -- =====================================================
    -- 42 HÜCREYİ GRID'E YERLEŞTİR
    -- =====================================================

    for i = 1, 42 do

        local week = math.floor((i - 1) / 7) + 1
        local column = ((i - 1) % 7) + 1

        local cell = week_rows[week].children[column]
        local data = day_grid[i]

        local font = FONT_REGULAR

        if data.bold then
            font = FONT_BOLD
        end

        cell:set_markup(
            string.format(
                "<span font='%s' color='%s'>%2d</span>",
                font,
                data.color,
                data.day
            )
        )
    end
end


return text_calendar
