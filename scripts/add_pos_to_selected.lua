-- 给选中的字幕行补上 \pos 坐标
-- 只处理还没有 \pos / \move 的对白行（注释行也属于对白行）。
-- 坐标按“当前样式对齐方式 + 有效边距”反推默认位置：
--   x: 左 = MarginL；中 = (PlayResX + MarginL - MarginR) / 2；右 = PlayResX - MarginR
--   y: 上 = MarginV；中 = PlayResY / 2；下 = PlayResY - MarginV
-- 这样加上 \pos 后，行的视觉位置与不加时一致。

script_name = "给选中行添加 pos 坐标"
script_description = "给选中的、还没有 \\pos 的字幕行按当前对齐和边距补上 \\pos 坐标；已有 \\pos 或 \\move 的行保持不变。"
script_author = "DeepSeek"
script_version = "1.0.0"

local MACRO_NAME = "给选中行添加 pos 坐标"
local UNDO_NAME = "给选中行添加 pos 坐标"

-- SSA 旧式 \a 对齐值到 ASS \an 对齐值的映射。
local LEGACY_ALIGN = {
    [1] = 1, [2] = 2, [3] = 3,
    [5] = 7, [6] = 8, [7] = 9,
    [9] = 4, [10] = 5, [11] = 6,
}

local function round_coord(value)
    return math.floor(value + 0.5)
end

-- 找出文本里最后一个 \an 或 \a 标签，返回等效的 ASS 对齐值（1-9）。
-- 没有覆盖标签时返回 nil，由调用方回退到样式对齐。
local function last_override_alignment(text)
    local result = nil
    for block in text:gmatch("{(.-)}") do
        local init = 1
        while true do
            local start_pos, end_pos, digits = block:find("\\an?%s*(%d+)", init)
            if not start_pos then break end

            local value = tonumber(digits)
            if block:sub(start_pos + 2, start_pos + 2) == "n" then
                if value and value >= 1 and value <= 9 then
                    result = value
                end
            else
                local mapped = LEGACY_ALIGN[value]
                if mapped then
                    result = mapped
                end
            end

            init = end_pos + 1
        end
    end
    return result
end

-- 检查所有覆盖块里是否已有 \pos 或 \move。
local function scan_positioning(text)
    local has_pos, has_move = false, false
    for block in text:gmatch("{(.-)}") do
        if not has_pos and block:find("\\pos%s*%(") then
            has_pos = true
        end
        if not has_move and block:find("\\move%s*%(") then
            has_move = true
        end
    end
    return has_pos, has_move
end

-- 把 \pos 放到第一个覆盖块末尾（在 \r 等重置标签之后），
-- 没有覆盖块就新建一个。
local function insert_pos_tag(text, x, y)
    local tag = string.format("\\pos(%d,%d)", x, y)

    if text:sub(1, 1) == "{" then
        local close = text:find("}", 2, true)
        if close then
            return text:sub(1, close - 1) .. tag .. text:sub(close)
        end
    end

    return "{" .. tag .. "}" .. text
end

local function effective_margin(line, style, key)
    local override = line["margin_" .. key]
    if override and override > 0 then
        return override
    end

    local value = style["margin_" .. key]
    if not value and key == "b" then
        value = style.margin_t
    elseif not value and key == "t" then
        value = style.margin_b
    end
    return value or 0
end

local function compute_position(align, res_x, res_y, margin_l, margin_r, margin_t, margin_b)
    local horizontal = (align - 1) % 3 -- 0 左，1 中，2 右
    local vertical = math.floor((align - 1) / 3) -- 0 下，1 中，2 上

    local x
    if horizontal == 0 then
        x = margin_l
    elseif horizontal == 1 then
        x = (res_x + margin_l - margin_r) / 2
    else
        x = res_x - margin_r
    end

    local y
    if vertical == 2 then
        y = margin_t
    elseif vertical == 1 then
        y = res_y / 2
    else
        y = res_y - margin_b
    end

    return round_coord(x), round_coord(y)
end

local function collect_styles(subs)
    local styles = {}
    for index = 1, #subs do
        local line = subs[index]
        if line and line.class == "style" and line.name then
            styles[line.name] = line
        end
    end
    return styles
end

local function get_resolution(subs)
    local ok, res_x, res_y = pcall(function()
        return subs.script_resolution()
    end)
    if ok and res_x and res_y and res_x > 0 and res_y > 0 then
        return res_x, res_y
    end

    local header_ok, header = pcall(function()
        return subs.header
    end)
    if header_ok and header then
        res_x = tonumber(header.playresx) or 0
        res_y = tonumber(header.playresy) or 0
        if res_x > 0 and res_y > 0 then
            return res_x, res_y
        end
    end

    return nil
end

local function add_pos(subs, selected_lines)
    if not selected_lines or #selected_lines == 0 then
        aegisub.set_status_text("没有选中的字幕行。")
        return
    end

    local res_x, res_y = get_resolution(subs)
    if not res_x then
        aegisub.set_status_text("无法获取脚本分辨率（PlayResX/PlayResY），未修改。")
        return
    end

    local styles = collect_styles(subs)
    local changed = 0
    local skipped_pos = 0
    local skipped_move = 0
    local skipped_style = 0

    for _, index in ipairs(selected_lines) do
        local line = subs[index]
        if line and line.class == "dialogue" then
            local text = line.text or ""
            local has_pos, has_move = scan_positioning(text)

            if has_pos then
                skipped_pos = skipped_pos + 1
            elseif has_move then
                skipped_move = skipped_move + 1
            else
                local style = styles[line.style]
                if not style then
                    skipped_style = skipped_style + 1
                else
                    local align = last_override_alignment(text)
                    if not align then
                        align = tonumber(style.align) or tonumber(style.alignment) or 2
                    end
                    if align < 1 or align > 9 then
                        align = LEGACY_ALIGN[align] or 2
                    end

                    local margin_l = effective_margin(line, style, "l")
                    local margin_r = effective_margin(line, style, "r")
                    local margin_t = effective_margin(line, style, "t")
                    local margin_b = effective_margin(line, style, "b")

                    local x, y = compute_position(
                        align, res_x, res_y, margin_l, margin_r, margin_t, margin_b
                    )

                    line.text = insert_pos_tag(text, x, y)
                    subs[index] = line
                    changed = changed + 1
                end
            end
        end
    end

    if changed == 0 then
        if skipped_style > 0 then
            aegisub.set_status_text(string.format(
                "选中的行里有 %d 行找不到对应样式，未修改。", skipped_style
            ))
        elseif skipped_pos + skipped_move > 0 then
            aegisub.set_status_text("选中的行都已有 \\pos 或 \\move，未修改。")
        else
            aegisub.set_status_text("没有可处理的字幕行。")
        end
        return
    end

    aegisub.set_undo_point(UNDO_NAME)

    local parts = { string.format("已给 %d 行添加 \\pos", changed) }
    if skipped_pos > 0 then
        parts[#parts + 1] = string.format("%d 行已有 \\pos", skipped_pos)
    end
    if skipped_move > 0 then
        parts[#parts + 1] = string.format("%d 行已有 \\move", skipped_move)
    end
    if skipped_style > 0 then
        parts[#parts + 1] = string.format("%d 行找不到样式", skipped_style)
    end
    aegisub.set_status_text(table.concat(parts, "；") .. "。")
end

aegisub.register_macro(MACRO_NAME, script_description, add_pos)
