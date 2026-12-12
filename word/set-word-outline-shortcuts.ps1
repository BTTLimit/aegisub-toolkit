<#
  Word「大纲级别」快捷键（写入 Normal.dotm 的自定义键，重启 Word 后生效）

    Alt + →   降低这一行的大纲级别   -> 内置命令 OutlineDemote
    Alt + ←   提升这一行的大纲级别   -> 内置命令 OutlinePromote
    Alt + ↓   设为「正文文本」级      -> 应用样式 █正文（可用 -BodyStyle 换）

  说明：Word 原生的降级/提升命令本身就是套用上/下一级标题样式，所以
  Alt+→/← 时外观跟着变。想让外观不变，需要把文档里的「标题 1~9」样式改成
  和正文一致（见 edit_docx.py）。

  用法（Word 必须完全退出；不需要管理员权限）：
    powershell -ExecutionPolicy Bypass -File .\set-word-outline-shortcuts.ps1
    powershell -ExecutionPolicy Bypass -File .\set-word-outline-shortcuts.ps1 -Remove
    powershell -ExecutionPolicy Bypass -File .\set-word-outline-shortcuts.ps1 -BodyStyle 正文

  换新机器：把本文件（set-word-outline-shortcuts.ps1）拷过去，装好 Word，
  完全退出 Word 后运行上面第一条即可；也可以在资源管理器里双击同目录的
  「安装-Word大纲快捷键.bat」。

  实测环境：Microsoft 365 Word 16.0.20527 x64。该版本 KeyBindings.Add 在 IDispatch
  上的参数顺序是 (KeyCategory, Command, KeyCode)，与 VBA 文档相反，脚本两种都试。
#>
[CmdletBinding()]
param(
    [switch]$Remove,
    # Alt+↓ 要应用的「回正文」样式名。默认是字幕文档里的 █正文；
    # 普通文档没有这个样式时，用 -BodyStyle 正文
    [string]$BodyStyle = '█正文'
)

$ErrorActionPreference = 'Stop'

$template = Join-Path $env:APPDATA 'Microsoft\Templates\Normal.dotm'
if (-not (Test-Path $template)) { throw "找不到 Normal.dotm：$template" }

$wdKeyCategoryCommand = 1
$wdKeyCategoryStyle   = 5

function Test-WriteLocked([string]$path) {
    try {
        $fs = [System.IO.File]::Open($path, 'Open', 'Write', 'ReadWrite')
        $fs.Close()
        return $false
    } catch { return $true }
}

$running = @(Get-Process WINWORD -ErrorAction SilentlyContinue)
if ($running.Count -gt 0 -or (Test-WriteLocked $template)) {
    Write-Host "[错误] Word 仍在运行，请先完全退出 Word 再运行本脚本。" -ForegroundColor Red
    Write-Host "       当前 WINWORD 进程：$($running.Id -join ', ')"
    exit 2
}

$bak = "$template.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
Copy-Item $template $bak -Force
Write-Host "已备份 Normal.dotm -> $bak" -ForegroundColor DarkGray

function Get-BoundCommand($kb, [int]$code) {
    try { $b = $kb.Key($code); if ($b) { return [string]$b.Command } } catch { }
    return ''
}

function Add-Binding($kb, [int]$code, [int]$category, [string]$command) {
    try { $kb.Add($category, $command, $code) | Out-Null; return } catch { }
    $kb.Add($code, $category, $command) | Out-Null   # 兜底：VBA 文档顺序
}

$word = New-Object -ComObject Word.Application
$word.Visible = $false
$word.DisplayAlerts = 0
try {
    $ctx = $word.NormalTemplate
    $word.CustomizationContext = $ctx
    # Alt+↓ 应用的样式：字幕文档里是 █正文（正文 + wordWrap=0 + 段后 20），
    # 没有这个样式的文档可用 -BodyStyle 正文 换成普通「正文」。
    $normalStyle = $BodyStyle

    $bindings = @(
        [pscustomobject]@{ Code = 1063; Category = $wdKeyCategoryCommand; Command = 'OutlineDemote';  Label = 'Alt+→ 降低大纲级别' }
        [pscustomobject]@{ Code = 1061; Category = $wdKeyCategoryCommand; Command = 'OutlinePromote'; Label = 'Alt+← 提升大纲级别' }
        [pscustomobject]@{ Code = 1064; Category = $wdKeyCategoryStyle;   Command = $normalStyle;     Label = 'Alt+↓ 设为正文文本' }
    )

    foreach ($b in $bindings) {
        $current = Get-BoundCommand $word.KeyBindings $b.Code
        if ($Remove) {
            if ($current) {
                try { $word.KeyBindings.Key($b.Code).Clear() } catch { }
                Write-Host ("  已移除 {0}（原绑定 {1}）" -f $b.Label, $current)
            } else {
                Write-Host ("  跳过 {0}（未绑定）" -f $b.Label)
            }
        } elseif ($current -eq $b.Command) {
            Write-Host ("  已存在 {0}，无需重复写入" -f $b.Label)
        } else {
            if ($current) { Write-Host ("  {0} 原绑定为 '{1}'，将覆盖" -f $b.Label, $current) -ForegroundColor Yellow }
            Add-Binding $word.KeyBindings $b.Code $b.Category $b.Command
            Write-Host ("  已写入 {0} -> {1}" -f $b.Label, $b.Command) -ForegroundColor Green
        }
    }
    $ctx.Save()
    $verifyBindings = $bindings
} finally {
    try { $word.Quit() } catch { }
    [void][Runtime.InteropServices.Marshal]::ReleaseComObject($word)
}

$deadline = (Get-Date).AddSeconds(20)
while ((Get-Process WINWORD -ErrorAction SilentlyContinue) -and (Get-Date) -lt $deadline) { Start-Sleep -Milliseconds 300 }

if (-not (Get-Process WINWORD -ErrorAction SilentlyContinue)) {
    $verify = New-Object -ComObject Word.Application
    $verify.Visible = $false
    $verify.DisplayAlerts = 0
    try {
        $verify.CustomizationContext = $verify.NormalTemplate
        $found = @{}
        foreach ($kb in $verify.KeyBindings) { $found[[int]$kb.KeyCode] = [string]$kb.Command }
        Write-Host "`n磁盘回读校验：" -ForegroundColor Cyan
        foreach ($b in $verifyBindings) {
            if ($found.ContainsKey($b.Code)) { Write-Host ("  {0} -> {1}" -f $b.Label, $found[$b.Code]) }
            else { Write-Host ("  {0} -> 未找到" -f $b.Label) -ForegroundColor Yellow }
        }
    } finally {
        try { $verify.Quit() } catch { }
        [void][Runtime.InteropServices.Marshal]::ReleaseComObject($verify)
    }
}

if ($Remove) { Write-Host "`n已卸载，重启 Word 后 Alt+←/→ 恢复为后退/前进。" -ForegroundColor Green }
else { Write-Host "`n完成。重启 Word 后生效。" -ForegroundColor Green }
