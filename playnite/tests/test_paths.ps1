$ErrorActionPreference = "Stop"
Add-Type -Path @(
    "$PSScriptRoot/../Litsnow.Playnite/Services/LitsnowPath.cs",
    "$PSScriptRoot/LitsnowPathTests.cs"
)
[LitsnowPathTests]::Run()
Write-Host "Playnite Qt executable discovery tests passed"
