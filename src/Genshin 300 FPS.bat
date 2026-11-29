@echo off
:: Desliga o Controle Inteligente de Aplicativos, abre o FPS Unlocker,
:: espera o Genshin fechar e religa o Controle Inteligente.
:: Precisa de administrador: pede elevacao sozinho.

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

set "PASTA=%~dp0"
set "UNLOCKER=%PASTA%unlockfps_nc.exe"
set "CHAVE=HKLM\SYSTEM\CurrentControlSet\Control\CI\Policy"

if not exist "%UNLOCKER%" (
    echo Nao achei "%UNLOCKER%".
    echo Coloque o unlocker nesta pasta ou ajuste o nome no .bat.
    pause
    exit /b
)

echo Desligando o Controle Inteligente de Aplicativos...
reg add "%CHAVE%" /v VerifiedAndReputablePolicyState /t REG_DWORD /d 0 /f >nul
echo y| CiTool.exe -r >nul 2>&1

echo Abrindo o FPS Unlocker...
start "" /D "%PASTA%" "%UNLOCKER%"

echo Esperando o Genshin abrir...
:esperaAbrir
timeout /t 5 /nobreak >nul
tasklist /FI "IMAGENAME eq GenshinImpact.exe" | find /I "GenshinImpact.exe" >nul || goto esperaAbrir

echo Genshin aberto. Esta janela religa a protecao quando o jogo fechar.
:esperaFechar
timeout /t 10 /nobreak >nul
tasklist /FI "IMAGENAME eq GenshinImpact.exe" | find /I "GenshinImpact.exe" >nul && goto esperaFechar

echo Genshin fechado. Fechando o unlocker e religando o Controle Inteligente...
taskkill /IM unlockfps_nc.exe /F >nul 2>&1
reg add "%CHAVE%" /v VerifiedAndReputablePolicyState /t REG_DWORD /d 1 /f >nul
echo y| CiTool.exe -r >nul 2>&1

for /f "tokens=3" %%v in ('reg query "%CHAVE%" /v VerifiedAndReputablePolicyState ^| find "REG_DWORD"') do set ESTADO=%%v
if "%ESTADO%"=="0x1" (
    echo Controle Inteligente de Aplicativos: LIGADO de novo.
) else (
    echo ATENCAO: o Controle Inteligente nao voltou a ficar ligado. Estado: %ESTADO%
    echo Confira em Seguranca do Windows - Controle de aplicativos e navegador.
)
pause
