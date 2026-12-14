# Windows Terminal 双行提示符

在 Windows Terminal 里给 Windows PowerShell 和 CMD 配上同一套提示符。第一行用绿色标出 Shell、蓝色显示当前路径，第二行从黄色的 `>` 开始输入。目录再深，命令也能从左边开始写。

![PowerShell 和 CMD 效果示意](preview.svg)

提示符只用两个 Shell 自带的功能。字体和提示符可以分开安装。以下命令假设你已解压或克隆仓库，并在仓库根目录打开对应的 Shell。

## 先试用

在 Windows PowerShell 中运行下行命令。开头的点和空格都要保留，它们让函数在当前会话中生效。

```powershell
. .\powershell\prompt.ps1
```

在 CMD 中运行下面的脚本。

```bat
cmd\prompt.cmd
```

切换一次目录，检查第一行是否跟着变化。关闭标签页即可结束试用。如果你原先已配置过提示符，新窗口会继续使用原配置。

## 设置字体

1. 双击 [JetBrainsMonoNerdFont-Regular.ttf](fonts/JetBrainsMonoNerdFont-Regular.ttf)，点击「安装」。
2. 重新打开 Windows Terminal，按 `Ctrl+,`，进入「配置文件 → 默认值 → 外观」。
3. 将字体设为 `JetBrainsMono Nerd Font` 并保存。部分字体选择器显示短名 `JetBrainsMono NF`。如果单独为某个 Shell 设过字体，也要检查它的「外观」。

喜欢编辑 JSON 的话，把 [配置片段](terminal/settings.fragment.json) 中的 `font.face` 合并到已有的 `profiles.defaults`。下面是合并后的结构示例。保留你自己的 `profiles.list`、快捷键和其他设置，别用片段覆盖整个 `settings.json`。

```json
{
  "profiles": {
    "defaults": {
      "font": { "face": "JetBrainsMono Nerd Font" }
    }
  }
}
```

原配置没有指定字号或自定义配色。实际颜色会跟随终端配色方案。字体文件只含 Regular 字重，中文由系统回退字体显示。

## 让 PowerShell 每次启动都生效

在要使用的 PowerShell 中运行下面几行。Windows PowerShell 5.1 和 PowerShell 7 各有自己的 `$PROFILE`，两边都用就分别配置一次。

```powershell
if (!(Test-Path -LiteralPath $PROFILE)) {
    New-Item -ItemType File -Path $PROFILE -Force | Out-Null
}
Get-Content -Raw .\powershell\prompt.ps1
notepad.exe $PROFILE
```

将刚才打印的 [完整 prompt 函数](powershell/prompt.ps1) 复制到文件末尾并保存。如果已有 `function prompt`，先备份旧定义，再替换。重新打开标签页验证。这样设置后可以移动或删除仓库。

**可选的代理命令**　原配置里的 [proxy.ps1](powershell/proxy.ps1) 已单独保存。仅当本机有对应代理服务时才需要它。运行 `. .\powershell\proxy.ps1` 加载函数，`set-proxy` 会将当前进程的 HTTP、HTTPS 和 ALL_PROXY 变量指向本机 7897 端口，`unset-proxy` 会清除这些变量，不会恢复先前的值。

## PowerShell 灰色预测与 Tab 补全（可选）

输入命令时的语法配色和灰色预测由 **PSReadLine** 提供，与双行提示符独立工作。原机的 Windows PowerShell 5.1 优先加载了用户目录中的 PSReadLine 2.4.5，系统自带的版本是 2.0.0。在原机的 Windows Terminal 中，即使 `$PROFILE` 没有配置预测，2.4.5 也会默认根据历史命令（`History`）在光标后显示灰色建议（`InlineView`）。

试着执行一次 `Get-ChildItem -Force`，再输入 `Get-Ch`。如果出现灰色建议，在行尾按 `→` 就能接受。按 `Tab` 则会依次补全命令、参数或路径，无需先执行过这条命令。

| 快捷键 | 默认操作 |
| --- | --- |
| `→` | 在行尾接受整条预测 |
| `Tab` | 切换到下一个补全候选项 |
| `F2` | 在行内预测和列表预测之间切换 |
| `Ctrl+R` | 反向搜索历史命令 |

在交互式 PowerShell 中查看当前加载的版本、路径和预测设置。

```powershell
Get-Module PSReadLine | Select-Object Version, Path
Get-PSReadLineOption | Select-Object PredictionSource, PredictionViewStyle
```

如果只有旧版，想复现原机效果，可在 Windows PowerShell 中为当前用户安装 2.4.5。安装后重新打开标签页，再运行上面的命令核对。

```powershell
Install-Module PSReadLine -RequiredVersion 2.4.5 -Scope CurrentUser -Force
```

如果已显示 `History` 和 `InlineView`，无需修改配置。要固定这两项设置，可将以下几行加入 `$PROFILE`。

```powershell
Import-Module PSReadLine
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle InlineView
```

## 让 CMD 每次启动都生效

CMD 从环境变量 `PROMPT` 读取提示符。下面的命令在 **PowerShell** 里运行，写入当前用户的环境变量，无需管理员权限。先查看并记下原值，已有自定义设置时尤其要留意。

```powershell
[Environment]::GetEnvironmentVariable('PROMPT', 'User')
```

确认要替换后，执行下面两行。单引号能保留 CMD 的 `$` 转义符，最后一个空格用于分隔提示符和输入内容。

```powershell
$value = '$E[1F$E[1;32mCMD$E[0m $E[1;34m$P$E[0m$_$E[1;33m$G$E[0m '
[Environment]::SetEnvironmentVariable('PROMPT', $value, 'User')
```

完全退出 Windows Terminal，再从开始菜单打开 CMD。若仍看见旧提示符，注销 Windows 后重新登录。这个设置也会影响其他继承该用户变量的 CMD 窗口。

[原始 CMD 脚本](cmd/prompt.cmd) 和上面的值使用相同的格式。`$E` 表示 ESC，`$P` 是当前路径，`$_` 换行，`$G` 输出 `>`。开头的 `$E[1F` 会把光标移到上一行行首，用于收紧间距。**如果上一条输出被覆盖**，去掉开头的 `$E[1F` 再设置即可。

## 恢复原状

- **PowerShell**　从 `$PROFILE` 移除添加的函数和可选的 PSReadLine 配置，或还原之前备份的定义。删除配置会恢复模块的默认行为，灰色预测可能仍会出现。
- **CMD**　如果之前有用户级 `PROMPT`，用原值替换上文的 `$value` 并重新写入。如果之前没有，在 PowerShell 运行 `[Environment]::SetEnvironmentVariable('PROMPT', $null, 'User')`。重新启动终端。
- **字体**　在 Windows Terminal 的外观设置里恢复原字体。如不再使用，可在 Windows 的「设置 → 个性化 → 字体」中卸载。

## 字体来源

随仓库提供的文件直接取自原机，字体内部版本为 JetBrains Mono 2.304 / Nerd Fonts 3.5.0。来源项目为 [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) 和 [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts)。分发时请保留 [SIL Open Font License 1.1](fonts/OFL.txt) 和 [Nerd Fonts 许可说明](fonts/Nerd-Fonts-LICENSE.txt)。

SHA-256　`1767E08E6B207EB57C114E833B817E26C6A7625BBCF474E3B4DD0F73C10E5BDC`
