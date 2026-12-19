$ErrorActionPreference = "SilentlyContinue"

# Stop only Zapret-owned components. Do not touch WinDivert driver/services:
# they may be shared with other software and are left to Windows/other apps.
Get-Service -Name zapret -ErrorAction SilentlyContinue |
    Stop-Service -Force -ErrorAction SilentlyContinue

Get-Process -Name winws2, winws -ErrorAction SilentlyContinue |
    Stop-Process -Force -ErrorAction SilentlyContinue

# Remove only the Zapret service registration.
& "$env:SystemRoot\System32\sc.exe" delete zapret | Out-Null
