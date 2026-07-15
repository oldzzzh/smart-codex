Set-StrictMode -Version Latest

function Get-ProductEvidenceLabel {
    param(
        [switch]$HasDirectEvidence,
        [switch]$HasObservableProxy
    )

    if ($HasDirectEvidence) { return 'VERIFIED' }
    if ($HasObservableProxy) { return 'PROXY' }
    return 'ASSUMPTION'
}

function Get-MarkdownSectionBody {
    param(
        [Parameter(Mandatory)][string]$Content,
        [Parameter(Mandatory)][string]$Heading
    )

    $pattern = "(?ms)^##\s+$([regex]::Escape($Heading))\s*\r?\n(?<body>.*?)(?=^##\s+|\z)"
    $match = [regex]::Match($Content, $pattern)
    if (-not $match.Success) { return $null }
    return $match.Groups['body'].Value.Trim()
}

function New-RecordValidationResult {
    param([string[]]$Errors)

    [pscustomobject]@{
        Ok = ($Errors.Count -eq 0)
        Errors = @($Errors)
    }
}

function Test-ProductDecisionRecord {
    param([Parameter(Mandatory)][string]$Path)

    $errors = New-Object System.Collections.Generic.List[string]
    if (-not (Test-Path -LiteralPath $Path)) {
        $errors.Add("Missing product decision record: $Path")
        return New-RecordValidationResult -Errors @($errors)
    }

    $content = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    $requiredSections = @('User and scenario', 'Problem', 'Success evidence', 'Non-goals', 'Fragile assumption', 'Verdict')
    foreach ($heading in $requiredSections) {
        $body = Get-MarkdownSectionBody -Content $content -Heading $heading
        if ([string]::IsNullOrWhiteSpace($body)) {
            $errors.Add("Missing content for product decision section: $heading")
        }
    }

    $evidence = Get-MarkdownSectionBody -Content $content -Heading 'Success evidence'
    $labels = @([regex]::Matches($evidence, '(?m)^\s*-\s*\[(VERIFIED|PROXY|ASSUMPTION)\]\s+\S+') | ForEach-Object { $_.Groups[1].Value })
    if ($labels.Count -eq 0) {
        $errors.Add('Success evidence must include a VERIFIED, PROXY, or ASSUMPTION label.')
    }

    $verdict = Get-MarkdownSectionBody -Content $content -Heading 'Verdict'
    if ($verdict -notmatch '^(Keep|Pivot|Stop|Build|VALIDATE_FIRST)$') {
        $errors.Add('Verdict must be Keep, Pivot, Stop, Build, or VALIDATE_FIRST.')
    }
    elseif ($labels.Count -gt 0 -and @($labels | Where-Object { $_ -in @('VERIFIED', 'PROXY') }).Count -eq 0 -and $verdict -in @('Keep', 'Build')) {
        $errors.Add('ASSUMPTION-only evidence cannot support a Keep or Build verdict.')
    }

    return New-RecordValidationResult -Errors @($errors)
}

function Test-UiEvidenceRecord {
    param([Parameter(Mandatory)][string]$Path)

    $errors = New-Object System.Collections.Generic.List[string]
    if (-not (Test-Path -LiteralPath $Path)) {
        $errors.Add("Missing UI evidence record: $Path")
        return New-RecordValidationResult -Errors @($errors)
    }

    $content = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    foreach ($heading in @('Visual source', 'Normal task evidence', 'State coverage', 'Content resilience', 'Key interaction')) {
        $body = Get-MarkdownSectionBody -Content $content -Heading $heading
        if ([string]::IsNullOrWhiteSpace($body)) {
            $errors.Add("Missing content for UI evidence section: $heading")
        }
    }

    return New-RecordValidationResult -Errors @($errors)
}

Export-ModuleMember -Function Get-ProductEvidenceLabel, Test-ProductDecisionRecord, Test-UiEvidenceRecord
