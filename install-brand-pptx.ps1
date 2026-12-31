# install-brand-pptx.ps1 — 从 GitHub 安装 brand-pptx 技能（PowerShell 7+）
#
# 用法：
#   pwsh -File .\install-brand-pptx.ps1
#   pwsh -File .\install-brand-pptx.ps1 -Python "C:\Python313\python.exe"
#   pwsh -File .\install-brand-pptx.ps1 -SkillRoot "D:\somewhere\.user_skills"
param(
    [string]$Python = "python",
    [string]$SkillRoot = "",
    [string]$UpstreamZip = "https://codeload.github.com/ferdinandobons/brand-docs/zip/refs/heads/main"
)

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

# 0) overlay 文件：本地没有就从仓库下
$overlayCandidates = @((Join-Path $here "overlay"), $here)
$overlay = $overlayCandidates | Where-Object { Test-Path -LiteralPath (Join-Path $_ "SKILL.md") } | Select-Object -First 1
if (-not $overlay) {
    $tmp = Join-Path $env:TEMP ("brand-pptx-overlay-" + [guid]::NewGuid().ToString("N").Substring(0,8))
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    foreach ($f in @("SKILL.md", "cli.py")) {
        $url = "https://raw.githubusercontent.com/shaoyongjin/brand-pptx-skill/main/overlay/$f"
        Invoke-WebRequest -Uri $url -OutFile (Join-Path $tmp $f) -TimeoutSec 60
    }
    $overlay = $tmp
}
Write-Host "overlay: $overlay"

# 1) 定位豆包用户技能目录
if ($SkillRoot) {
    $dest = $SkillRoot
} else {
    $candidates = @(
        (Join-Path $env:LOCALAPPDATA "Doubao\User Data\Default\.doubao\agent_mode\workspace\.user_skills"),
        (Join-Path $env:APPDATA      "Doubao\User Data\Default\.doubao\agent_mode\workspace\.user_skills"),
        (Join-Path $env:LOCALAPPDATA "Doubao\.doubao\agent_mode\workspace\.user_skills")
    )
    $dest = $candidates | Where-Object { Test-Path -LiteralPath (Split-Path -Parent $_) } | Select-Object -First 1
    if (-not $dest) { $dest = $candidates[0] }
}
New-Item -ItemType Directory -Force -Path $dest | Out-Null
$target = Join-Path $dest "brand-pptx"

# 2) 下载上游引擎
$work = Join-Path $env:TEMP ("brand-pptx-up-" + [guid]::NewGuid().ToString("N").Substring(0,8))
New-Item -ItemType Directory -Force -Path $work | Out-Null
$zip = Join-Path $work "up.zip"
Write-Host "下载引擎：$UpstreamZip"
Invoke-WebRequest -Uri $UpstreamZip -OutFile $zip -TimeoutSec 180
Expand-Archive -LiteralPath $zip -DestinationPath (Join-Path $work "ex") -Force
$up = Get-ChildItem -LiteralPath (Join-Path $work "ex") -Directory | Select-Object -First 1
if (-not (Test-Path -LiteralPath (Join-Path $up.FullName "scripts\brandkit"))) {
    throw "上游包结构异常：找不到 scripts\brandkit"
}

# 3) 组装技能目录（覆盖旧版，保留其它技能）
if (Test-Path -LiteralPath $target) {
    $item = Get-Item -LiteralPath $target -Force
    if ($item.LinkType) { cmd /c rmdir "$target" | Out-Null }
    else { Remove-Item -LiteralPath $target -Recurse -Force }
}
New-Item -ItemType Directory -Force -Path (Join-Path $target "scripts") | Out-Null
Copy-Item -LiteralPath (Join-Path $up.FullName "scripts\brandkit") -Destination (Join-Path $target "scripts\brandkit") -Recurse -Force
Copy-Item -LiteralPath (Join-Path $up.FullName "skills\brand-pptx\reference") -Destination (Join-Path $target "reference") -Recurse -Force
Copy-Item -LiteralPath (Join-Path $up.FullName "requirements.txt") -Destination (Join-Path $target "requirements.txt") -Force
Copy-Item -LiteralPath (Join-Path $up.FullName "LICENSE") -Destination (Join-Path $target "LICENSE") -Force
Copy-Item -LiteralPath (Join-Path $overlay "SKILL.md") -Destination (Join-Path $target "SKILL.md") -Force
Copy-Item -LiteralPath (Join-Path $overlay "cli.py") -Destination (Join-Path $target "scripts\cli.py") -Force
Write-Host "已安装到：$target"

# 4) 依赖
$req = Join-Path $target "requirements.txt"
& $Python -m pip install --quiet -r $req
if ($LASTEXITCODE -ne 0) { Write-Warning "依赖安装返回 $LASTEXITCODE，请检查 Python/pip。" }

# 5) 自检
& $Python (Join-Path $target "scripts\cli.py") doctor
Write-Host ""
Write-Host "完成。缺少 soffice 只影响视觉 QA（L0 仍可生成），可选：winget install TheDocumentFoundation.LibreOffice"
