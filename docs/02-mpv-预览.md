# mpv.net 预览环境

做字幕时的"看片 + 对轴"环节全靠 mpv.net。配置分散在 `mpv.conf`、`script-opts\`、`scripts\` 三个地方，换机器容易漏。

配置文件位置（安装版）：

```
C:\Users\<用户名>\AppData\Roaming\mpv.net\
├─ mpv.conf
├─ input.conf
├─ scripts\
└─ script-opts\
```

装法见 VCB-Studio 的教程；下面是**装完之后要补的东西**。

## 显示帧序号

`script-opts\stats.conf`：

```ini
show_frame_info=yes
```

重开 mpv.net，按 `T` 出统计信息，里头带当前帧号。

## 跳转到指定帧

`Shift+Ctrl+F`，输入帧号或时间码。这个快捷键由 `mpv/frame-seek.lua` 提供，放到 `scripts\` 里即可。

## 常用 input.conf 改动

| 按键 | 命令 | 说明 |
| --- | --- | --- |
| `r` | `sub-reload` | 改完字幕回 mpv 按 `r` 重新加载，不用重开 |

> 改 `input.conf` / `mpv.conf` 之后 **mpv 必须重启**才生效。

## 窗口缩放保持比例

`mpv.conf`：

```ini
keepaspect-window = yes
```

## 色彩管理：默认别开

除非**明确知道显示器做过适配**，否则不要开 icc 校色。参见 VCB-Studio 的说明。

## 进度条预览小窗（uosc + thumbfast）

鼠标悬停进度条时弹出缩略图小窗。组成：

- **uosc 5.13.0** —— 负责进度条与界面
- **thumbfast**（修补版）—— 负责抓帧
- 一个自愈补丁：thumbfast 的临时帧缓存出问题时自动重建

### 前置条件

- Windows 10/11，装好 **mpv.net 7.x**（在 7.1.2.0 上验证）
- **一个独立版 `mpv.exe`**（0.40+，在 0.42 上验证）

thumbfast 是拿 `mpv.exe` 另起一个进程抓帧的，**不能用 `mpvnet.exe` 代替**。把 `mpv.7z` 解到 mpv.net 同级的目录就行。

### 安装

```powershell
.\install.ps1 -MpvPath "D:\Tools\mpv\mpv.exe"
```

`mpv.exe` 在常见位置（`C:\Program Files\mpv`、scoop 等）时可以省略 `-MpvPath`，直接 `.\install.ps1`。

装完**完全退出并重开 mpv.net**，鼠标悬停进度条即可。

> 说明文档见 `mpv/预览小窗说明.md`（从安装包里复制出来的原文）。

## 多开窗口 / 播完不乱跳

默认行为是：视频播完自动跳到播放列表里的下一个。做字幕时要的是"停在最后一帧"。

### mpv.conf 追加

```ini
# 播完当前视频后停在最后一帧，不自动跳到播放列表里的下一个文件
# always = 对播放列表中的每个文件都生效；yes 只对最后一个文件生效
keep-open=always
keep-open-pause=yes
```

### 放脚本

把 `mpv/eof-cleanup.lua` 放进 `scripts\`。

它解决 `keep-open=always` 带来的副作用：停在最后一帧退出后，mpv 会把这个文件记成"已看到结尾"，下次打开直接跳到最后一帧。脚本在 `eof-reached` 时删掉该文件的 `watch_later` 记录、临时关掉 `save-position-on-quit`，打开新文件时再恢复。

- 只有**播放到文件末尾**才清；看一半正常退出的仍然记进度。
- 配合多开：每个窗口独立一份播放状态，互不干扰。

## 其它

- 查找命令：[mpv 命令列表](https://mpv.io/manual/master/#list-of-input-commands)
- 桌面图标位置记不住的话用 DesktopOK 存一份布局
