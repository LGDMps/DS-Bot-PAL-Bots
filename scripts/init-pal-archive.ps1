<#
.SYNOPSIS
    初始化项目主仓内的标准 .pal/ 工作区与档案布局（继承 personal-agent-layers 07-project-archive-layout.md）。

.DESCRIPTION
    在 <ProjectPath>\.pal\ 创建通用标准目录结构：
    - AGENT-LAYERS.md、templates/（7 类交接模板 + gpt-defense-review.md）、L1/、L2a/、L2b/、L3/
    - Mode A（独立档案 Git）：当主仓未用 Git 跟踪 .pal/ 时，向主仓 .git/info/exclude 写入 /.pal/，
      在 .pal/ 内部初始化独立 Git 仓库，并写入 .pal/.gitignore（忽略 *.local.md 与系统临时文件）。
    - Mode B（历史已跟踪 .pal/ 保护模式）：当主仓已用 Git 跟踪 .pal/ 下的文件时，
      不在 .pal/ 内部执行 git init（避免嵌套仓库冲突），仅向主仓 .git/info/exclude 写入未跟踪子目录，
      且绝不覆盖既有 AGENT-LAYERS.md 或 .gitignore。

.EXAMPLE
    pwsh .\scripts\init-pal-archive.ps1 -ProjectPath "C:\path\to\project" -ProjectName "MyProject"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectPath,

    [string]$ProjectName = "",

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

# 1. Create universal .pal directory layout
$dirs = @(
    $PalRoot,
    (Join-Path $PalRoot "templates"),
    (Join-Path $PalRoot "L1"),
    (Join-Path $PalRoot "L1\tasks"),
    (Join-Path $PalRoot "L2a"),
    (Join-Path $PalRoot "L2a\tasks"),
    (Join-Path $PalRoot "L2b"),
    (Join-Path $PalRoot "L2b\rounds"),
    (Join-Path $PalRoot "L3"),
    (Join-Path $PalRoot "L3\tasks")
)
foreach ($d in $dirs) {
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
    $excludeLines = @("/.pal/L1/", "/.pal/L2a/", "/.pal/L2b/", "/.pal/L3/")
    if ($trackedList -notmatch '(^|`n)\.pal/templates/') {
        $excludeLines += "/.pal/templates/"
    }
    Ensure-ExcludeLines -ExcludePath $excludeFile -Lines $excludeLines
}

# 3. Copy non-destructive skeleton & centralized templates
$replacements = @{
    "<PROJECT_NAME>" = $ProjectName
    "<YYYY-MM-DD>"   = $Today
}

$createdFiles = @()
$copyPairs = @(
    @{ Src = "L1\charter.md";              Dst = "L1\charter.md" },
    @{ Src = "L1\charter-changelog.md";    Dst = "L1\charter-changelog.md" },
    @{ Src = "L1\roadmap.md";              Dst = "L1\roadmap.md" },
    @{ Src = "L2b\review-log.md";          Dst = "L2b\review-log.md" },
    @{ Src = "handoffs\mandate.md";        Dst = "templates\mandate.md" },
    @{ Src = "handoffs\draft-plan.md";     Dst = "templates\draft-plan.md" },
    @{ Src = "handoffs\review-request.md"; Dst = "templates\review-request.md" },
    @{ Src = "handoffs\review-notes.md";   Dst = "templates\review-notes.md" },
    @{ Src = "handoffs\spec.md";           Dst = "templates\spec.md" },
    @{ Src = "handoffs\report.md";         Dst = "templates\report.md" },
    @{ Src = "handoffs\briefing.md";       Dst = "templates\briefing.md" },
    @{ Src = "guides\gpt-defense-review.md"; Dst = "templates\gpt-defense-review.md" }
)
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

foreach ($keepDir in @("L1\tasks", "L2a\tasks", "L2b\rounds", "L3\tasks")) {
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
                $commitRes = Invoke-Git -RepoDir $PalRoot -GitArgs @("commit", "-m", "chore(pal): initialize standard .pal workspace")
                if ($commitRes.ExitCode -ne 0) {
                    throw "git commit failed in .pal/: $($commitRes.Output)"
                }
            } else {
                Write-Warning "Git user.name or user.email is not configured; skipped initial commit in $PalRoot. Please commit manually."
            }
        }
    }
}

Write-Host "=== Standard .pal Workspace Initialized ===" -ForegroundColor Green
Write-Host "Project : $ProjectName ($ResolvedProject)"
Write-Host "Mode    : $mode"
Write-Host "Created : $($createdFiles.Count) file(s)"
if ($createdFiles.Count -gt 0) {
    foreach ($f in $createdFiles) {
        Write-Host "  + $f"
    }
}
if ($mode -eq "MODE_B_LEGACY_TRACKED_PAL") {
    Write-Host ""
    Write-Host "[Legacy Tracked .pal Mode] Parent repo already tracks files under .pal/." -ForegroundColor Cyan
    Write-Host "  - Skipped nested 'git init' inside .pal/ to avoid submodule/gitlink conflicts."
    Write-Host "  - Excluded /.pal/{L1,L2a,L2b,L3} (and /.pal/templates if untracked) in .git/info/exclude."
    Write-Host "  - Existing .pal/AGENT-LAYERS.md and .pal/.gitignore were left untouched."
    Write-Host "  - To switch to standalone .pal Git later: run 'git rm --cached -r .pal' in parent repo, commit, then re-run this script."
} elseif ($mode -eq "NON_GIT_PARENT") {
    Write-Host ""
    Write-Host "[Note] Parent directory is not a Git repository; initialized standalone Git inside .pal/." -ForegroundColor Yellow
}
