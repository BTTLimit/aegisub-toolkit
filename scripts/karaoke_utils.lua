-- karaoke_utils.lua
-- 卡拉OK模板辅助函数库（Aegisub Automation 4 / Karaoke Templater）
--
-- 放置位置：
--   ?user/automation/include/karaoke_utils.lua
--   或 ?data/automation/include/karaoke_utils.lua
--
-- 由 utils-auto4.lua 加载：
--   include("karaoke_utils.lua")
--   random_move_tag = karaoke_utils.random_move_tag
--
-- 在卡拉OK模板里调用：
--   template char: {\an5!_G.random_move_tag($x,$y,120,$start,$end)!}
--
-- 这个文件只负责“生成 ASS 标签字符串”，不会直接修改字幕对象。
-- 模板表达式运行在 Karaoke Templater 的沙箱里，只有 _G 能访问全局，
-- 所以模板里要写 _G.random_move_tag。
--
-- 以后新增的函数统一挂在 karaoke_utils 表上，避免把很多名字散到全局。

local M = {}

-- 随机种子只初始化一次。
-- 如果每次调用 random_move_tag 都重新 randomseed，连续生成的字符可能
-- 得到相同或高度重复的随机序列，运动看起来就不随机了。
local seeded = false

local function ensure_seed()
    if not seeded then
        math.randomseed(os.time() + math.floor(os.clock() * 1000))
        seeded = true
    end
end

-- 生成一个随机 \move 标签。
--
-- 参数：
--   x, y       : 基准坐标，通常是模板里的 $x、$y（字符中心）
--   radius     : 最大随机偏移，单位像素；0 表示位置完全固定
--   start_time : 动画开始时间，毫秒，相对当前行开始（模板里的 $start）
--   end_time   : 动画结束时间，毫秒，相对当前行开始（模板里的 $end）
--
-- 返回：
--   字符串，例如 "\\move(680,404,597,241,0,1000)"
--   注意：返回内容不含外层花括号，模板里要自己写成 {\an5...}。
--
-- 坐标计算：
--   起点 = (x + 随机偏移, y + 随机偏移)
--   终点 = (x + 另一个随机偏移, y + 另一个随机偏移)
--   所以每个字会从原位置附近出发，移动到原位置附近的另一个随机点。
--
-- 为什么先 +0.5 再 floor：
--   这是常用的“四舍五入”写法；math.floor 本身只向下取整。
function M.random_move_tag(x, y, radius, start_time, end_time)
    ensure_seed()

    -- 模板变量可能是字符串（例如 "640"），所以统一转成数字。
    x = tonumber(x) or 0
    y = tonumber(y) or 0
    radius = math.floor(tonumber(radius) or 0)
    start_time = math.floor(tonumber(start_time) or 0)
    end_time = math.floor(tonumber(end_time) or 0)

    -- 返回 [-radius, radius] 内的随机整数偏移。
    -- radius 为 0 或负数时不做随机偏移。
    local function offset()
        if radius <= 0 then
            return 0
        end
        return math.random(-radius, radius)
    end

    -- 起点和终点分别随机，因此每个字的运动方向和距离都不同。
    local x1 = math.floor(x + offset() + 0.5)
    local y1 = math.floor(y + offset() + 0.5)
    local x2 = math.floor(x + offset() + 0.5)
    local y2 = math.floor(y + offset() + 0.5)

    -- ASS 的 \move 参数顺序是：
    --   \move(x1, y1, x2, y2, t1, t2)
    -- t1/t2 是相对行开始的时间，单位毫秒。
    return string.format("\\move(%d,%d,%d,%d,%d,%d)",
        x1, y1, x2, y2, start_time, end_time)
end

-- 同时设置全局名和返回值：
--   - include 之后可以直接使用 karaoke_utils.xxx
--   - require("karaoke_utils") 会拿到这里 return 的 M
-- 这样 include 和 require 两种加载方式都兼容。
karaoke_utils = M
return M
