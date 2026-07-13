Set-StrictMode -Version Latest

$script:ValidReadinessStatuses = @('READY', 'REPAIRING', 'ACTION_REQUIRED', 'BLOCKED', 'NOT_NEEDED')

function Protect-ReadinessText {
    param([AllowNull()][string]$Text)

    if ($null -eq $Text) {
        return $null
    }

    $redacted = $Text -replace '(?i)(token|password|cookie|authorization)\s*[:=]\s*\S+', '$1=[REDACTED]'
    return $redacted -replace '(?i)(--profile|user-data-dir)\s+\S+', '$1 [REDACTED]'
}

function Get-ToolReadinessPath {
    param([Parameter(Mandatory)][string]$ProjectRoot)

    Join-Path $ProjectRoot '.smart-codex\tool-readiness.json'
}

function Initialize-ToolReadiness {
    param([Parameter(Mandatory)][string]$ProjectRoot)

    $stateRoot = Join-Path $ProjectRoot '.smart-codex'
    New-Item -ItemType Directory -Path $stateRoot -Force | Out-Null
    $path = Get-ToolReadinessPath -ProjectRoot $ProjectRoot
    if (-not (Test-Path -LiteralPath $path)) {
        [pscustomobject]@{ schema_version = 1; entries = @() } |
            ConvertTo-Json -Depth 8 |
            Set-Content -LiteralPath $path -Encoding UTF8
    }

    Get-ToolReadinessState -ProjectRoot $ProjectRoot
}

function Get-ToolReadinessState {
    param([Parameter(Mandatory)][string]$ProjectRoot)

    $path = Get-ToolReadinessPath -ProjectRoot $ProjectRoot
    if (-not (Test-Path -LiteralPath $path)) {
        throw "Tool readiness state is missing: $path"
    }

    Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json
}

function Test-ToolReadinessState {
    param([Parameter(Mandatory)]$State)

    $errors = New-Object System.Collections.Generic.List[string]
    if ([int]$State.schema_version -ne 1) {
        $errors.Add('Unsupported readiness schema version.')
    }

    foreach ($entry in @($State.entries)) {
        if ([string]::IsNullOrWhiteSpace([string]$entry.tool_id)) {
            $errors.Add('Readiness entry is missing tool_id.')
            continue
        }
        if ([string]$entry.status -notin $script:ValidReadinessStatuses) {
            $errors.Add("Unsupported readiness status: $($entry.status)")
        }
        $evidencePath = if ($entry.PSObject.Properties.Name -contains 'evidence_path') { [string]$entry.evidence_path } else { '' }
        $expiresAtUtc = if ($entry.PSObject.Properties.Name -contains 'expires_at_utc') { [string]$entry.expires_at_utc } else { '' }
        if ([string]$entry.status -eq 'READY' -and ([string]::IsNullOrWhiteSpace($evidencePath) -or [string]::IsNullOrWhiteSpace($expiresAtUtc))) {
            $errors.Add("READY entry $($entry.tool_id) requires evidence_path and expires_at_utc.")
        }
    }

    [pscustomobject]@{ Ok = ($errors.Count -eq 0); Errors = @($errors); Warnings = @() }
}

function Set-ToolReadinessEntry {
    param(
        [Parameter(Mandatory)][string]$ProjectRoot,
        [Parameter(Mandatory)]$Entry
    )

    $state = Get-ToolReadinessState -ProjectRoot $ProjectRoot
    $cleanEntry = [ordered]@{
        tool_id = Protect-ReadinessText ([string]$Entry.tool_id)
        task_need = Protect-ReadinessText ([string]$Entry.task_need)
        status = [string]$Entry.status
        checked_at_utc = [string]$Entry.checked_at_utc
        expires_at_utc = [string]$Entry.expires_at_utc
        evidence_path = Protect-ReadinessText ([string]$Entry.evidence_path)
        blocker = Protect-ReadinessText ([string]$Entry.blocker)
        user_action = Protect-ReadinessText ([string]$Entry.user_action)
        repair_attempted = [bool]$Entry.repair_attempted
    }
    $remaining = @($state.entries | Where-Object { $_.tool_id -ne $cleanEntry.tool_id })
    $state.entries = @($remaining + [pscustomobject]$cleanEntry)
    $path = Get-ToolReadinessPath -ProjectRoot $ProjectRoot
    $state | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $path -Encoding UTF8
    Get-ToolReadinessState -ProjectRoot $ProjectRoot
}

Export-ModuleMember -Function Protect-ReadinessText, Initialize-ToolReadiness, Get-ToolReadinessState, Set-ToolReadinessEntry, Test-ToolReadinessState
