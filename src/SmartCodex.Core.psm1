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

function Resolve-SmartProjectFile {
    param(
        [Parameter(Mandatory)][string]$ProjectRoot,
        [Parameter(Mandatory)][string]$Path
    )

    $root = [IO.Path]::GetFullPath($ProjectRoot).TrimEnd([char[]]@('\', '/'))
    $candidate = if ([IO.Path]::IsPathRooted($Path)) {
        [IO.Path]::GetFullPath($Path)
    }
    else {
        [IO.Path]::GetFullPath((Join-Path $root $Path))
    }
    $prefix = $root + [IO.Path]::DirectorySeparatorChar
    if (-not $candidate.Equals($root, [StringComparison]::OrdinalIgnoreCase) -and
        -not $candidate.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Authority path is outside the project root: $Path"
    }
    if (-not (Test-Path -LiteralPath $candidate -PathType Leaf)) {
        throw "Authority file does not exist: $Path"
    }

    [pscustomobject]@{
        FullPath = $candidate
        RelativePath = $candidate.Substring($root.Length).TrimStart([char[]]@('\', '/')).Replace('\', '/')
    }
}

function Set-SmartCurrentAuthority {
    param(
        [Parameter(Mandatory)][string]$ProjectRoot,
        [Parameter(Mandatory)][string]$Entrypoint,
        [string[]]$Artifacts = @()
    )

    $state = Get-SmartProjectState -ProjectRoot $ProjectRoot
    $resolvedEntrypoint = Resolve-SmartProjectFile -ProjectRoot $ProjectRoot -Path $Entrypoint
    $seen = @{}
    $seen[$resolvedEntrypoint.RelativePath.ToLowerInvariant()] = $true
    $resolvedArtifacts = @()
    foreach ($artifact in @($Artifacts)) {
        if ([string]::IsNullOrWhiteSpace($artifact)) { continue }
        $resolved = Resolve-SmartProjectFile -ProjectRoot $ProjectRoot -Path $artifact
        $key = $resolved.RelativePath.ToLowerInvariant()
        if ($seen.ContainsKey($key)) {
            throw "Authority paths must be unique: $($resolved.RelativePath)"
        }
        $seen[$key] = $true
        $resolvedArtifacts += [pscustomobject]@{
            path = $resolved.RelativePath
            sha256 = (Get-FileHash -LiteralPath $resolved.FullPath -Algorithm SHA256).Hash
        }
    }

    $gitHead = $null
    try {
        $gitHeadText = (& git -C $ProjectRoot rev-parse HEAD 2>$null | Select-Object -First 1)
        if ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace($gitHeadText)) {
            $gitHead = [string]$gitHeadText
        }
    }
    catch { $gitHead = $null }

    $state.current_authority = [pscustomobject]@{
        entrypoint = $resolvedEntrypoint.RelativePath
        entrypoint_sha256 = (Get-FileHash -LiteralPath $resolvedEntrypoint.FullPath -Algorithm SHA256).Hash
        artifacts = @($resolvedArtifacts)
        bound_at_utc = [DateTime]::UtcNow.ToString('o')
        git_head = $gitHead
    }
    $state.updated_at_utc = [DateTime]::UtcNow.ToString('o')
    Write-SmartJson -Value $state -Path (Join-Path $ProjectRoot '.smart-codex\state.json')
    $state.current_authority
}

function Test-SmartCurrentAuthority {
    param(
        [Parameter(Mandatory)][string]$ProjectRoot,
        [Parameter(Mandatory)]$State
    )

    $errors = New-Object System.Collections.Generic.List[string]
    $warnings = New-Object System.Collections.Generic.List[string]
    if (-not ($State.PSObject.Properties.Name -contains 'current_authority') -or $null -eq $State.current_authority -or
        [string]::IsNullOrWhiteSpace([string]$State.current_authority.entrypoint)) {
        $warnings.Add('Current authority is unbound.')
        return [pscustomobject]@{ Ok = $true; Bound = $false; Errors = @(); Warnings = @($warnings) }
    }

    $items = @([pscustomobject]@{
        Role = 'entrypoint'
        Path = [string]$State.current_authority.entrypoint
        Hash = if ($State.current_authority.PSObject.Properties.Name -contains 'entrypoint_sha256') { [string]$State.current_authority.entrypoint_sha256 } else { '' }
    })
    foreach ($artifact in @($State.current_authority.artifacts)) {
        if ($artifact -is [string]) {
            $items += [pscustomobject]@{ Role = 'artifact'; Path = [string]$artifact; Hash = '' }
        }
        else {
            $artifactPath = if ($artifact.PSObject.Properties.Name -contains 'path') { [string]$artifact.path } else { '' }
            $artifactHash = if ($artifact.PSObject.Properties.Name -contains 'sha256') { [string]$artifact.sha256 } else { '' }
            $items += [pscustomobject]@{ Role = 'artifact'; Path = $artifactPath; Hash = $artifactHash }
        }
    }

    $seen = @{}
    foreach ($item in $items) {
        if ([string]::IsNullOrWhiteSpace($item.Path)) {
            $errors.Add("Current authority contains an empty $($item.Role) path.")
            continue
        }
        try {
            $resolved = Resolve-SmartProjectFile -ProjectRoot $ProjectRoot -Path $item.Path
            $key = $resolved.RelativePath.ToLowerInvariant()
            if ($seen.ContainsKey($key)) {
                $errors.Add("Current authority contains a duplicate path: $($resolved.RelativePath)")
                continue
            }
            $seen[$key] = $true
            if ([string]::IsNullOrWhiteSpace($item.Hash)) {
                $warnings.Add("Current authority path is not hash-bound; rebind it: $($resolved.RelativePath)")
            }
            else {
                $actualHash = (Get-FileHash -LiteralPath $resolved.FullPath -Algorithm SHA256).Hash
                if ($actualHash -ne $item.Hash) {
                    $errors.Add("Current authority drift detected: $($resolved.RelativePath)")
                }
            }
        }
        catch {
            $errors.Add($_.Exception.Message)
        }
    }

    if ($State.current_authority.PSObject.Properties.Name -contains 'git_head' -and
        -not [string]::IsNullOrWhiteSpace([string]$State.current_authority.git_head)) {
        try {
            $currentHead = (& git -C $ProjectRoot rev-parse HEAD 2>$null | Select-Object -First 1)
            if ($LASTEXITCODE -eq 0 -and $currentHead -ne [string]$State.current_authority.git_head) {
                $warnings.Add('Git HEAD changed after current authority was bound; file hashes remain authoritative.')
            }
        }
        catch { }
    }

    [pscustomobject]@{
        Ok = ($errors.Count -eq 0)
        Bound = $true
        Errors = @($errors)
        Warnings = @($warnings)
    }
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
    $warnings = New-Object System.Collections.Generic.List[string]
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
            $authorityResult = Test-SmartCurrentAuthority -ProjectRoot $ProjectRoot -State $state
            foreach ($authorityError in $authorityResult.Errors) { $errors.Add($authorityError) }
            foreach ($authorityWarning in $authorityResult.Warnings) { $warnings.Add($authorityWarning) }
        }
        catch {
            $errors.Add("Invalid state JSON: $($_.Exception.Message)")
        }
    }

    return [pscustomobject]@{
        Ok = ($errors.Count -eq 0)
        Errors = @($errors)
        Warnings = @($warnings)
    }
}

Export-ModuleMember -Function Initialize-SmartProject, Get-SmartProjectState, Set-SmartCurrentAuthority, Test-SmartCurrentAuthority, Test-SmartProject
