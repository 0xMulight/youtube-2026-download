# YouTube 高画质视频下载指南（Windows / macOS）

一套基于 [yt-dlp](https://github.com/yt-dlp/yt-dlp)、[Deno](https://docs.deno.com/runtime/getting_started/installation/) 和 [FFmpeg](https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases) 的本地下载方案，支持下载 YouTube 最高画质 MP4 与按时间段截取片段，免改系统环境变量，开箱即用。

## 一、Windows 配置与下载

### 方式 A：使用一键脚本（推荐）

下载本仓库的 `setup-yt.ps1`，右键选择「使用 PowerShell 运行」（或在 PowerShell 中运行 `.\setup-yt.ps1`）。脚本会自动将 `yt-dlp.exe`、`deno.exe`、`ffmpeg.exe` 下载到桌面 `yt` 文件夹，如果检测到目录内有 Cookies 文件会自动加载。

### 方式 B：PowerShell 手动配置

按 `Win + S` 搜索打开 **Windows PowerShell**，复制整段命令粘贴回车，将组件下载到桌面 `yt` 文件夹（`ffmpeg` 约 190MB，等待光标重新出现即完成）：

```powershell
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
mkdir "$HOME\Desktop\yt" -Force | Out-Null
cd "$HOME\Desktop\yt"
Invoke-WebRequest "https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe" -OutFile "yt-dlp.exe"
Invoke-WebRequest "https://github.com/denoland/deno/releases/latest/download/deno-x86_64-pc-windows-msvc.zip" -OutFile "deno.zip"
Expand-Archive "deno.zip" -DestinationPath "." -Force
Invoke-WebRequest "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip" -OutFile "ffmpeg.zip"
Expand-Archive "ffmpeg.zip" -DestinationPath "." -Force
Copy-Item "ffmpeg-master-latest-win64-gpl\bin\ffmpeg.exe","ffmpeg-master-latest-win64-gpl\bin\ffprobe.exe" "." -Force
Remove-Item "deno.zip","ffmpeg.zip","ffmpeg-master-latest-win64-gpl" -Recurse -Force
$env:PATH = "$PWD;$env:PATH"
```

## 二、准备 YouTube Cookies（防风控必备）

使用代理节点下载时，建议配合本地导出的 Cookies 文件以确保稳定通过校验：

1. 在 Chrome 安装开源扩展 [Get cookies.txt LOCALLY](https://chromewebstore.google.com/detail/get-cookiestxt-locally/cclelndahbckbenkjhflpdbgdldlbecc?hl=zh-CN)（纯本地导出，源码见 [GitHub](https://github.com/kairi003/Get-cookies.txt-LOCALLY)）。
2. 打开已登录的 YouTube 页面，点击扩展图标并选择 **Export**，生成 `www.youtube.com_cookies.txt`。
3. 将该文件放到桌面 `yt` 文件夹内，执行下载：

```powershell
.\yt-dlp.exe --cookies www.youtube.com_cookies.txt -f "bv*+ba/b" --merge-output-format mp4 "https://www.youtube.com/watch?v=视频ID"
```

*下次重新打开 PowerShell 下载时，先切回目录并加载当前路径：*

```powershell
cd "$HOME\Desktop\yt"
$env:PATH = "$PWD;$env:PATH"
.\yt-dlp.exe --cookies www.youtube.com_cookies.txt -f "bv*+ba/b" --merge-output-format mp4 "https://www.youtube.com/watch?v=视频ID"
```

## 三、macOS 配置与下载

打开「终端」，通过 Homebrew 安装三个组件并直接下载到桌面：

```bash
brew install yt-dlp deno ffmpeg
cd ~/Desktop
yt-dlp --cookies www.youtube.com_cookies.txt -f "bv*+ba/b" --merge-output-format mp4 "https://www.youtube.com/watch?v=视频ID"
```

*如果本地网络未触发人机验证，可省略 `--cookies www.youtube.com_cookies.txt` 参数。*

## 四、常用命令速查

| 使用场景 | 命令（Windows 将 `yt-dlp` 换为 `.\yt-dlp.exe`） |
| :--- | :--- |
| 下载最高画质 MP4 | `yt-dlp --cookies www.youtube.com_cookies.txt -f "bv*+ba/b" --merge-output-format mp4 "视频链接"` |
| 只截取前 1 分钟片段 | `yt-dlp --cookies www.youtube.com_cookies.txt --download-sections "*00:00:00-00:01:00" --merge-output-format mp4 "视频链接"` |
| 截取任意时间段（如 01:20–02:45） | `yt-dlp --cookies www.youtube.com_cookies.txt --download-sections "*00:01:20-00:02:45" --merge-output-format mp4 "视频链接"` |
| 手动指定本地代理端口 | 在命令中加入 `--proxy http://127.0.0.1:7890`（按实际代理端口修改） |

## 官方组件来源

- [yt-dlp](https://github.com/yt-dlp/yt-dlp)
- [Deno](https://docs.deno.com/runtime/getting_started/installation/)
- [FFmpeg Windows 构建（BtbN）](https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases)
- [Get cookies.txt LOCALLY](https://github.com/kairi003/Get-cookies.txt-LOCALLY)