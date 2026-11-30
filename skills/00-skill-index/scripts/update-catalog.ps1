param(
    [string]$SkillsDir = "",
    [string]$ProjectRoot = "",
    [string]$OutputPath = ""
)

$ErrorActionPreference = "Stop"

# Resolve paths relative to this script when not explicitly passed
$SkillRoot = Split-Path $PSScriptRoot -Parent
if (-not $OutputPath) {
    $OutputPath = Join-Path $SkillRoot "references\catalog.md"
}
if (-not $SkillsDir) {
    $ParentDir = Split-Path $SkillRoot -Parent
    if (Test-Path (Join-Path $env:USERPROFILE ".gemini\config\skills")) {
        $SkillsDir = Join-Path $env:USERPROFILE ".gemini\config\skills"
    } else {
        $SkillsDir = $ParentDir
    }
}

function Parse-SkillMetadata([string]$skillMdPath) {
    $raw = [System.IO.File]::ReadAllText($skillMdPath, [System.Text.Encoding]::UTF8)
    $dirName = Split-Path (Split-Path $skillMdPath -Parent) -Leaf
    $name = $dirName
    $desc = ""

    if ($raw -match '(?s)^---\r?\n(.*?)\r?\n---') {
        $fm = $matches[1]
        $lines = $fm -split "\r?\n"
        for ($i = 0; $i -lt $lines.Count; $i++) {
            $line = $lines[$i]
            if ($line -match '^name:\s*(.+)$') {
                $name = $matches[1].Trim().Trim('"').Trim("'")
            } elseif ($line -match '^description:\s*(.*)$') {
                $val = $matches[1].Trim()
                if ($val -in @('>', '>-', '|', '|-', '')) {
                    $buf = New-Object System.Collections.Generic.List[string]
                    $j = $i + 1
                    while ($j -lt $lines.Count -and ($lines[$j] -match '^\s+' -or $lines[$j].Trim() -eq '')) {
                        $t = $lines[$j].Trim()
                        if ($t -ne '') { $buf.Add($t) }
                        $j++
                    }
                    $desc = ($buf -join ' ')
                } else {
                    $desc = $val.Trim('"').Trim("'")
                }
            }
        }
    }

    $desc = ($desc -replace '\s+', ' ').Trim()
    $desc = $desc -replace '\|', '/'
    if ($desc.Length -gt 160) {
        $desc = $desc.Substring(0, 157) + "..."
    }

    return [PSCustomObject]@{
        Name        = $name
        Description = $desc
        Path        = $skillMdPath
    }
}

$entries = New-Object System.Collections.Generic.List[object]

if (Test-Path $SkillsDir) {
    $skillFiles = Get-ChildItem -Path $SkillsDir -Directory | Sort-Object Name | ForEach-Object {
        $sm = Join-Path $_.FullName "SKILL.md"
        if (Test-Path $sm) { $sm }
    }
    foreach ($sm in $skillFiles) {
        $meta = Parse-SkillMetadata $sm
        if ($meta.Name -eq "00-skill-index") { continue }
        $entries.Add([PSCustomObject]@{
            Scope       = "global"
            Name        = $meta.Name
            Description = $meta.Description
            Path        = $meta.Path
        })
    }
}

if ($ProjectRoot -and (Test-Path $ProjectRoot)) {
    foreach ($sub in @(".agent\skills", ".agents\skills")) {
        $pDir = Join-Path $ProjectRoot $sub
        if (Test-Path $pDir) {
            $pFiles = Get-ChildItem -Path $pDir -Directory | Sort-Object Name | ForEach-Object {
                $sm = Join-Path $_.FullName "SKILL.md"
                if (Test-Path $sm) { $sm }
            }
            foreach ($sm in $pFiles) {
                $meta = Parse-SkillMetadata $sm
                if ($meta.Name -eq "00-skill-index") { continue }
                $entries.Add([PSCustomObject]@{
                    Scope       = "project"
                    Name        = $meta.Name
                    Description = $meta.Description
                    Path        = $meta.Path
                })
            }
        }
    }
}

$bt = [string][char]96
$timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
$outLines = New-Object System.Collections.Generic.List[string]
$outLines.Add("# Installed Skills Catalog")
$outLines.Add("")
$outLines.Add("- **Updated**: $timestamp")
$outLines.Add("- **Total Tracked Skills** (excluding ${bt}00-skill-index${bt}): $($entries.Count)")
$outLines.Add("- **Usage**: Read the ${bt}SKILL.md${bt} path listed below after the user confirms they want to use a skill.")
$outLines.Add("")
$outLines.Add("| Skill | Scope | Description | Path |")
$outLines.Add("|---|---|---|---|")

foreach ($e in $entries) {
    $outLines.Add("| ${bt}$($e.Name)${bt} | $($e.Scope) | $($e.Description) | ${bt}$($e.Path)${bt} |")
}

$outParent = Split-Path $OutputPath -Parent
New-Item -ItemType Directory -Path $outParent -Force | Out-Null
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($OutputPath, ($outLines -join "`n") + "`n", $utf8NoBom)

Write-Output "CATALOG_UPDATED=$OutputPath"
Write-Output "TRACKED_SKILLS=$($entries.Count)"
