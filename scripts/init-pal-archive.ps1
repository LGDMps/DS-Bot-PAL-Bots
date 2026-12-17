<#
.SYNOPSIS
    初始化项目主仓内的标准 PAL v0.3.0 弹性 .pal/ 工作区与档案布局（继承 07-project-archive-layout.md）。

.DESCRIPTION
    在 <ProjectPath>\.pal\ 创建与所选拓扑匹配的通用标准目录结构：
    - 3-layer (默认): L2/ + L1/ + [L1b/] + L0/ + topology.md + AGENT-LAYERS.md + templates/
    - 2-layer       : L1/ + [L1b/] + L0/ + topology.md + AGENT-LAYERS.md + templates/
    - 4-layer-hq    : L3/ + L0/ + topology.md + mounts.md + AGENT-LAYERS.md + templates/
    - Mode A（独立档案 Git）：向主仓 .git/info/exclude 写入 /.pal/，并在 .pal/ 内部初始化独立 Git 仓库。
    - Mode B（历史已跟踪 .pal/ 保护模式）：不创建嵌套 .git，仅向 .git/info/exclude 写入未跟踪子目录，绝不覆盖既有文件。

.EXAMPLE
    pwsh .\scripts\init-pal-archive.ps1 -ProjectPath "C:\path\to\ssr" -ProjectName "ssr" -Topology "3-layer"

.EXAMPLE
    pwsh .\scripts\init-pal-archive.ps1 -ProjectPath "C:\path\to\pal" -ProjectName "pal" -Topology "2-layer" -ReviewPolicy "risk_gated"

.EXAMPLE
    pwsh .\scripts\init-pal-archive.ps1 -ProjectPath "C:\path\to\hq" -ProjectName "hq" -Topology "4-layer-hq"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectPath,

    [string]$ProjectName = "",

    [string]$ArchId = "",

    [ValidateSet("2-layer", "3-layer", "4-layer-hq")]
    [string]$Topology = "3-layer",

    [ValidateSet("", "mandatory", "risk_gated", "none")]
    [string]$ReviewPolicy = "",

    [switch]$NoL1b,

    [string]$Upstream = "Human",

    [ValidateSet("MUTATING_AND_PROBE", "READ_ONLY_ONLY")]
    [string]$L0Mode = "MUTATING_AND_PROBE",

    [switch]$SkipAgentLayers,

    [switch]$NoInitialCommit
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

function Write-Utf8File {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string]$Content
    )
    $parent = Split-Path -Path $Path -Parent
    if (-not [string]::IsNullOrWhiteSpace($parent) -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
}

function Ensure-ExcludeLines {
    param(
        [Parameter(Mandatory = $true)][string]$ExcludePath,
        [Parameter(Mandatory = $true)][string[]]$Lines
    )
    $existing = @()
    if (Test-Path -LiteralPath $ExcludePath) {
        $raw = [System.IO.File]::ReadAllText($ExcludePath, $Utf8NoBom)
        $existing = $raw -split "`r?`n"
    }
    $toAdd = @()
    foreach ($line in $Lines) {
        if ($existing -notcontains $line) {
            $toAdd += $line
        }
    }
    if ($toAdd.Count -gt 0) {
        $contentLines = @($existing)
        if ($contentLines.Count -gt 0 -and $contentLines[-1] -eq "") {
            $contentLines = $contentLines[0..($contentLines.Count - 2)]
        }
        $contentLines += $toAdd
        $final = ($contentLines -join "`n") + "`n"
        Write-Utf8File -Path $ExcludePath -Content $final
    }
}

function Copy-IfMissing {
    param(
        [Parameter(Mandatory = $true)][string]$SourcePath,
        [Parameter(Mandatory = $true)][string]$TargetPath,
        [hashtable]$Replacements = @{}
    )
    if (Test-Path -LiteralPath $TargetPath) {
        return $false
    }
    if (-not (Test-Path -LiteralPath $SourcePath)) {
        throw "Template file not found: $SourcePath"
    }
    $text = [System.IO.File]::ReadAllText($SourcePath, $Utf8NoBom)
    foreach ($key in $Replacements.Keys) {
        $text = $text.Replace([string]$key, [string]$Replacements[$key])
    }
    Write-Utf8File -Path $TargetPath -Content $text
    return $true
}

function Invoke-Git {
    param(
        [Parameter(Mandatory = $true)][string]$RepoDir,
        [Parameter(Mandatory = $true)][string[]]$GitArgs
    )
    $allArgs = @("-C", $RepoDir) + $GitArgs
    $out = & git @allArgs 2>&1
    return [pscustomobject]@{
        ExitCode = $LASTEXITCODE
        Output   = ($out | Out-String).Trim()
    }
}

if (-not (Test-Path -LiteralPath $ProjectPath)) {
    throw "ProjectPath does not exist: $ProjectPath"
}
$ResolvedProject = (Resolve-Path -LiteralPath $ProjectPath).Path
if (-not (Test-Path -LiteralPath $ResolvedProject -PathType Container)) {
    throw "ProjectPath is not a directory: $ResolvedProject"
}

if ([string]::IsNullOrWhiteSpace($ProjectName)) {
    $ProjectName = Split-Path -Path $ResolvedProject -Leaf
}
if ([string]::IsNullOrWhiteSpace($ArchId)) {
    $ArchId = ($ProjectName.ToLowerInvariant() -replace '[^a-z0-9_-]', '-')
}

if ([string]::IsNullOrWhiteSpace($ReviewPolicy)) {
    switch ($Topology) {
        "3-layer"    { $ReviewPolicy = "risk_gated" }
        "2-layer"    { $ReviewPolicy = "risk_gated" }
        "4-layer-hq" { $ReviewPolicy = "none" }
    }
}

$TemplateRoot = Join-Path (Split-Path -Path $PSScriptRoot -Parent) "templates\archive"
if (-not (Test-Path -LiteralPath $TemplateRoot -PathType Container)) {
    throw "Archive template directory not found: $TemplateRoot"
}

$PalRoot = Join-Path $ResolvedProject ".pal"
$Today = Get-Date -Format "yyyy-MM-dd"

$gitCheck = Invoke-Git -RepoDir $ResolvedProject -GitArgs @("rev-parse", "--git-dir")
$isParentGit = ($gitCheck.ExitCode -eq 0)
$mode = "NON_GIT_PARENT"
$parentGitDir = ""
$trackedList = ""

if ($isParentGit) {
    $rawGitDir = $gitCheck.Output
    if ([System.IO.Path]::IsPathRooted($rawGitDir)) {
        $parentGitDir = $rawGitDir
    } else {
        $parentGitDir = [System.IO.Path]::GetFullPath((Join-Path $ResolvedProject $rawGitDir))
    }

    $trackedPal = Invoke-Git -RepoDir $ResolvedProject -GitArgs @("ls-files", "--", ".pal")
    if ($trackedPal.ExitCode -ne 0) {
        throw "Failed to inspect tracked .pal files in parent repo: $($trackedPal.Output)"
    }
    $trackedList = $trackedPal.Output
    if (-not [string]::IsNullOrWhiteSpace($trackedList)) {
        $mode = "MODE_B_LEGACY_TRACKED_PAL"
    } else {
        $mode = "MODE_A_STANDALONE_GIT"
    }
}

# Resolve active layers by topology
$includeL1b = (-not $NoL1b) -and ($Topology -ne "4-layer-hq") -and ($ReviewPolicy -ne "none")
$activeLayersList = @()
$layerDirs = @()
$keepDirs = @()
$mountsManifest = "NONE"

switch ($Topology) {
    "2-layer" {
        $lTop = "L1"
        $activeLayersList = if ($includeL1b) { @("L0", "L1", "L1b") } else { @("L0", "L1") }
        $layerDirs = @("L1", "L1\tasks", "L1\probes", "L0", "L0\tasks", "L0\probes")
        $keepDirs  = @("L1\tasks", "L1\probes", "L0\tasks", "L0\probes")
        if ($includeL1b) {
            $layerDirs += @("L1b", "L1b\rounds")
            $keepDirs  += @("L1b\rounds")
        }
    }
    "3-layer" {
        $lTop = "L2"
        $activeLayersList = if ($includeL1b) { @("L0", "L1", "L1b", "L2") } else { @("L0", "L1", "L2") }
        $layerDirs = @("L2", "L2\tasks", "L2\probes", "L1", "L1\tasks", "L1\probes", "L0", "L0\tasks", "L0\probes")
        $keepDirs  = @("L2\tasks", "L2\probes", "L1\tasks", "L1\probes", "L0\tasks", "L0\probes")
        if ($includeL1b) {
            $layerDirs += @("L1b", "L1b\rounds")
            $keepDirs  += @("L1b\rounds")
        }
    }
    "4-layer-hq" {
        $lTop = "L3"
        $mountsManifest = ".pal/mounts.md"
        $activeLayersList = @("L0", "L3")
        $layerDirs = @("L3", "L3\tasks", "L3\probes", "L0", "L0\tasks", "L0\probes")
        $keepDirs  = @("L3\tasks", "L3\probes", "L0\tasks", "L0\probes")
    }
}

# 1. Create elastic .pal directory layout
$dirsToCreate = @($PalRoot, (Join-Path $PalRoot "templates"))
foreach ($ld in $layerDirs) {
    $dirsToCreate += (Join-Path $PalRoot $ld)
}
foreach ($d in $dirsToCreate) {
    if (-not (Test-Path -LiteralPath $d)) {
        New-Item -ItemType Directory -Path $d -Force | Out-Null
    }
}

# 2. Configure parent .git/info/exclude
if ($mode -eq "MODE_A_STANDALONE_GIT") {
    $excludeFile = Join-Path $parentGitDir "info\exclude"
    Ensure-ExcludeLines -ExcludePath $excludeFile -Lines @("/.pal/")
} elseif ($mode -eq "MODE_B_LEGACY_TRACKED_PAL") {
    $excludeFile = Join-Path $parentGitDir "info\exclude"
    $excludeLines = @("/.pal/L0/", "/.pal/L1/", "/.pal/L1b/", "/.pal/L2/", "/.pal/L3/")
    if ($trackedList -notmatch '(^|`n)\.pal/templates/') {
        $excludeLines += "/.pal/templates/"
    }
    Ensure-ExcludeLines -ExcludePath $excludeFile -Lines $excludeLines
}

# 3. Copy non-destructive skeleton & centralized templates
$replacements = @{
    "<ARCH_ID>"          = $ArchId
    "<PROJECT_NAME>"     = $ProjectName
    "<L_TOP>"            = $lTop
    "<ACTIVE_LAYERS>"    = ($activeLayersList -join ", ")
    "<L0_MODE>"          = $L0Mode
    "<REVIEW_POLICY>"    = $ReviewPolicy
    "<UPSTREAM>"         = $Upstream
    "<TARGET_WORKSPACE>" = $ResolvedProject
    "<MOUNTS_MANIFEST>"  = $mountsManifest
    "<YYYY-MM-DD>"       = $Today
}

$createdFiles = @()
$copyPairs = @(
    @{ Src = "frame\topology.md";          Dst = "topology.md" },
    @{ Src = "frame\charter.md";           Dst = "$lTop\charter.md" },
    @{ Src = "frame\charter-changelog.md"; Dst = "$lTop\charter-changelog.md" },
    @{ Src = "frame\roadmap.md";           Dst = "$lTop\roadmap.md" },
    @{ Src = "handoffs\mandate.md";        Dst = "templates\mandate.md" },
    @{ Src = "handoffs\draft-plan.md";     Dst = "templates\draft-plan.md" },
    @{ Src = "handoffs\review-request.md"; Dst = "templates\review-request.md" },
    @{ Src = "handoffs\review-notes.md";   Dst = "templates\review-notes.md" },
    @{ Src = "handoffs\spec.md";           Dst = "templates\spec.md" },
    @{ Src = "handoffs\probe-spec.md";     Dst = "templates\probe-spec.md" },
    @{ Src = "handoffs\report.md";         Dst = "templates\report.md" },
    @{ Src = "handoffs\briefing.md";       Dst = "templates\briefing.md" },
    @{ Src = "handoffs\sync-notice.md";    Dst = "templates\sync-notice.md" },
    @{ Src = "layer\direct-log.md";        Dst = "templates\direct-log.md" },
    @{ Src = "guides\gpt-defense-review.md"; Dst = "templates\gpt-defense-review.md" }
)

if ($Topology -eq "4-layer-hq") {
    $copyPairs += @{ Src = "frame\mounts.md"; Dst = "mounts.md" }
}
if ($includeL1b) {
    $copyPairs += @{ Src = "reviewer\review-log.md"; Dst = "L1b\review-log.md" }
}
foreach ($layer in $activeLayersList) {
    $copyPairs += @{ Src = "layer\direct-log.md"; Dst = "$layer\direct-log.md" }
}

foreach ($pair in $copyPairs) {
    if (Copy-IfMissing -SourcePath (Join-Path $TemplateRoot $pair.Src) -TargetPath (Join-Path $PalRoot $pair.Dst) -Replacements $replacements) {
        $createdFiles += ".pal/$($pair.Dst.Replace('\', '/'))"
    }
}
if (-not $SkipAgentLayers) {
    if (Copy-IfMissing -SourcePath (Join-Path $TemplateRoot "AGENT-LAYERS.md") -TargetPath (Join-Path $PalRoot "AGENT-LAYERS.md") -Replacements $replacements) {
        $createdFiles += ".pal/AGENT-LAYERS.md"
    }
}

foreach ($keepDir in $keepDirs) {
    $keepPath = Join-Path $PalRoot "$keepDir\.gitkeep"
    if (-not (Test-Path -LiteralPath $keepPath)) {
        Write-Utf8File -Path $keepPath -Content ""
        $createdFiles += ".pal/$($keepDir.Replace('\', '/'))/.gitkeep"
    }
}

# 4. Mode A / Non-Git standalone .pal Git setup
if ($mode -eq "MODE_A_STANDALONE_GIT" -or $mode -eq "NON_GIT_PARENT") {
    $palIgnorePath = Join-Path $PalRoot ".gitignore"
    if (-not (Test-Path -LiteralPath $palIgnorePath)) {
        $palIgnoreContent = @(
            "# Local private overrides & OS noise",
            "AGENT-LAYERS.local.md",
            "MODEL-SCHEDULE.local.md",
            "*.local.md",
            ".DS_Store",
            "Thumbs.db",
            "*.tmp"
        ) -join "`n"
        Write-Utf8File -Path $palIgnorePath -Content ($palIgnoreContent + "`n")
        $createdFiles += ".pal/.gitignore"
    }

    $palGitDir = Join-Path $PalRoot ".git"
    if (-not (Test-Path -LiteralPath $palGitDir)) {
        $initRes = Invoke-Git -RepoDir $PalRoot -GitArgs @("init")
        if ($initRes.ExitCode -ne 0) {
            throw "Failed to initialize standalone Git in .pal/: $($initRes.Output)"
        }
    }

    if (-not $NoInitialCommit) {
        $statusRes = Invoke-Git -RepoDir $PalRoot -GitArgs @("status", "--porcelain")
        if ($statusRes.ExitCode -eq 0 -and -not [string]::IsNullOrWhiteSpace($statusRes.Output)) {
            $nameCheck = Invoke-Git -RepoDir $PalRoot -GitArgs @("config", "user.name")
            $emailCheck = Invoke-Git -RepoDir $PalRoot -GitArgs @("config", "user.email")
            if ($nameCheck.ExitCode -eq 0 -and $emailCheck.ExitCode -eq 0 -and
                -not [string]::IsNullOrWhiteSpace($nameCheck.Output) -and
                -not [string]::IsNullOrWhiteSpace($emailCheck.Output)) {
                $addRes = Invoke-Git -RepoDir $PalRoot -GitArgs @("add", "-A")
                if ($addRes.ExitCode -ne 0) {
                    throw "git add failed in .pal/: $($addRes.Output)"
                }
                $commitRes = Invoke-Git -RepoDir $PalRoot -GitArgs @("commit", "-m", "chore(pal): initialize v0.3.0 .pal workspace ($Topology)")
                if ($commitRes.ExitCode -ne 0) {
                    throw "git commit failed in .pal/: $($commitRes.Output)"
                }
            } else {
                Write-Warning "Git user.name or user.email is not configured; skipped initial commit in $PalRoot. Please commit manually."
            }
        }
    }
}

Write-Host "=== Standard PAL v0.3.0 .pal Workspace Initialized ===" -ForegroundColor Green
Write-Host "Project  : $ProjectName ($ResolvedProject)"
Write-Host "Topology : $Topology (L_top=$lTop, ReviewPolicy=$ReviewPolicy, Upstream=$Upstream)"
Write-Host "Layers   : $($activeLayersList -join ', ')"
Write-Host "Mode     : $mode"
Write-Host "Created  : $($createdFiles.Count) file(s)"
if ($createdFiles.Count -gt 0) {
    foreach ($f in $createdFiles) {
        Write-Host "  + $f"
    }
}
if ($mode -eq "MODE_B_LEGACY_TRACKED_PAL") {
    Write-Host ""
    Write-Host "[Legacy Tracked .pal Mode] Parent repo already tracks files under .pal/." -ForegroundColor Cyan
    Write-Host "  - Skipped nested 'git init' inside .pal/ to avoid submodule/gitlink conflicts."
    Write-Host "  - Excluded /.pal/{L0,L1,L1b,L2,L3} (and /.pal/templates if untracked) in .git/info/exclude."
    Write-Host "  - Existing .pal/AGENT-LAYERS.md, .pal/topology.md and .pal/.gitignore were left untouched."
} elseif ($mode -eq "NON_GIT_PARENT") {
    Write-Host ""
    Write-Host "[Note] Parent directory is not a Git repository; initialized standalone Git inside .pal/." -ForegroundColor Yellow
}
