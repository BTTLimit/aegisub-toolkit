# VS Code 配置

三处，都在用户配置目录：

```
C:\Users\<用户名>\AppData\Roaming\Code\User\
├─ settings.json
└─ keybindings.json
```

## 关窗：最后一个标签就关掉整个窗口

默认行为是关掉最后一个编辑器后留下一个空窗口，还得再按一次 `Ctrl+W`。

`settings.json`：

```json
"window.closeWhenEmpty": true
```

`keybindings.json`（本目录下那份，直接抄）：

```json
{ "key": "ctrl+w",  "command": "workbench.action.closeWindow",
  "when": "groupEditorsCount == 1 && !multipleEditorGroups" },
{ "key": "ctrl+f4", "command": "workbench.action.closeWindow",
  "when": "groupEditorsCount == 1 && !multipleEditorGroups" }
```

条件很关键：**窗口只剩 1 个标签、且没有分屏**时，`Ctrl+W` 才是关窗口；有多个标签或分屏时仍然是关当前编辑器，不会误关。

## 自动保存

```json
"files.autoSave": "afterDelay"
```

默认延迟 1 秒。改字幕时开着它，Aegisub 那边用 `r` 重新加载就能看到改动。

## 自动换行：`Alt+Z`

VS Code 原生快捷键，**不需要任何配置**：`Alt+Z` 切换当前编辑器的"自动换行"（命令 `editor.action.toggleWordWrap`）。

记这一条纯粹是因为——长行字幕文本横向拖动太难受，但每次换机器都忘了这个键叫啥。

> 之前专门留了个只有文件名的空 txt 提醒自己，现在归到这里。
