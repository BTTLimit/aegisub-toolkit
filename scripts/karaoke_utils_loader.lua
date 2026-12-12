-- 独立加载卡拉OK函数库，避免修改 Aegisub 自带的 utils-auto4.lua。
-- Aegisub 升级时可能覆盖 utils-auto4.lua；这个加载器放在 autoload 里，
-- 升级后仍然可以提供 random_move_tag 和 reload_karaoke_utils()。
script_name = "卡拉OK函数库加载器"
script_description = "加载 karaoke_utils.lua，并提供 reload_karaoke_utils() 供模板热更新。"
script_author = "DeepSeek"
script_version = "1.0.0"

local function load_karaoke_utils()
    include("karaoke_utils.lua")
    random_move_tag = karaoke_utils.random_move_tag
end

function reload_karaoke_utils()
    load_karaoke_utils()
end

load_karaoke_utils()
