script_name = "选中奇数行"
script_description = "在已选中的字幕行中，选中第 1、3、5… 行。"
script_author = "DeepSeek"
script_version = "3.1.0"

-- 按字幕网格顺序整理当前选中的对白行。
-- 只保留合法的 dialogue 行（Comment 也属于 dialogue 类）。
local function collect_selected(subs, selected_lines)
    local indices = {}

    for _, index in ipairs(selected_lines or {}) do
        local line = subs[index]
        if line and line.class == "dialogue" then
            indices[#indices + 1] = index
        end
    end

    table.sort(indices)
    return indices
end

-- 在“当前已选中的行”里取第 1、3、5… 个，而不是在整个字幕文件里取。
local function select_odd(subs, selected_lines, active_line)
    local indices = collect_selected(subs, selected_lines)

    if #indices == 0 then
        aegisub.set_status_text("没有选中的字幕行。")
        return nil
    end

    local chosen = {}
    for position = 1, #indices, 2 do
        chosen[#chosen + 1] = indices[position]
    end

    -- Aegisub 要求返回的当前行必须包含在新的选择中。
    -- 如果原来的当前行仍然被选中，就保留它；否则使用第一个选中的行。
    local new_active = chosen[1]
    if active_line then
        for _, index in ipairs(chosen) do
            if index == active_line then
                new_active = active_line
                break
            end
        end
    end

    aegisub.set_status_text(string.format(
        "已在 %d 个选中行中选中 %d 个奇数行。",
        #indices, #chosen
    ))
    return chosen, new_active
end

aegisub.register_macro(
    "选中奇数行",
    "在已选中的字幕行中，选中第 1、3、5… 行。",
    select_odd
)
