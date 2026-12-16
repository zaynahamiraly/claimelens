# File purpose: Starts the API on a chosen local IPv4 address and writes the matching mobile build setting.

param(
    [Parameter(Mandatory = $true)][string]$Address,
    [string]$PythonPath = (Join-Path $PSScriptRoot '.venv-paddle\Scripts\python.exe'),
    [ValidateRange(1024,65535)][int]$Port = 8000
)
$ErrorActionPreference = 'Stop'
# Check that this address belongs to the laptop before starting the API.
$parsedAddress = $null
if (-not [Net.IPAddress]::TryParse($Address, [ref]$parsedAddress) -or
    $parsedAddress.AddressFamily -ne [Net.Sockets.AddressFamily]::InterNetwork -or
    -not (Get-NetIPAddress -AddressFamily IPv4 | Where-Object IPAddress -eq $Address)) {
    throw 'Address must be an IPv4 address assigned to this computer.'
}
if (-not (Test-Path -LiteralPath $PythonPath)) {
    throw 'Pass -PythonPath pointing to the configured API Python environment.'
}
if (Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue) {
    throw "Port $Port is already in use. Leave that service intact and choose another port."
}
$runtimeDirectory = Join-Path $env:LOCALAPPDATA 'claimelens'
# Save the same address for the Flutter build, so the phone calls this API.
New-Item -ItemType Directory -Path $runtimeDirectory -Force | Out-Null
$env:PUBLIC_API_URL = "http://${Address}:$Port"
$env:CLAIMLENS_MAINTENANCE = 'false'
$env:PADDLE_PDX_DISABLE_MODEL_SOURCE_CHECK = 'True'
@{ API_BASE_URL = "$($env:PUBLIC_API_URL)/api/v1" } | ConvertTo-Json |
    Set-Content -LiteralPath (Join-Path $runtimeDirectory 'lan-build.json')
Write-Output "ClaimLens LAN API: $($env:PUBLIC_API_URL)/api/v1"
Write-Output 'Keep this terminal and computer running, with both devices on the same network.'
Push-Location $PSScriptRoot
try {
    # Keep the API running here while the phone uses the app over the local network.
    & $PythonPath -m app.serve --host $Address --port $Port
} finally {
    Pop-Location
}
