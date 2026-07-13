param(
    [Parameter(Mandatory)][string]$ProjectRoot,
    [Parameter(Mandatory)][string]$ProjectName,
    [Parameter(Mandatory)][string]$ProjectType
)

Import-Module "$PSScriptRoot\..\src\SmartCodex.Core.psm1" -Force
Initialize-SmartProject -ProjectRoot $ProjectRoot -ProjectName $ProjectName -ProjectType $ProjectType | ConvertTo-Json
