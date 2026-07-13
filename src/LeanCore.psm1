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

Export-ModuleMember -Function Get-LeanRiskLevel, Get-ContextHealth
