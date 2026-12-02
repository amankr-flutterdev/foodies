@echo off
net session >nul 2>&1
if %errorlevel% neq 0 (
  echo Right-click this file and choose Run as administrator.
  pause
  exit /b 1
)
netsh advfirewall firewall add rule name="Foodies Node API TCP 3000" dir=in action=allow protocol=TCP localport=3000 profile=private
if %errorlevel% equ 0 (
  echo Added private-network inbound firewall rule for TCP port 3000.
) else (
  echo Could not add firewall rule. Check Windows Firewall permissions.
)
pause
