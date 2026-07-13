$script:Failures = New-Object System.Collections.Generic.List[string]

function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) {
        $script:Failures.Add($Message)
    }
}

function Assert-Equal($Expected, $Actual, [string]$Message) {
    if ($Expected -ne $Actual) {
        $script:Failures.Add("$Message Expected=[$Expected] Actual=[$Actual]")
    }
}

function Complete-TestRun {
    if ($script:Failures.Count -gt 0) {
        $script:Failures | ForEach-Object { Write-Error $_ }
        exit 1
    }

    Write-Output 'PASS: all assertions succeeded.'
}
