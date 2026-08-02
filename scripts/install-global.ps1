param([string]$CodexHome = "$env:USERPROFILE\.codex")

$source = Join-Path $PSScriptRoot '..\skills\smart-codex'
$repoRoot = Join-Path $PSScriptRoot '..'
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
Copy-Item -LiteralPath (Join-Path $repoRoot 'scripts\smart-codex.ps1') -Destination (Join-Path $target 'smart-codex.ps1') -Force
$runtime = Join-Path $target 'runtime'
if (Test-Path -LiteralPath $runtime) {
    Remove-Item -LiteralPath $runtime -Recurse -Force
}
New-Item -ItemType Directory -Path $runtime -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $repoRoot 'src') -Destination (Join-Path $runtime 'src') -Recurse -Force
Copy-Item -LiteralPath (Join-Path $repoRoot 'templates') -Destination (Join-Path $runtime 'templates') -Recurse -Force
Copy-Item -LiteralPath (Join-Path $repoRoot 'scripts') -Destination (Join-Path $runtime 'scripts') -Recurse -Force
Set-Content -LiteralPath (Join-Path $target '.smart-codex-owner') -Value 'smart-codex-v1.4' -Encoding UTF8

if (-not (Test-Path -LiteralPath $agents)) {
    Set-Content -LiteralPath $agents -Value '' -Encoding UTF8
}

$text = Get-Content -LiteralPath $agents -Raw -Encoding UTF8
$block = "$begin`r`nUse the global smart-codex skill only for explicit idea/value judgments, current-authority recovery, staged tool readiness, and consequential delivery evidence. Do not invoke it for routine local edits or ordinary creative feedback.`r`n$end"
if ($text -match [regex]::Escape($begin)) {
    $text = [regex]::Replace($text, '(?s)<!-- SMART-CODEX:BEGIN -->.*?<!-- SMART-CODEX:END -->', $block)
}
else {
    $text = $text.TrimEnd() + "`r`n`r`n" + $block
}
Set-Content -LiteralPath $agents -Value $text.TrimEnd() -Encoding UTF8

Write-Output "Installed Smart Codex at $target"
