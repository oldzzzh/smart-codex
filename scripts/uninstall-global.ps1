param([string]$CodexHome = "$env:USERPROFILE\.codex")

$target = Join-Path $CodexHome 'skills\smart-codex'
$agents = Join-Path $CodexHome 'AGENTS.md'

if (Test-Path -LiteralPath (Join-Path $target '.smart-codex-owner')) {
    Remove-Item -LiteralPath $target -Recurse -Force
}

if (Test-Path -LiteralPath $agents) {
    $text = Get-Content -LiteralPath $agents -Raw -Encoding UTF8
    $text = [regex]::Replace($text, '(?s)\r?\n?<!-- SMART-CODEX:BEGIN -->.*?<!-- SMART-CODEX:END -->\r?\n?', "`r`n")
    Set-Content -LiteralPath $agents -Value $text -Encoding UTF8
}

Write-Output 'Removed Smart Codex-owned global files.'
