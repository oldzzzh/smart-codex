param([string]$CodexHome = "$env:USERPROFILE\.codex")

$source = Join-Path $PSScriptRoot '..\skills\smart-codex'
$target = Join-Path $CodexHome 'skills\smart-codex'
$agents = Join-Path $CodexHome 'AGENTS.md'
$begin = '<!-- SMART-CODEX:BEGIN -->'
$end = '<!-- SMART-CODEX:END -->'

if (-not (Test-Path -LiteralPath $source)) {
    throw "Smart Codex skill source is missing: $source"
}

if ((Test-Path -LiteralPath $target) -and -not (Test-Path -LiteralPath (Join-Path $target '.smart-codex-owner'))) {
    throw "Refusing to overwrite unowned skill directory: $target"
}

New-Item -ItemType Directory -Path $target -Force | Out-Null
Copy-Item -Path (Join-Path $source '*') -Destination $target -Recurse -Force
Set-Content -LiteralPath (Join-Path $target '.smart-codex-owner') -Value 'smart-codex-v1' -Encoding UTF8

if (-not (Test-Path -LiteralPath $agents)) {
    Set-Content -LiteralPath $agents -Value '' -Encoding UTF8
}

$text = Get-Content -LiteralPath $agents -Raw -Encoding UTF8
$block = "$begin`r`nUse the global smart-codex skill for project ideas, approved project recovery, and evidence-driven delivery.`r`n$end"
if ($text -notmatch [regex]::Escape($begin)) {
    Set-Content -LiteralPath $agents -Value ($text.TrimEnd() + "`r`n`r`n" + $block + "`r`n") -Encoding UTF8
}

Write-Output "Installed Smart Codex at $target"
