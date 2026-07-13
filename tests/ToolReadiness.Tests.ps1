$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\TestHarness.ps1"

$modulePath = Join-Path $PSScriptRoot '..\src\ToolReadiness.psm1'
Import-Module $modulePath -Force
$coreModulePath = Join-Path $PSScriptRoot '..\src\SmartCodex.Core.psm1'
Import-Module $coreModulePath -Force

$root = Join-Path $env:TEMP ("smart-codex-readiness-test-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $root | Out-Null

try {
    Initialize-SmartProject -ProjectRoot $root -ProjectName 'Readiness Test' -ProjectType 'tool' | Out-Null
    $redacted = Protect-ReadinessText -Text 'authorization=secret --user-data-dir C:\\profile'
    Assert-True ($redacted -match 'authorization=\[REDACTED\]') 'Readiness text must redact authorization values.'
    Assert-True ($redacted -match '--user-data-dir \[REDACTED\]') 'Readiness text must redact browser profile paths.'

    $state = Initialize-ToolReadiness -ProjectRoot $root
    Assert-True (Test-Path (Join-Path $root '.smart-codex\tool-readiness.json')) 'Readiness state must be created.'
    Assert-True (Test-ToolReadinessState -State $state).Ok 'Fresh readiness state must validate.'

    $invalid = [pscustomobject]@{
        schema_version = 1
        entries = @([pscustomobject]@{ tool_id = 'x'; status = 'READY' })
    }
    Assert-True (-not (Test-ToolReadinessState -State $invalid).Ok) 'READY without evidence and expiry must be invalid.'

    Assert-Equal 'mediacrawler-xiaohongshu' (Get-ToolAdapter -ToolId 'mediacrawler-xiaohongshu').tool_id 'MediaCrawler adapter must be registered.'
    Assert-Equal 'opencli-reddit' (Get-ToolAdapter -ToolId 'opencli-reddit').tool_id 'OpenCLI adapter must be registered.'
    $repair = Invoke-ReadinessRepair -RepairAction { param($attempt) $false } -MaximumAttempts 1
    Assert-Equal 1 $repair.Attempts 'Safe repair must run at most once.'
    Assert-True (-not $repair.Succeeded) 'Failed repair must not be marked ready.'

    $wrapperPath = Join-Path $root 'run_media_crawler.ps1'
    Set-Content -LiteralPath $wrapperPath -Value "'--max_comments_count_single_note', `$CommentsPerContent," -Encoding UTF8
    Assert-True (Invoke-MediaCrawlerWrapperRepair -WrapperPath $wrapperPath) 'Owned wrapper argument repair must report success.'
    $wrapper = Get-Content -LiteralPath $wrapperPath -Raw -Encoding UTF8
    Assert-True ($wrapper -match '--max_comments_count_singlenotes') 'MediaCrawler wrapper must use installed plural option.'
    Assert-True (-not ($wrapper -match '--max_comments_count_single_note\b')) 'MediaCrawler wrapper must not use obsolete singular option.'
    Assert-True (Test-MediaCrawlerCommentOption -SourceText 'parser.add_argument("--max_comments_count_singlenotes")') 'Installed MediaCrawler source must prove the plural comment option.'
    Assert-True (-not (Test-MediaCrawlerCommentOption -SourceText 'parser.add_argument("--max_comments_count_single_note")')) 'Obsolete singular option must not satisfy compatibility.'
    Assert-Equal 'ACTION_REQUIRED' (Get-MediaCrawlerCanaryStatus -IsCompatible $true).Status 'A compatible QR-login crawler still requires user action before its real canary.'

    $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, 0)
    $listener.Start()
    try {
        $port = ([System.Net.IPEndPoint]$listener.LocalEndpoint).Port
        Assert-True (Test-MediaCrawlerCdpPort -Port $port) 'Open local CDP port must be reported ready.'
    }
    finally {
        $listener.Stop()
    }

    $verified = Register-VerifiedToolReadiness -ProjectRoot $root -ToolId 'opencli-reddit' -TaskNeed 'Bounded Reddit evidence' -EvidenceSummary 'Real canary returned public results.'
    Assert-Equal 'READY' $verified.status 'Verified real canary must update readiness to READY.'
    Assert-True (Test-Path -LiteralPath $verified.evidence_path) 'Verified readiness must create durable evidence.'

    $unknownRejected = $false
    try { Get-ToolAdapter -ToolId 'not-in-registry' | Out-Null } catch { $unknownRejected = $true }
    Assert-True $unknownRejected 'Unknown tools must be rejected by the reviewed registry.'

    $statusScript = Join-Path $PSScriptRoot '..\scripts\status.ps1'
    $statusOutput = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $statusScript -ProjectRoot $root
    Assert-True ([bool]($statusOutput -match 'Tool readiness:')) 'Status must show readiness summary.'
}
finally {
    Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
}

Complete-TestRun
