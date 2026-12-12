script_name = "切换选中行注释"
script_description = "把选中行在普通行和注释行之间切换；再次按快捷键即可取消注释。"
script_author = "DeepSeek"
script_version = "1.2.0"

local function toggle_selected(subs, selected_lines)
    local indices = {}
    local all_comments = true

    -- 先收集选中的对白行，并判断是否全部已经是注释。
    for _, index in ipairs(selected_lines) do
        local line = subs[index]
        if line and line.class == "dialogue" then
            indices[#indices + 1] = index
            if not line.comment then
                all_comments = false
            end
        end
    end

    if #indices == 0 then
        aegisub.set_status_text("没有选中的对白行。")
        return
    end

    -- 全部是注释 -> 取消注释；否则（包含普通行或混合选择）-> 全部改为注释。
    local make_comment = not all_comments
    local changed = 0

    for _, index in ipairs(indices) do
        local line = subs[index]
        if line.comment ~= make_comment then
            line.comment = make_comment
            subs[index] = line
            changed = changed + 1
        end
    end

    if changed == 0 then
        aegisub.set_status_text("选中的行已经是目标状态。")
        return
    end

    if make_comment then
        aegisub.set_undo_point("将选中行改为注释")
        aegisub.set_status_text(string.format("已将 %d 行改为注释。", changed))
    else
        aegisub.set_undo_point("取消选中行注释")
        aegisub.set_status_text(string.format("已取消 %d 行的注释。", changed))
    end
end

aegisub.register_macro(
    "切换选中行注释",
    "把选中行在普通行和注释行之间切换；再次按快捷键即可取消注释。",
    toggle_selected
)
