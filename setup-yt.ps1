# YouTube Windows 一键配置与下载脚本
# 自动下载官方 yt-dlp.exe、deno.exe、ffmpeg.exe 到桌面 yt 文件夹，自动识别同目录 cookies 文件

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$WorkDir = Join-Path $HOME "Desktop\yt"
New-Item -ItemType Directory -Path $WorkDir -Force | Out-Null
Set-Location $WorkDir

if (-not (Test-Path "yt-dlp.exe")) {
    Write-Host "[1/3] 正在下载 yt-dlp.exe ..."
    Invoke-WebRequest "https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe" -OutFile "yt-dlp.exe"
}

if (-not (Test-Path "deno.exe")) {
    Write-Host "[2/3] 正在下载 Deno 运行时..."
    Invoke-WebRequest "https://github.com/denoland/deno/releases/latest/download/deno-x86_64-pc-windows-msvc.zip" -OutFile "deno.zip"
    Expand-Archive "deno.zip" -DestinationPath "." -Force
    Remove-Item "deno.zip" -Force
}

if (-not (Test-Path "ffmpeg.exe")) {
    Write-Host "[3/3] 正在下载 FFmpeg（约 190MB，请稍候）..."
    Invoke-WebRequest "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip" -OutFile "ffmpeg.zip"
    Expand-Archive "ffmpeg.zip" -DestinationPath "." -Force
    Copy-Item "ffmpeg-master-latest-win64-gpl\bin\ffmpeg.exe", "ffmpeg-master-latest-win64-gpl\bin\ffprobe.exe" "." -Force
    Remove-Item "ffmpeg.zip", "ffmpeg-master-latest-win64-gpl" -Recurse -Force
}

$env:PATH = "$WorkDir;$env:PATH"
Write-Host "`n环境已就绪，目录：$WorkDir"

$Url = Read-Host "请输入要下载的 YouTube 视频链接（直接回车退出）"
if ([string]::IsNullOrWhiteSpace($Url)) {
    exit 0
}

$CookieArgs = @()
if (Test-Path "www.youtube.com_cookies.txt") {
    $CookieArgs = @("--cookies", "www.youtube.com_cookies.txt")
    Write-Host "已自动加载 www.youtube.com_cookies.txt"
} elseif (Test-Path "cookies.txt") {
    $CookieArgs = @("--cookies", "cookies.txt")
    Write-Host "已自动加载 cookies.txt"
}

Write-Host "正在下载最高画质 MP4 ..."
& ".\yt-dlp.exe" @CookieArgs -f "bv*+ba/b" --merge-output-format mp4 "$Url"
