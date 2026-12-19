$ErrorActionPreference = "SilentlyContinue"

# Stop Zapret processes first so WinDivert can release its driver.
foreach ($processName in @("winws2", "winws")) {
    Get-Process -Name $processName -ErrorAction SilentlyContinue |
        Stop-Process -Force -ErrorAction SilentlyContinue
}

# Stop and remove services installed/used by Zapret.
foreach ($serviceName in @("zapret", "WinDivert", "WinDivert14")) {
    & "$env:SystemRoot\System32\sc.exe" stop $serviceName | Out-Null
}

# Give the driver and service handles time to close.
$deadline = (Get-Date).AddSeconds(12)
do {
    $active = $false
    foreach ($serviceName in @("zapret", "WinDivert", "WinDivert14")) {
        $service = Get-Service -Name $serviceName -ErrorAction SilentlyContinue
        if ($service -and $service.Status -ne "Stopped") {
            $active = $true
        }
    }
    if ($active) { Start-Sleep -Milliseconds 500 }
} while ($active -and (Get-Date) -lt $deadline)

foreach ($serviceName in @("zapret", "WinDivert", "WinDivert14")) {
    & "$env:SystemRoot\System32\sc.exe" delete $serviceName | Out-Null
}

# Wait briefly for SCM to release deleted service registrations.
Start-Sleep -Seconds 2
