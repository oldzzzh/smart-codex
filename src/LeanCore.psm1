Set-StrictMode -Version Latest

function Get-LeanRiskLevel {
    param(
        [switch]$IsReadOnly,
        [switch]$HasExternalTool,
        [switch]$HasUiSurface,
        [switch]$HasPublicRelease,
        [switch]$HasAccountAction
    )

    if ($HasPublicRelease -or $HasAccountAction) { return 'L3' }
    if ($HasExternalTool -or $HasUiSurface) { return 'L2' }
    if ($IsReadOnly) { return 'L0' }
    return 'L1'
}

function Get-ContextHealth {
    param(
        [Nullable[int]]$VisibleUsagePercent,
        [switch]$HasCompressionSignal,
        [switch]$HasLargeOutputSignal,
        [ValidateSet('L0', 'L1', 'L2', 'L3')][string]$RiskLevel = 'L1'
    )

    $state = 'NORMAL'
    $reason = 'No context-pressure signal is available.'

    $hasVisibleUsage = $null -ne $VisibleUsagePercent

    if ($HasCompressionSignal -and $RiskLevel -in @('L2', 'L3')) {
        $state = 'HANDOFF_REQUIRED'
        $reason = 'The active context was compressed during higher-risk work.'
    }
    elseif ($hasVisibleUsage -and $VisibleUsagePercent -ge 80) {
        $state = 'HANDOFF_RECOMMENDED'
        $reason = 'Visible context usage is at or above 80 percent.'
    }
    elseif (($hasVisibleUsage -and $VisibleUsagePercent -ge 65 -and $RiskLevel -in @('L2', 'L3')) -or $HasLargeOutputSignal) {
        $state = 'PREPARE'
        $reason = if ($HasLargeOutputSignal) { 'A large output signal requires a compact checkpoint.' } else { 'Visible context usage is at or above 65 percent during higher-risk work.' }
    }
    elseif ($hasVisibleUsage) {
        $reason = 'Visible context usage is below the checkpoint threshold.'
    }

    [pscustomobject]@{
        State = $state
        Reason = $reason
        VisibleUsagePercent = $VisibleUsagePercent
        RiskLevel = $RiskLevel
    }
}

function Protect-LeanHandoffText {
    param([AllowNull()][string]$Text)

    if ($null -eq $Text) { return '' }

    $protected = $Text
    $protected = [regex]::Replace($protected, '(?i)\b(cookie|token|password|api[_-]?key)\s*=\s*[^\s;]+', '$1=[REDACTED]')
    $protected = [regex]::Replace($protected, '(?im)^\s*authorization\s*:\s*.+$', 'Authorization: [REDACTED]')
    return $protected
}

function Write-LeanHandoff {
    param(
        [Parameter(Mandatory)][string]$ProjectRoot,
        [ValidateSet('L0', 'L1', 'L2', 'L3')][string]$RiskLevel,
        [AllowNull()][string]$GitStatus,
        [AllowNull()][string]$VerifiedState,
        [AllowNull()][string]$EvidencePath,
        [AllowNull()][string]$AuthorizationBoundary,
        [AllowNull()][string]$Blocker,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$NextWorkUnit
    )

    $handoffDirectory = Join-Path $ProjectRoot '.smart-codex\handoff'
    New-Item -ItemType Directory -Path $handoffDirectory -Force | Out-Null
    $handoffPath = Join-Path $handoffDirectory 'current.md'
    $temporaryPath = "$handoffPath.tmp"
    $lines = @(
        '# Smart Codex Handoff',
        '',
        "- Project: $(Protect-LeanHandoffText $ProjectRoot)",
        "- Git status: $(Protect-LeanHandoffText $GitStatus)",
        "- Risk level: $RiskLevel",
        "- Verified state: $(Protect-LeanHandoffText $VerifiedState)",
        "- Evidence: $(Protect-LeanHandoffText $EvidencePath)",
        "- Authorization boundary: $(Protect-LeanHandoffText $AuthorizationBoundary)",
        "- Blocker: $(Protect-LeanHandoffText $Blocker)",
        '',
        '## Next work unit',
        '',
        (Protect-LeanHandoffText $NextWorkUnit)
    )

    $content = $lines -join [Environment]::NewLine
    Set-Content -LiteralPath $temporaryPath -Value $content -Encoding UTF8
    Move-Item -LiteralPath $temporaryPath -Destination $handoffPath -Force
    return Get-Content -LiteralPath $handoffPath -Raw -Encoding UTF8
}

function Read-LeanHandoff {
    param([Parameter(Mandatory)][string]$ProjectRoot)

    $handoffPath = Join-Path $ProjectRoot '.smart-codex\handoff\current.md'
    if (-not (Test-Path -LiteralPath $handoffPath)) { return $null }
    return Get-Content -LiteralPath $handoffPath -Raw -Encoding UTF8
}

function Test-LeanHandoff {
    param([Parameter(Mandatory)][string]$ProjectRoot)

    $handoff = Read-LeanHandoff -ProjectRoot $ProjectRoot
    if ([string]::IsNullOrWhiteSpace($handoff)) { return $false }
    if ($handoff -match '_No handoff checkpoint has been recorded yet\._') { return $false }
    return $handoff -match '(?m)^## Next work unit\s*$'
}

Export-ModuleMember -Function Get-LeanRiskLevel, Get-ContextHealth, Write-LeanHandoff, Read-LeanHandoff, Test-LeanHandoff
