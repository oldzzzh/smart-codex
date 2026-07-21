Set-StrictMode -Version Latest

function Get-SmartCodexRoot {
    Split-Path -Parent $PSScriptRoot
}

function Read-SmartJson {
    param([Parameter(Mandatory)][string]$Path)

    Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json
}

function Write-SmartJson {
    param(
        [Parameter(Mandatory)]$Value,
        [Parameter(Mandatory)][string]$Path
    )

    $temporaryPath = "$Path.tmp"
    $Value | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $temporaryPath -Encoding UTF8
    Move-Item -LiteralPath $temporaryPath -Destination $Path -Force
}

function Initialize-SmartProject {
    param(
        [Parameter(Mandatory)][string]$ProjectRoot,
        [Parameter(Mandatory)][string]$ProjectName,
        [Parameter(Mandatory)][string]$ProjectType
    )

    $stateRoot = Join-Path $ProjectRoot '.smart-codex'
    if (Test-Path -LiteralPath $stateRoot) {
        return [pscustomobject]@{
            Created = $false
            StateRoot = $stateRoot
        }
    }

    @(
        $stateRoot,
        (Join-Path $stateRoot 'contracts'),
        (Join-Path $stateRoot 'decisions'),
        (Join-Path $stateRoot 'evidence'),
        (Join-Path $stateRoot 'handoff'),
        (Join-Path $stateRoot 'private')
    ) | ForEach-Object {
        New-Item -ItemType Directory -Path $_ -Force | Out-Null
    }

    $now = [DateTime]::UtcNow.ToString('o')
    $projectId = [guid]::NewGuid().ToString()
    $templateRoot = Join-Path (Get-SmartCodexRoot) 'templates\project'

    $manifest = Get-Content -LiteralPath (Join-Path $templateRoot 'manifest.json') -Raw -Encoding UTF8
    $manifest = $manifest.Replace('__PROJECT_ID__', $projectId).Replace('__PROJECT_NAME__', $ProjectName).Replace('__PROJECT_TYPE__', $ProjectType).Replace('__CREATED_AT_UTC__', $now)

    $state = Get-Content -LiteralPath (Join-Path $templateRoot 'state.json') -Raw -Encoding UTF8
    $state = $state.Replace('__CREATED_AT_UTC__', $now)

    Set-Content -LiteralPath (Join-Path $stateRoot 'manifest.json') -Value $manifest -Encoding UTF8
    Set-Content -LiteralPath (Join-Path $stateRoot 'state.json') -Value $state -Encoding UTF8
    Copy-Item -LiteralPath (Join-Path $templateRoot 'tool-readiness.json') -Destination (Join-Path $stateRoot 'tool-readiness.json')
    Copy-Item -LiteralPath (Join-Path $templateRoot 'handoff\current.md') -Destination (Join-Path $stateRoot 'handoff\current.md')
    Copy-Item -LiteralPath (Join-Path $templateRoot 'decisions\product-decision-record.md') -Destination (Join-Path $stateRoot 'decisions\product-decision-record.md')
    Copy-Item -LiteralPath (Join-Path $templateRoot 'evidence\ui-evidence-record.md') -Destination (Join-Path $stateRoot 'evidence\ui-evidence-record.md')
    Copy-Item -LiteralPath (Join-Path $templateRoot 'evidence\pilot-review.md') -Destination (Join-Path $stateRoot 'evidence\pilot-review.md')

    return [pscustomobject]@{
        Created = $true
        StateRoot = $stateRoot
        ProjectId = $projectId
    }
}

function Get-SmartProjectState {
    param([Parameter(Mandatory)][string]$ProjectRoot)

    Read-SmartJson -Path (Join-Path $ProjectRoot '.smart-codex\state.json')
}

function Test-SmartProject {
    param([Parameter(Mandatory)][string]$ProjectRoot)

    $errors = New-Object System.Collections.Generic.List[string]
    foreach ($fileName in @('manifest.json', 'state.json')) {
        $path = Join-Path $ProjectRoot ".smart-codex\$fileName"
        if (-not (Test-Path -LiteralPath $path)) {
            $errors.Add("Missing .smart-codex\$fileName")
        }
    }

    if ($errors.Count -eq 0) {
        try {
            $state = Get-SmartProjectState -ProjectRoot $ProjectRoot
            if ([int]$state.schema_version -ne 1) {
                $errors.Add('Unsupported state schema version.')
            }
        }
        catch {
            $errors.Add("Invalid state JSON: $($_.Exception.Message)")
        }
    }

    return [pscustomobject]@{
        Ok = ($errors.Count -eq 0)
        Errors = @($errors)
        Warnings = @()
    }
}

Export-ModuleMember -Function Initialize-SmartProject, Get-SmartProjectState, Test-SmartProject
