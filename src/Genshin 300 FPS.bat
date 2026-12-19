@echo off
:: Turns Smart App Control off, opens the FPS Unlocker,
:: waits for Genshin to close and turns Smart App Control back on.
:: Needs administrator rights: asks for elevation by itself.

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

set "FOLDER=%~dp0"
set "UNLOCKER=%FOLDER%unlockfps_nc.exe"
set "KEY=HKLM\SYSTEM\CurrentControlSet\Control\CI\Policy"

if not exist "%UNLOCKER%" (
    echo Could not find "%UNLOCKER%".
    echo Put the unlocker in this folder or fix the name in this .bat.
    pause
    exit /b
)

echo Turning Smart App Control off...
reg add "%KEY%" /v VerifiedAndReputablePolicyState /t REG_DWORD /d 0 /f >nul
echo y| CiTool.exe -r >nul 2>&1

echo Opening the FPS Unlocker...
start "" /D "%FOLDER%" "%UNLOCKER%"

echo Waiting for Genshin to open...
:waitOpen
timeout /t 5 /nobreak >nul
tasklist /FI "IMAGENAME eq GenshinImpact.exe" | find /I "GenshinImpact.exe" >nul || goto waitOpen

echo Genshin is open. This window turns protection back on when the game closes.
:waitClose
timeout /t 10 /nobreak >nul
tasklist /FI "IMAGENAME eq GenshinImpact.exe" | find /I "GenshinImpact.exe" >nul && goto waitClose

echo Genshin closed. Closing the unlocker and turning Smart App Control back on...
taskkill /IM unlockfps_nc.exe /F >nul 2>&1
reg add "%KEY%" /v VerifiedAndReputablePolicyState /t REG_DWORD /d 1 /f >nul
echo y| CiTool.exe -r >nul 2>&1

for /f "tokens=3" %%v in ('reg query "%KEY%" /v VerifiedAndReputablePolicyState ^| find "REG_DWORD"') do set STATE=%%v
if "%STATE%"=="0x1" (
    echo Smart App Control: ON again.
) else (
    echo WARNING: Smart App Control did not turn back on. State: %STATE%
    echo Check Windows Security - App and browser control.
)
pause
