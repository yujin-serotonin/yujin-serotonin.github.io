<#
.SYNOPSIS
    Shows the `tags` from _data/profile.yml on the homepage, without editing
    any existing widget, layout, stylesheet or data file.

.DESCRIPTION
    Adds one line to index.html, right after the bio card:
        {% include widgets/profile_tags.html %}
    The new include (_includes/widgets/profile_tags.html) does the rendering.
    Safe to run repeatedly. Use -Revert to remove the line again.

.EXAMPLE
    powershell -File _scripts\enable-profile-tags.ps1
    powershell -File _scripts\enable-profile-tags.ps1 -Revert
    powershell -File _scripts\enable-profile-tags.ps1 -Root C:\some\copy
#>
param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot),
    [switch]$Revert
)

$ErrorActionPreference = 'Stop'
$index   = Join-Path $Root 'index.html'
$include = Join-Path $Root '_includes\widgets\profile_tags.html'
$tagLine = '        {% include widgets/profile_tags.html %}'
$anchor  = '{% include widgets/profile_card_bio_only.html %}'

if (-not (Test-Path $index))   { throw "index.html not found in $Root" }
if (-not (Test-Path $include)) { throw "Missing $include" }

$text = [System.IO.File]::ReadAllText($index)
$nl   = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
$has  = $text -match 'widgets/profile_tags\.html'

if ($Revert) {
    if (-not $has) { Write-Host 'Nothing to revert: index.html does not include profile_tags.'; return }
    $pattern = '\r?\n[ \t]*\r?\n[ \t]*\{%\s*include widgets/profile_tags\.html\s*%\}'
    $text = [regex]::Replace($text, $pattern, '')
    [System.IO.File]::WriteAllText($index, $text, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host 'Removed profile_tags include from index.html.'
    return
}

if ($has) { Write-Host 'Already enabled: index.html already includes profile_tags.'; return }
if (-not $text.Contains($anchor)) { throw "Anchor '$anchor' not found in index.html; add the include manually." }

$text = $text.Replace($anchor, $anchor + $nl + $nl + $tagLine)
[System.IO.File]::WriteAllText($index, $text, (New-Object System.Text.UTF8Encoding($false)))
Write-Host 'Enabled: added profile_tags include to index.html.'
