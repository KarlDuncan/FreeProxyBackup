<#
.SYNOPSIS
    一键提交变更、打语义化版本 Tag 并发布 GitHub Release（自动上传桌面生成的双端安装包）。
.EXAMPLE
    .\scripts\publish-release.ps1 -Version v1.0.1 -Notes "优化免费节点拉取源"
#>
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^v\d+\.\d+\.\d+$')]
    [string]$Version,

    [string]$Notes = "常规更新与优化"
)

$ErrorActionPreference = "Stop"
$env:Path = "D:\dev\gh\bin;D:\dev\git\cmd;$env:Path"
$env:GIT_TERMINAL_PROMPT = "0"

$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

# 1. 提交当前改动（如有）
$status = git status --porcelain
if ($status) {
    git add -A
    git commit -m "release: $Version - $Notes"
}

# 2. 推送主分支与版本标签
git -c http.version=HTTP/1.1 -c http.postBuffer=524288000 push origin main
git tag -a $Version -m "免费备用代理 $Version"
git -c http.version=HTTP/1.1 push origin $Version

# 3. 收集并上传安装包
$desk = Join-Path ([Environment]::GetFolderPath('Desktop')) "免费备用代理"
$apk = Join-Path $desk "免费备用代理-android-arm64.apk"
$zip = Join-Path $desk "免费备用代理-windows-x64.zip"

$assets = @()
if (Test-Path $apk) { $assets += "${apk}#免费备用代理-android-arm64.apk" }
if (Test-Path $zip) { $assets += "${zip}#免费备用代理-windows-x64.zip" }

if ($assets.Count -eq 0) {
    Write-Warning "未在桌面找到安装包，将创建不含附件的 Release。"
}

gh release create $Version @assets --title "免费备用代理 $Version" --notes $Notes
Write-Host "发布完成：$Version" -ForegroundColor Green
