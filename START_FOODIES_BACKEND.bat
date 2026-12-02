@echo off
cd /d "%~dp0backend"
if not exist .env (
  copy .env.example .env
  powershell -NoProfile -ExecutionPolicy Bypass -Command "$p='.env'; $s=Get-Content $p -Raw; $b=New-Object byte[] 48; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b); $secret=[Convert]::ToBase64String($b).Replace('=',''); $s=[regex]::Replace($s,'(?m)^JWT_SECRET=.*$','JWT_SECRET='+$secret); Set-Content -Path $p -Value $s -NoNewline"
  echo Created backend\.env with a private generated JWT secret. Add Razorpay Test Mode keys and optional SMTP settings.
  notepad .env
)
if not exist node_modules (
  echo Installing backend packages...
  call npm install
  if errorlevel 1 (
    pause
    exit /b 1
  )
)
call npm start
pause
