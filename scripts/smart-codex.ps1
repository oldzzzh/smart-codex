param(
    [Parameter(Mandatory, Position = 0)][ValidateSet('init', 'status', 'check', 'bind-authority', 'lean-check', 'product-ui-check')][string]$Command,
    [Parameter(Mandatory)][string]$ProjectRoot,
    [string]$ProjectName,
    [string]$ProjectType,
    [ValidateSet('L0', 'L1', 'L2', 'L3')][string]$RiskLevel,
    [ValidateSet('NORMAL', 'PREPARE', 'HANDOFF_RECOMMENDED', 'HANDOFF_REQUIRED')][string]$ContextHealth,
    [switch]$RequiresProductDecision,
    [switch]$IsUiWork,
    [string]$ProductDecisionPath,
    [string]$UiEvidencePath,
    [string]$Entrypoint,
    [string[]]$Artifact = @(),
    [string]$RuntimeRoot
)

$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($RuntimeRoot)) {
    $bundledRuntime = Join-Path $PSScriptRoot 'runtime'
    $RuntimeRoot = if (Test-Path -LiteralPath $bundledRuntime) { $bundledRuntime } else { Split-Path -Parent $PSScriptRoot }
}

$scriptRoot = Join-Path $RuntimeRoot 'scripts'
switch ($Command) {
    'init' {
        if ([string]::IsNullOrWhiteSpace($ProjectName) -or [string]::IsNullOrWhiteSpace($ProjectType)) {
            throw 'init requires -ProjectName and -ProjectType.'
        }
        & (Join-Path $scriptRoot 'init-project.ps1') -ProjectRoot $ProjectRoot -ProjectName $ProjectName -ProjectType $ProjectType
    }
    'status' { & (Join-Path $scriptRoot 'status.ps1') -ProjectRoot $ProjectRoot }
    'check' { & (Join-Path $scriptRoot 'check.ps1') -ProjectRoot $ProjectRoot }
    'bind-authority' {
        if ([string]::IsNullOrWhiteSpace($Entrypoint)) { throw 'bind-authority requires -Entrypoint.' }
        & (Join-Path $scriptRoot 'bind-authority.ps1') -ProjectRoot $ProjectRoot -Entrypoint $Entrypoint -Artifact $Artifact
    }
    'lean-check' {
        if ([string]::IsNullOrWhiteSpace($RiskLevel) -or [string]::IsNullOrWhiteSpace($ContextHealth)) {
            throw 'lean-check requires -RiskLevel and -ContextHealth.'
        }
        & (Join-Path $scriptRoot 'lean-check.ps1') -ProjectRoot $ProjectRoot -RiskLevel $RiskLevel -ContextHealth $ContextHealth
    }
    'product-ui-check' {
        if ([string]::IsNullOrWhiteSpace($RiskLevel)) { throw 'product-ui-check requires -RiskLevel.' }
        & (Join-Path $scriptRoot 'product-ui-check.ps1') -ProjectRoot $ProjectRoot -RiskLevel $RiskLevel -RequiresProductDecision:$RequiresProductDecision -IsUiWork:$IsUiWork -ProductDecisionPath $ProductDecisionPath -UiEvidencePath $UiEvidencePath
    }
}
