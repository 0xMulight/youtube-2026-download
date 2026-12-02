# YouTube 2026 免折腾下载方案（Windows 免 winget / macOS）

2025 年底到 2026 年，YouTube 全面收紧了反爬与签名校验，很多旧工具直接失效：

- **[Cobalt](https://github.com/imputnet/cobalt/issues/1356)** 主站已被 YouTube 封死代理请求，无法下载 YouTube 视频。
- **[yt-dlp](https://github.com/yt-dlp/yt-dlp/issues/15012)** 裸跑会触发 `HTTP 403` 或掉画质，现在必须配合外部 JavaScript 运行时（默认 **Deno 2.3.0+** 或 Node.js 22+）才能解开 YouTube 签名。
- 不少 Windows（精简版、LTSC、Server 等）没有自带 `winget`，照搬网上的 `winget install` 命令会直接报错。

本仓库整理了一套**不依赖 `winget`、不改系统环境变量**的开箱即用方案，把 `yt-dlp`、`Deno` 和 `FFmpeg` 三个官方二进制文件统一放到桌面的 `yt` 文件夹里直接跑。

## 一、Windows 一键配置（免 winget）

### 方式 A：直接运行本仓库脚本

下载本仓库的 `setup-yt.ps1`，右键选择「使用 PowerShell 运行」（或在 PowerShell 里执行 `.\setup-yt.ps1`），脚本会自动把最新官方组件下到桌面 `yt` 文件夹，并提示输入 YouTube 链接开始下载。

### 方式 B：手动粘贴到 PowerShell

按 `Win + S` 搜索并打开 **Windows PowerShell**，整段复制粘贴后回车（`ffmpeg` 约 190MB，耐心等几十秒到光标重新出现即可）：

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

接着在同一窗口里执行下载（把链接替换成你要下的视频）：

```powershell
.\yt-dlp.exe -f "bv*+ba/b" --merge-output-format mp4 "https://www.youtube.com/watch?v=视频ID"
```

*下次重新打开 PowerShell 下载时，先切回该目录并临时加载当前目录到 PATH：*

```powershell
cd "$HOME\Desktop\yt"
$env:PATH = "$PWD;$env:PATH"
.\yt-dlp.exe -f "bv*+ba/b" --merge-output-format mp4 "https://www.youtube.com/watch?v=视频ID"
```

## 二、macOS 一键配置

打开「终端」，用 Homebrew 一次装齐三个组件（如已安装先执行 `brew upgrade yt-dlp deno`）：

```bash
brew install yt-dlp deno ffmpeg
cd ~/Desktop
yt-dlp -f "bv*+ba/b" --merge-output-format mp4 "https://www.youtube.com/watch?v=视频ID"
```

## 三、常用高频命令

### 1. 只截取高光片段（适合发 X / 剪辑素材）

比如只下载前 1 分钟（`00:00:00` 到 `00:01:00`）：

```bash
yt-dlp --download-sections "*00:00:00-00:01:00" --merge-output-format mp4 "https://www.youtube.com/watch?v=视频ID"
```

### 2. 绕过人机验证（带本机浏览器 Cookies）

共享代理/机场 IP 容易触发 `Sign in to confirm you're not a bot`，加上浏览器登录态即可（用 Edge 把 `chrome` 改为 `edge`；Windows 运行前建议先关闭浏览器窗口）：

```bash
yt-dlp --cookies-from-browser chrome -f "bv*+ba/b" --merge-output-format mp4 "https://www.youtube.com/watch?v=视频ID"
```

### 3. 终端未自动走代理时手动指定端口

将 `7890` 替换为你代理软件的本地 HTTP 端口（常见为 `7890` 或 `10809`）：

```bash
yt-dlp --proxy http://127.0.0.1:7890 -f "bv*+ba/b" --merge-output-format mp4 "https://www.youtube.com/watch?v=视频ID"
```

## 四、常见问题排查

| 报错现象 | 常见原因 | 解决方法 |
| :--- | :--- | :--- |
| `HTTP Error 403` 或画质缺失 | 缺少 Deno 或 `yt-dlp` 版本过旧 | 确认 `deno.exe` 在同目录且已加入 PATH，更新至[最新稳定版 yt-dlp](https://github.com/yt-dlp/yt-dlp/releases) |
| `Sign in to confirm you're not a bot` | 代理 IP 被 YouTube 风控 | 加 `--cookies-from-browser chrome`（或用浏览器插件导出 `cookies.txt` 配 `--cookies cookies.txt`） |
| 卡住不动 / 连接超时 | 命令行未走系统代理 | 命令中手动加 `--proxy http://127.0.0.1:端口` |
| 下载成 `.webm` 或音画分离 | 缺少 `ffmpeg.exe` / `ffprobe.exe` | 确保 `ffmpeg.exe` 和 `ffprobe.exe` 与 `yt-dlp.exe` 放在同一目录 |

## 依赖组件官方来源

- [yt-dlp 官方仓库](https://github.com/yt-dlp/yt-dlp)
- [Deno 官方安装文档](https://docs.deno.com/runtime/getting_started/installation/)
- [FFmpeg Windows 官方构建（BtbN）](https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases)
