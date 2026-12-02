$ErrorActionPreference = 'Continue'
Write-Host "=== FOODIES NETWORK / BACKEND CHECK ===" -ForegroundColor Cyan
Write-Host "Wi-Fi IPv4 addresses:" -ForegroundColor Yellow
Get-NetIPAddress -AddressFamily IPv4 -InterfaceAlias 'Wi-Fi' -ErrorAction SilentlyContinue | Select-Object IPAddress, PrefixLength | Format-Table -AutoSize
Write-Host "Port 3000 listener:" -ForegroundColor Yellow
$listeners = Get-NetTCPConnection -State Listen -LocalPort 3000 -ErrorAction SilentlyContinue
if ($listeners) { $listeners | Select-Object LocalAddress, LocalPort, OwningProcess | Format-Table -AutoSize }
else { Write-Host "NOT LISTENING: backend is not currently listening on port 3000." -ForegroundColor Red }
Write-Host "Local health check:" -ForegroundColor Yellow
try { (Invoke-WebRequest -UseBasicParsing -TimeoutSec 3 'http://127.0.0.1:3000/health').Content }
catch { Write-Host "FAILED: $($_.Exception.Message)" -ForegroundColor Red }
Write-Host "LAN health check:" -ForegroundColor Yellow
$ip = Get-NetIPAddress -AddressFamily IPv4 -InterfaceAlias 'Wi-Fi' -ErrorAction SilentlyContinue | Where-Object { $_.IPAddress -like '192.168.*' } | Select-Object -First 1 -ExpandProperty IPAddress
if ($ip) {
  Write-Host "Testing http://${ip}:3000/health"
  try { (Invoke-WebRequest -UseBasicParsing -TimeoutSec 3 "http://${ip}:3000/health").Content }
  catch { Write-Host "FAILED: $($_.Exception.Message)" -ForegroundColor Red }
} else { Write-Host 'No 192.168.x.x Wi-Fi IPv4 found.' -ForegroundColor Red }
Write-Host "`nIf local works but phone fails, check same Wi-Fi and Windows Firewall inbound TCP 3000 for Node.js."
Read-Host 'Press Enter to close'
