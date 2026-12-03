$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$dbtProject = Join-Path $projectRoot "atmosync_dbt"
$dbtExe = "C:\PythonTest\dbtenv\Scripts\dbt.exe"
$logDir = Join-Path $env:LOCALAPPDATA "AtmoSync\logs"

New-Item -ItemType Directory -Path $logDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$logFile = Join-Path $logDir "dbt_build_$timestamp.log"

"Build started: $(Get-Date)" | Out-File $logFile

Set-Location $dbtProject

$ErrorActionPreference = "Continue"
& $dbtExe build 2>&1 |
    Tee-Object -FilePath $logFile -Append

$result = $LASTEXITCODE

if ($result -ne 0) {
    "Build failed: $(Get-Date)" | Out-File $logFile -Append
    exit $result
}

"Build completed successfully: $(Get-Date)" |
    Out-File $logFile -Append

$pythonExe = Join-Path (Split-Path -Parent $dbtExe) "python.exe"
$alertScript = Join-Path $projectRoot "automation\send_alerts.py"

"Alert check started: $(Get-Date)" |
    Out-File $logFile -Append

& $pythonExe $alertScript 2>&1 |
    Tee-Object -FilePath $logFile -Append

$alertResult = $LASTEXITCODE

if ($alertResult -ne 0) {
    "Alert check failed: $(Get-Date)" |
        Out-File $logFile -Append
    exit $alertResult
}

"Alert check completed successfully: $(Get-Date)" |
    Out-File $logFile -Append

exit 0