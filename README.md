# Aegisub 工作环境

做字幕时攒下来的一套**环境配置 + 自建脚本**：装什么、怎么配、有哪些自动化。

## 功能

- **转场关键帧**：按 `Alt+Shift+K` 检测当前视频的转场，生成关键帧文件并**自动载入** Aegisub（C# 程序，源码在 [`scene-keyframes/`](scene-keyframes/)）
- **Aegisub 自动脚本**：切换选中行注释、给选中行补 `\pos`、选中奇数行、卡拉 OK 函数库与热加载
- **mpv 预览配套**：帧号显示、按帧跳转、播完停在最后一帧、进度条悬停缩略图
- **周边小配置**：VS Code 最后一个标签关窗、`Alt+Z` 自动换行、Word 大纲升降级快捷键
- **环境笔记**：Aegisub 版本选择、Yutils、便携模式、快捷键表、一集字幕的流程

## 安装

### 1. Aegisub 脚本

把 `scripts/` 下的 `.lua` 拷进 Aegisub 的对应目录：

```
Aegisub\automation\
├─ autoload\   ← comment_selected / add_pos_to_selected / select_odd_rows / karaoke_utils_loader / scene_keyframes
└─ include\    ← karaoke_utils
```

重开 Aegisub，或按 `F1` 重新扫描。

### 2. 转场关键帧程序

```bash
cd scene-keyframes
build.cmd
```

用系统自带的 `csc.exe` 编译（不需要装 SDK），产物在 `bin\AegisubSceneKeyframes.exe`。
也可以直接从 [Releases](https://github.com/BTTLimit/aegisub-toolkit/releases) 下载编好的 exe。

然后：

```
Aegisub\automation\scene_keyframes\
├─ AegisubSceneKeyframes.exe
└─ config.ini
```

`config.ini` 里填 ffmpeg 路径（PATH 里有 ffmpeg 就不用改）。

### 3. mpv / VS Code / Word

见 [`mpv/`](mpv/)、[`vscode/`](vscode/)、[`word/`](word/) 各自的说明；大件（mpv 本体、预览包）不放仓库，按文档里的来源自己下。

## 使用

| 快捷键 | 作用 |
| --- | --- |
| `Alt+Shift+K` | 检测转场 → 生成关键帧 → 自动载入当前窗口 |
| `Alt+Shift+Z` | 切换选中行的注释状态 |
| `Alt+Shift+P` | 给选中行补 `\pos` 坐标 |
| `F1` | 重新扫描 `autoload`（加完脚本不用重启） |
| `F2` | 应用卡拉 OK 模板 |

## 参与程度

| 环节 | 谁做的 |
| --- | --- |
| 需求、方向、验收 | 用户 |
| 代码实现、文档、调试 | AI（DeepSeek Harness 会话） |

文档由 AI 整理；Lua 脚本与关键帧程序由 AI 写。关键帧程序的原版 exe 源码丢了，是用 ILSpy 反编译还原的，逻辑一行没改。

> 仓库的提交作者都是账号本人——AI 没有独立账号，所以参与程度只能这样说明，`git log` 里看不出来。

<details>
<summary>目录结构</summary>

| 位置 | 内容 |
| --- | --- |
| `scene-keyframes/` | 转场关键帧程序：C# 源码 + 编译脚本 + 配置 + 逆向记录 |
| `scripts/` | Aegisub 自动化 Lua 脚本 |
| `mpv/` | mpv 的 Lua 脚本与预览小窗说明 |
| `vscode/` | VS Code 按键配置 |
| `word/` | Word 大纲快捷键安装包 |
| `docs/` | 环境笔记：安装配置、mpv、脚本说明、一集流程 |

</details>

<details>
<summary>配套工具（在别的仓库）</summary>

| 用途 | 仓库 |
| --- | --- |
| 取色，输出 ASS 的 `HBBGGRR` | [ASSColorPicker](https://github.com/BTTLimit/ASSColorPicker) |
| 看字体 `name` 表、按家族名重命名 | [DumpFontNames](https://github.com/BTTLimit/DumpFontNames) |
| 检测字体属于哪个字符集 | [font-charset-checker](https://github.com/BTTLimit/font-charset-checker) |
| 把英文字体合进中文字体 | [font-merge](https://github.com/BTTLimit/font-merge) |

</details>

<details>
<summary>说明与许可</summary>

- 带 `script_author = "DeepSeek"` 的脚本是本仓库自写的；AI2ASS、Aegisub-Motion、Hyperdimensional Relocator、Yutils、uosc、thumbfast 都是第三方，只写用法。
- 路径按本机习惯写（`C:\Software\Aegisub\...`），换机器时按实际位置改。
- 大件（mpv 本体、预览包、字体、Aegisub 安装包）不入库。
- 许可：[MIT](LICENSE)

</details>
