param(
    [Parameter(Mandatory)][string]$ProjectRoot,
    [Parameter(Mandatory)][string]$Entrypoint,
    [string[]]$Artifact = @()
)

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot\..\src\SmartCodex.Core.psm1" -Force

foreach ($required in @('manifest.json', 'state.json')) {
    if (-not (Test-Path -LiteralPath (Join-Path $ProjectRoot ".smart-codex\$required") -PathType Leaf)) {
        throw "Missing .smart-codex\$required"
    }
}
$state = Get-SmartProjectState -ProjectRoot $ProjectRoot
if ([int]$state.schema_version -ne 1) { throw 'Unsupported state schema version.' }

$authority = Set-SmartCurrentAuthority -ProjectRoot $ProjectRoot -Entrypoint $Entrypoint -Artifacts $Artifact
Write-Output "Bound entrypoint: $($authority.entrypoint)"
Write-Output "Bound artifacts: $(@($authority.artifacts).Count)"
Write-Output "Bound at: $($authority.bound_at_utc)"
