-- eof-cleanup.lua
-- 配合 keep-open=always 使用：视频播完、画面停在最后一帧时，
-- 删除该文件的 watch_later 进度记录，并临时关闭 save-position-on-quit，
-- 避免下次打开同一个文件时直接定位到结尾（那样会立刻停在最后一帧）。
--
-- 说明：
--   * 只有“播放到文件末尾（eof-reached）”才会清除记录；
--     看到一半正常退出的视频仍然会记住进度。
--   * 打开新文件（file-loaded）时恢复 save-position-on-quit。

local mp = require 'mp'

local function set_save(enabled)
    mp.set_property_bool("save-position-on-quit", enabled)
end

-- eof-reached 变成 true 表示播放到了文件结尾（keep-open 让文件保持加载状态，
-- 此时 mpv 不会发 end-file 事件，所以要观察这个属性）。
mp.observe_property("eof-reached", "bool", function(_, reached)
    if reached then
        set_save(false)
        pcall(mp.command, "delete-watch-later-config")
    end
end)

mp.register_event("file-loaded", function()
    set_save(true)
end)
