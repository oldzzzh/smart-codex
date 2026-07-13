Set-StrictMode -Version Latest

$script:ValidReadinessStatuses = @('READY', 'REPAIRING', 'ACTION_REQUIRED', 'BLOCKED', 'NOT_NEEDED')

function Get-SmartCodexRoot {
    Split-Path -Parent $PSScriptRoot
}

function Get-ToolAdapter {
    param([Parameter(Mandatory)][string]$ToolId)

    $registryPath = Join-Path (Get-SmartCodexRoot) 'registry\tools'
    $adapterPath = Join-Path $registryPath "$ToolId.json"
    if (-not (Test-Path -LiteralPath $adapterPath)) {
        throw "Unknown reviewed tool adapter: $ToolId"
    }

    Get-Content -LiteralPath $adapterPath -Raw -Encoding UTF8 | ConvertFrom-Json
}

function Invoke-ReadinessRepair {
    param(
        [Parameter(Mandatory)][scriptblock]$RepairAction,
        [ValidateRange(1, 1)][int]$MaximumAttempts = 1
    )

    $succeeded = & $RepairAction 1
    [pscustomobject]@{ Attempts = 1; Succeeded = [bool]$succeeded }
}

function Invoke-MediaCrawlerCompatibilityProbe {
    param([Parameter(Mandatory)][string]$ToolRoot)

    if (-not (Test-Path -LiteralPath $ToolRoot)) {
        return [pscustomobject]@{ Status = 'BLOCKED'; Blocker = 'MediaCrawler root was not found.'; UserAction = 'Set SMART_CODEX_MEDIACRAWLER_ROOT to the installed MediaCrawler directory.'; Output = '' }
    }

    Push-Location $ToolRoot
    try {
        $output = & uv run main.py --help 2>&1 | Out-String
        if ($LASTEXITCODE -ne 0) {
            return [pscustomobject]@{ Status = 'BLOCKED'; Blocker = 'MediaCrawler runtime could not launch.'; UserAction = 'Repair the existing MediaCrawler uv environment, then rerun readiness.'; Output = $output }
        }
        $argumentSourcePath = Join-Path $ToolRoot 'cmd_arg\arg.py'
        $argumentSource = if (Test-Path -LiteralPath $argumentSourcePath) { Get-Content -LiteralPath $argumentSourcePath -Raw -Encoding UTF8 } else { '' }
        if (-not (Test-MediaCrawlerCommentOption -SourceText $argumentSource)) {
            return [pscustomobject]@{ Status = 'BLOCKED'; Blocker = 'Installed MediaCrawler does not expose the expected comments argument.'; UserAction = 'Review the live MediaCrawler CLI before changing the owned wrapper.'; Output = $output }
        }
        if (-not (Test-MediaCrawlerCdpPort -Port 9222)) {
            return [pscustomobject]@{ Status = 'ACTION_REQUIRED'; Blocker = 'MediaCrawler cannot connect to Chrome CDP port 9222.'; UserAction = 'Open chrome://inspect/#remote-debugging, enable remote debugging for this browser instance, confirm 127.0.0.1:9222 is running, then rerun readiness.'; Output = $output }
        }
        return Get-MediaCrawlerCanaryStatus -IsCompatible $true -Output $output
    }
    finally { Pop-Location }
}

function Test-MediaCrawlerCommentOption {
    param([Parameter(Mandatory)][string]$SourceText)

    $SourceText -match '--max_comments_count_singlenotes\b'
}

function Get-MediaCrawlerCanaryStatus {
    param(
        [Parameter(Mandatory)][bool]$IsCompatible,
        [AllowNull()][string]$Output = ''
    )

    if (-not $IsCompatible) {
        return [pscustomobject]@{ Status = 'BLOCKED'; Blocker = 'MediaCrawler compatibility is not established.'; UserAction = 'Inspect the installed CLI/source before running a canary.'; Output = $Output }
    }
    [pscustomobject]@{ Status = 'ACTION_REQUIRED'; Blocker = 'MediaCrawler requires QR-code login before a real public-data canary can run.'; UserAction = 'Open the MediaCrawler QR login flow and complete login in your own browser, then rerun the bounded canary.'; Output = $Output }
}

function Test-MediaCrawlerCdpPort {
    param([ValidateRange(1, 65535)][int]$Port = 9222)

    $client = [System.Net.Sockets.TcpClient]::new()
    try {
        $async = $client.BeginConnect('127.0.0.1', $Port, $null, $null)
        if (-not $async.AsyncWaitHandle.WaitOne(1000)) { return $false }
        $client.EndConnect($async)
        $true
    }
    catch { $false }
    finally { $client.Dispose() }
}

function Invoke-MediaCrawlerWrapperRepair {
    param([Parameter(Mandatory)][string]$WrapperPath)

    if (-not (Test-Path -LiteralPath $WrapperPath)) {
        throw "Owned MediaCrawler wrapper was not found: $WrapperPath"
    }

    $before = Get-Content -LiteralPath $WrapperPath -Raw -Encoding UTF8
    if ($before -notmatch '--max_comments_count_single_note\b') {
        return $false
    }
    $after = $before -replace '--max_comments_count_single_note\b', '--max_comments_count_singlenotes'
    Set-Content -LiteralPath $WrapperPath -Value $after -Encoding UTF8
    return ((Get-Content -LiteralPath $WrapperPath -Raw -Encoding UTF8) -match '--max_comments_count_singlenotes')
}

function Invoke-OpenCliRedditAccessProbe {
    param([Parameter(Mandatory)][string]$CanaryQuery)

    $npmBin = Join-Path $env:APPDATA 'npm'
    $cmdPath = Join-Path $npmBin 'opencli.cmd'
    if (-not (Test-Path -LiteralPath $cmdPath)) {
        return [pscustomobject]@{ Status = 'BLOCKED'; Blocker = 'OpenCLI Windows launcher was not found.'; UserAction = 'Install or repair OpenCLI, then rerun readiness.'; Output = '' }
    }

    $output = & $cmdPath reddit search $CanaryQuery -f yaml 2>&1 | Out-String
    if ($output -match 'BROWSER_CONNECT') {
        return [pscustomobject]@{ Status = 'ACTION_REQUIRED'; Blocker = 'Browser Bridge is not connected.'; UserAction = 'Open Chrome or Chromium, enable/connect the OpenCLI Browser Bridge extension, then rerun the readiness probe.'; Output = $output }
    }
    if ($LASTEXITCODE -ne 0) {
        return [pscustomobject]@{ Status = 'BLOCKED'; Blocker = 'OpenCLI Reddit canary failed.'; UserAction = 'Inspect the redacted readiness record and repair the listed local dependency or access condition.'; Output = $output }
    }
    return [pscustomobject]@{ Status = 'READY'; Blocker = ''; UserAction = ''; Output = $output }
}

function Write-ToolReadinessEvidence {
    param(
        [Parameter(Mandatory)][string]$ProjectRoot,
        [Parameter(Mandatory)]$Entry,
        [AllowNull()][string]$CanaryOutput
    )

    $evidenceRoot = Join-Path $ProjectRoot '.smart-codex\evidence'
    New-Item -ItemType Directory -Path $evidenceRoot -Force | Out-Null
    $path = Join-Path $evidenceRoot ("tool-readiness-" + [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssZ') + '.md')
    @(
        '# Tool readiness record',
        '',
        "- Tool: $(Protect-ReadinessText $Entry.tool_id)",
        "- Task need: $(Protect-ReadinessText $Entry.task_need)",
        "- Status: $($Entry.status)",
        "- Checked at (UTC): $($Entry.checked_at_utc)",
        "- Expires at (UTC): $($Entry.expires_at_utc)",
        "- Blocker: $(Protect-ReadinessText $Entry.blocker)",
        "- User action: $(Protect-ReadinessText $Entry.user_action)",
        "- Repair attempted: $($Entry.repair_attempted)",
        "- Canary output summary: $(Protect-ReadinessText (($CanaryOutput | Out-String).Trim() | Select-Object -First 1))"
    ) | Set-Content -LiteralPath $path -Encoding UTF8
    $path
}

function Invoke-ToolReadinessProbe {
    param(
        [Parameter(Mandatory)][string]$ProjectRoot,
        [Parameter(Mandatory)][string]$ToolId,
        [Parameter(Mandatory)][string]$TaskNeed,
        [AllowNull()][string]$CanaryQuery,
        [switch]$AllowLocalToolMaintenance
    )

    $adapter = Get-ToolAdapter -ToolId $ToolId
    $probe = switch ($adapter.handler) {
        'MediaCrawler' { Invoke-MediaCrawlerCompatibilityProbe -ToolRoot $env:SMART_CODEX_MEDIACRAWLER_ROOT }
        'OpenCliReddit' { Invoke-OpenCliRedditAccessProbe -CanaryQuery $CanaryQuery }
        default { throw "Unreviewed adapter handler: $($adapter.handler)" }
    }
    $now = [DateTime]::UtcNow
    $entry = [pscustomobject]@{
        tool_id = $ToolId; task_need = $TaskNeed; status = $probe.Status; checked_at_utc = $now.ToString('o')
        expires_at_utc = if ($probe.Status -eq 'READY') { $now.AddHours([int]$adapter.freshness_hours).ToString('o') } else { '' }
        evidence_path = ''; blocker = $probe.Blocker; user_action = $probe.UserAction; repair_attempted = $false
    }
    $entry.evidence_path = Write-ToolReadinessEvidence -ProjectRoot $ProjectRoot -Entry $entry -CanaryOutput $probe.Output
    Set-ToolReadinessEntry -ProjectRoot $ProjectRoot -Entry $entry | Out-Null
    $entry
}

function Register-VerifiedToolReadiness {
    param(
        [Parameter(Mandatory)][string]$ProjectRoot,
        [Parameter(Mandatory)][string]$ToolId,
        [Parameter(Mandatory)][string]$TaskNeed,
        [Parameter(Mandatory)][string]$EvidenceSummary
    )

    $adapter = Get-ToolAdapter -ToolId $ToolId
    $now = [DateTime]::UtcNow
    $entry = [pscustomobject]@{
        tool_id = $ToolId; task_need = $TaskNeed; status = 'READY'; checked_at_utc = $now.ToString('o')
        expires_at_utc = $now.AddHours([int]$adapter.freshness_hours).ToString('o')
        evidence_path = ''; blocker = ''; user_action = ''; repair_attempted = $false
    }
    $entry.evidence_path = Write-ToolReadinessEvidence -ProjectRoot $ProjectRoot -Entry $entry -CanaryOutput $EvidenceSummary
    Set-ToolReadinessEntry -ProjectRoot $ProjectRoot -Entry $entry | Out-Null
    $entry
}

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

Export-ModuleMember -Function Protect-ReadinessText, Initialize-ToolReadiness, Get-ToolReadinessState, Set-ToolReadinessEntry, Test-ToolReadinessState, Get-ToolAdapter, Invoke-ReadinessRepair, Invoke-MediaCrawlerCompatibilityProbe, Test-MediaCrawlerCommentOption, Get-MediaCrawlerCanaryStatus, Test-MediaCrawlerCdpPort, Invoke-MediaCrawlerWrapperRepair, Invoke-OpenCliRedditAccessProbe, Invoke-ToolReadinessProbe, Register-VerifiedToolReadiness
