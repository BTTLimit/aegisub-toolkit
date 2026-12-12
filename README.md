# Aegisub 工作环境

把做字幕时攒下来的**环境配置**和**自建小脚本**整理成一套能照着复现的东西——换机器时不用再回忆"那个快捷键是怎么设的"。

代码部分很少，主要是「怎么配」。工具本体在别的仓库，这里放索引和配置。

## 目录

| 位置 | 内容 |
| --- | --- |
| [docs/01-安装与配置.md](docs/01-安装与配置.md) | Aegisub 版本、Yutils、便携模式、快捷键、字体与取色 |
| [docs/02-mpv-预览.md](docs/02-mpv-预览.md) | mpv.net 配置：帧信息、跳帧、进度条预览小窗、多开 |
| [docs/03-脚本说明.md](docs/03-脚本说明.md) | 每个自建脚本干什么、装哪、绑什么快捷键 |
| [docs/04-工作流程.md](docs/04-工作流程.md) | 一集字幕从建文件到出成品的过程 |
| `scripts/` | Aegisub 自动化脚本（Lua） |
| `mpv/` | mpv 用的 Lua 脚本 |
| `word/` | Word 大纲快捷键安装包 |
| `vscode/` | VS Code 按键配置 |

## 配套工具（在别的仓库）

| 用途 | 仓库 |
| --- | --- |
| 取色，输出 ASS 的 `HBBGGRR` | [ASSColorPicker](https://github.com/BTTLimit/ASSColorPicker) |
| 看字体 `name` 表、按家族名重命名 | [DumpFontNames](https://github.com/BTTLimit/DumpFontNames) |
| 检测字体属于哪个字符集 | [font-charset-checker](https://github.com/BTTLimit/font-charset-checker) |
| 把英文字体合进中文字体 | [font-merge](https://github.com/BTTLimit/font-merge) |

## 说明

- 脚本里凡带 `script_author = "DeepSeek"` 的是这边写的；`AI2ASS`、`Aegisub-Motion`、`Hyperdimensional Relocator`、`Yutils`、`uosc`、`thumbfast` 都是第三方，只写用法，不复制代码。
- 路径按本机习惯写（`C:\Software\Aegisub\...`），换机器时按你放的位置改。
- 大件（mpv 本体、预览包、字体、Aegisub 安装包）不放仓库，见各篇里的来源链接。

## 许可

文档与本仓库脚本 [MIT](LICENSE)。
