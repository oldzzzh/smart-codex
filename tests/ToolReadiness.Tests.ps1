$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\TestHarness.ps1"

$modulePath = Join-Path $PSScriptRoot '..\src\ToolReadiness.psm1'
Import-Module $modulePath -Force

$root = Join-Path $env:TEMP ("smart-codex-readiness-test-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $root | Out-Null

try {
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
}
finally {
    Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
}

Complete-TestRun
