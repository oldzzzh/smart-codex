Set-StrictMode -Version Latest

$script:ValidReadinessStatuses = @('UNKNOWN', 'READY', 'REPAIRING', 'ACTION_REQUIRED', 'BLOCKED', 'NOT_NEEDED')
$script:ValidReadinessRequirements = @('REQUIRED_NOW', 'REQUIRED_LATER', 'OPTIONAL', 'NOT_NEEDED')
$script:ValidCanaryKinds = @('NONE', 'DIAGNOSTIC', 'REAL_TASK')

function Get-ReadinessProperty {
    param(
        [AllowNull()]$Object,
        [Parameter(Mandatory)][string]$Name,
        [AllowNull()]$Default = ''
    )

    if ($null -ne $Object -and $Object.PSObject.Properties.Name -contains $Name) {
        return $Object.$Name
    }
    return $Default
}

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
        "- Requirement: $(Get-ReadinessProperty -Object $Entry -Name 'requirement' -Default 'REQUIRED_NOW')",
        "- Required by stage: $(Protect-ReadinessText (Get-ReadinessProperty -Object $Entry -Name 'required_by_stage'))",
        "- Status: $($Entry.status)",
        "- Canary kind: $(Get-ReadinessProperty -Object $Entry -Name 'canary_kind' -Default 'NONE')",
        "- Checked at (UTC): $($Entry.checked_at_utc)",
        "- Expires at (UTC): $($Entry.expires_at_utc)",
        "- Resolution: $(Protect-ReadinessText (Get-ReadinessProperty -Object $Entry -Name 'resolution'))",
        "- Fallback: $(Protect-ReadinessText (Get-ReadinessProperty -Object $Entry -Name 'fallback'))",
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
        requirement = 'REQUIRED_NOW'; required_by_stage = 'START'
        canary_kind = if ($probe.Status -eq 'READY') { 'REAL_TASK' } else { 'DIAGNOSTIC' }
        resolution = $ToolId; fallback = ''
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

    $state = Get-ToolReadinessState -ProjectRoot $ProjectRoot
    $existing = @($state.entries | Where-Object { $_.tool_id -eq $ToolId } | Select-Object -First 1)
    $existingEntry = if ($existing.Count -gt 0) { $existing[0] } else { $null }
    $freshnessHours = 24
    try {
        $adapter = Get-ToolAdapter -ToolId $ToolId
        $freshnessHours = [int]$adapter.freshness_hours
    }
    catch {
        if ($existing.Count -eq 0) {
            throw
        }
    }
    $now = [DateTime]::UtcNow
    $entry = [pscustomobject]@{
        tool_id = $ToolId; task_need = $TaskNeed; status = 'READY'; checked_at_utc = $now.ToString('o')
        expires_at_utc = $now.AddHours($freshnessHours).ToString('o')
        evidence_path = ''; blocker = ''; user_action = ''; repair_attempted = $false
        requirement = [string](Get-ReadinessProperty -Object $existingEntry -Name 'requirement' -Default 'REQUIRED_NOW')
        required_by_stage = [string](Get-ReadinessProperty -Object $existingEntry -Name 'required_by_stage' -Default 'START')
        canary_kind = 'REAL_TASK'
        resolution = [string](Get-ReadinessProperty -Object $existingEntry -Name 'resolution' -Default $ToolId)
        fallback = [string](Get-ReadinessProperty -Object $existingEntry -Name 'fallback')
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
        [pscustomobject]@{
            schema_version = 2
            project_start = [pscustomobject]@{
                assessed_at_utc = $null
                scope = $null
                current_stage = 'START'
            }
            entries = @()
        } |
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
    if ([int]$State.schema_version -notin @(1, 2)) {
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
        if ([int]$State.schema_version -eq 2) {
            $requirement = [string](Get-ReadinessProperty -Object $entry -Name 'requirement')
            $canaryKind = [string](Get-ReadinessProperty -Object $entry -Name 'canary_kind' -Default 'NONE')
            if ($requirement -notin $script:ValidReadinessRequirements) {
                $errors.Add("Unsupported readiness requirement: $requirement")
            }
            if ($canaryKind -notin $script:ValidCanaryKinds) {
                $errors.Add("Unsupported canary kind: $canaryKind")
            }
            if ($requirement -eq 'REQUIRED_LATER' -and [string]::IsNullOrWhiteSpace([string](Get-ReadinessProperty -Object $entry -Name 'required_by_stage'))) {
                $errors.Add("REQUIRED_LATER entry $($entry.tool_id) requires required_by_stage.")
            }
            if ($requirement -eq 'NOT_NEEDED' -and [string]$entry.status -ne 'NOT_NEEDED') {
                $errors.Add("NOT_NEEDED entry $($entry.tool_id) must use NOT_NEEDED status.")
            }
        }
        $evidencePath = if ($entry.PSObject.Properties.Name -contains 'evidence_path') { [string]$entry.evidence_path } else { '' }
        $expiresAtUtc = if ($entry.PSObject.Properties.Name -contains 'expires_at_utc') { [string]$entry.expires_at_utc } else { '' }
        if ([string]$entry.status -eq 'READY' -and ([string]::IsNullOrWhiteSpace($evidencePath) -or [string]::IsNullOrWhiteSpace($expiresAtUtc))) {
            $errors.Add("READY entry $($entry.tool_id) requires evidence_path and expires_at_utc.")
        }
    }

    [pscustomobject]@{ Ok = ($errors.Count -eq 0); Errors = @($errors); Warnings = @() }
}

function Set-ProjectStartDependencyPlan {
    param(
        [Parameter(Mandatory)][string]$ProjectRoot,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Scope,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$CurrentStage,
        [Parameter(Mandatory)][object[]]$Dependencies
    )

    $state = Get-ToolReadinessState -ProjectRoot $ProjectRoot
    $seen = @{}
    $plannedEntries = New-Object System.Collections.Generic.List[object]

    foreach ($dependency in @($Dependencies)) {
        $dependencyId = [string](Get-ReadinessProperty -Object $dependency -Name 'dependency_id')
        $purpose = [string](Get-ReadinessProperty -Object $dependency -Name 'purpose')
        $requirement = [string](Get-ReadinessProperty -Object $dependency -Name 'requirement')
        $requiredByStage = [string](Get-ReadinessProperty -Object $dependency -Name 'required_by_stage')
        if ([string]::IsNullOrWhiteSpace($dependencyId)) { throw 'Project-start dependency is missing dependency_id.' }
        if ([string]::IsNullOrWhiteSpace($purpose)) { throw "Dependency $dependencyId is missing purpose." }
        if ($requirement -notin $script:ValidReadinessRequirements) { throw "Unsupported dependency requirement: $requirement" }
        if ($seen.ContainsKey($dependencyId)) { throw "Duplicate dependency_id: $dependencyId" }
        if ($requirement -eq 'REQUIRED_LATER' -and [string]::IsNullOrWhiteSpace($requiredByStage)) {
            throw "REQUIRED_LATER dependency $dependencyId requires required_by_stage."
        }
        $seen[$dependencyId] = $true

        $existing = @($state.entries | Where-Object { $_.tool_id -eq $dependencyId } | Select-Object -First 1)
        $existingEntry = if ($existing.Count -gt 0) { $existing[0] } else { $null }
        $status = if ($requirement -eq 'NOT_NEEDED') {
            'NOT_NEEDED'
        }
        else {
            [string](Get-ReadinessProperty -Object $existingEntry -Name 'status' -Default 'UNKNOWN')
        }
        $plannedEntries.Add([pscustomobject][ordered]@{
            tool_id = Protect-ReadinessText $dependencyId
            task_need = Protect-ReadinessText $purpose
            requirement = $requirement
            required_by_stage = Protect-ReadinessText $requiredByStage
            status = $status
            checked_at_utc = [string](Get-ReadinessProperty -Object $existingEntry -Name 'checked_at_utc')
            expires_at_utc = [string](Get-ReadinessProperty -Object $existingEntry -Name 'expires_at_utc')
            evidence_path = Protect-ReadinessText ([string](Get-ReadinessProperty -Object $existingEntry -Name 'evidence_path'))
            canary_kind = [string](Get-ReadinessProperty -Object $existingEntry -Name 'canary_kind' -Default 'NONE')
            resolution = Protect-ReadinessText ([string](Get-ReadinessProperty -Object $dependency -Name 'resolution'))
            fallback = Protect-ReadinessText ([string](Get-ReadinessProperty -Object $dependency -Name 'fallback'))
            blocker = Protect-ReadinessText ([string](Get-ReadinessProperty -Object $existingEntry -Name 'blocker'))
            user_action = Protect-ReadinessText ([string](Get-ReadinessProperty -Object $existingEntry -Name 'user_action'))
            repair_attempted = [bool](Get-ReadinessProperty -Object $existingEntry -Name 'repair_attempted' -Default $false)
        })
    }

    $state.schema_version = 2
    if ($state.PSObject.Properties.Name -contains 'project_start') {
        $state.project_start = [pscustomobject]@{
            assessed_at_utc = [DateTime]::UtcNow.ToString('o')
            scope = Protect-ReadinessText $Scope
            current_stage = Protect-ReadinessText $CurrentStage
        }
    }
    else {
        $state | Add-Member -NotePropertyName project_start -NotePropertyValue ([pscustomobject]@{
            assessed_at_utc = [DateTime]::UtcNow.ToString('o')
            scope = Protect-ReadinessText $Scope
            current_stage = Protect-ReadinessText $CurrentStage
        })
    }
    $state.entries = $plannedEntries.ToArray()
    $state | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Get-ToolReadinessPath -ProjectRoot $ProjectRoot) -Encoding UTF8
    Get-ToolReadinessState -ProjectRoot $ProjectRoot
}

function Set-ProjectReadinessStage {
    param(
        [Parameter(Mandatory)][string]$ProjectRoot,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Stage
    )

    $state = Get-ToolReadinessState -ProjectRoot $ProjectRoot
    if ([int]$state.schema_version -ne 2 -or $null -eq (Get-ReadinessProperty -Object $state -Name 'project_start' -Default $null)) {
        throw 'Project readiness stage requires schema version 2 and a project-start plan.'
    }
    $state.project_start.current_stage = Protect-ReadinessText $Stage
    $state | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Get-ToolReadinessPath -ProjectRoot $ProjectRoot) -Encoding UTF8
    Get-ToolReadinessState -ProjectRoot $ProjectRoot
}

function Test-ProjectStartReadiness {
    param(
        [Parameter(Mandatory)]$State,
        [Parameter(Mandatory)][ValidateSet('L0', 'L1', 'L2', 'L3')][string]$RiskLevel
    )

    if ($RiskLevel -in @('L0', 'L1')) {
        return [pscustomobject]@{ Ok = $true; Legacy = $false; Errors = @(); Warnings = @(); ActiveDependencies = @() }
    }
    if ([int]$State.schema_version -eq 1) {
        return [pscustomobject]@{
            Ok = $true
            Legacy = $true
            Errors = @()
            Warnings = @('Legacy readiness schema: project-start dependency planning has not been adopted.')
            ActiveDependencies = @()
        }
    }

    $errors = New-Object System.Collections.Generic.List[string]
    $projectStart = Get-ReadinessProperty -Object $State -Name 'project_start' -Default $null
    if ($null -eq $projectStart -or [string]::IsNullOrWhiteSpace([string](Get-ReadinessProperty -Object $projectStart -Name 'assessed_at_utc'))) {
        $errors.Add("$RiskLevel requires a project-start dependency assessment before material work.")
        return [pscustomobject]@{ Ok = $false; Legacy = $false; Errors = @($errors); Warnings = @(); ActiveDependencies = @() }
    }

    $currentStage = [string](Get-ReadinessProperty -Object $projectStart -Name 'current_stage' -Default 'START')
    $active = New-Object System.Collections.Generic.List[string]
    foreach ($entry in @($State.entries)) {
        $requirement = [string](Get-ReadinessProperty -Object $entry -Name 'requirement')
        $requiredByStage = [string](Get-ReadinessProperty -Object $entry -Name 'required_by_stage')
        $isActive = $requirement -eq 'REQUIRED_NOW' -or ($requirement -eq 'REQUIRED_LATER' -and $requiredByStage -eq $currentStage)
        if (-not $isActive) { continue }

        $active.Add([string]$entry.tool_id)
        if ([string]$entry.status -ne 'READY') {
            $errors.Add("Required dependency $($entry.tool_id) is $($entry.status) for stage $currentStage.")
            continue
        }
        if ([string](Get-ReadinessProperty -Object $entry -Name 'canary_kind' -Default 'NONE') -ne 'REAL_TASK') {
            $errors.Add("Required dependency $($entry.tool_id) needs a REAL_TASK canary; doctor/version diagnostics are insufficient.")
        }
        $evidencePath = [string](Get-ReadinessProperty -Object $entry -Name 'evidence_path')
        if ([string]::IsNullOrWhiteSpace($evidencePath)) {
            $errors.Add("Required dependency $($entry.tool_id) is missing linked canary evidence.")
        }
        $expiresText = [string](Get-ReadinessProperty -Object $entry -Name 'expires_at_utc')
        $expires = [DateTime]::MinValue
        if ([string]::IsNullOrWhiteSpace($expiresText) -or -not [DateTime]::TryParse($expiresText, [ref]$expires) -or $expires.ToUniversalTime() -le [DateTime]::UtcNow) {
            $errors.Add("Required dependency $($entry.tool_id) has missing or expired readiness evidence.")
        }
    }

    [pscustomobject]@{
        Ok = ($errors.Count -eq 0)
        Legacy = $false
        Errors = @($errors)
        Warnings = @()
        ActiveDependencies = $active.ToArray()
    }
}

function Set-ToolReadinessEntry {
    param(
        [Parameter(Mandatory)][string]$ProjectRoot,
        [Parameter(Mandatory)]$Entry
    )

    $state = Get-ToolReadinessState -ProjectRoot $ProjectRoot
    $existing = @($state.entries | Where-Object { $_.tool_id -eq [string]$Entry.tool_id } | Select-Object -First 1)
    $existingEntry = if ($existing.Count -gt 0) { $existing[0] } else { $null }
    $cleanEntry = [ordered]@{
        tool_id = Protect-ReadinessText ([string]$Entry.tool_id)
        task_need = Protect-ReadinessText ([string]$Entry.task_need)
        requirement = [string](Get-ReadinessProperty -Object $Entry -Name 'requirement' -Default (Get-ReadinessProperty -Object $existingEntry -Name 'requirement' -Default 'REQUIRED_NOW'))
        required_by_stage = Protect-ReadinessText ([string](Get-ReadinessProperty -Object $Entry -Name 'required_by_stage' -Default (Get-ReadinessProperty -Object $existingEntry -Name 'required_by_stage' -Default 'START')))
        status = [string]$Entry.status
        checked_at_utc = [string]$Entry.checked_at_utc
        expires_at_utc = [string]$Entry.expires_at_utc
        evidence_path = Protect-ReadinessText ([string]$Entry.evidence_path)
        canary_kind = [string](Get-ReadinessProperty -Object $Entry -Name 'canary_kind' -Default (Get-ReadinessProperty -Object $existingEntry -Name 'canary_kind' -Default 'NONE'))
        resolution = Protect-ReadinessText ([string](Get-ReadinessProperty -Object $Entry -Name 'resolution' -Default (Get-ReadinessProperty -Object $existingEntry -Name 'resolution')))
        fallback = Protect-ReadinessText ([string](Get-ReadinessProperty -Object $Entry -Name 'fallback' -Default (Get-ReadinessProperty -Object $existingEntry -Name 'fallback')))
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

Export-ModuleMember -Function Protect-ReadinessText, Initialize-ToolReadiness, Get-ToolReadinessState, Set-ToolReadinessEntry, Test-ToolReadinessState, Set-ProjectStartDependencyPlan, Set-ProjectReadinessStage, Test-ProjectStartReadiness, Get-ToolAdapter, Invoke-ReadinessRepair, Invoke-MediaCrawlerCompatibilityProbe, Test-MediaCrawlerCommentOption, Get-MediaCrawlerCanaryStatus, Test-MediaCrawlerCdpPort, Invoke-MediaCrawlerWrapperRepair, Invoke-OpenCliRedditAccessProbe, Invoke-ToolReadinessProbe, Register-VerifiedToolReadiness
