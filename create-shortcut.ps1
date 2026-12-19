# Creates the "Genshin Unlocker FPS.lnk" shortcut in this folder, with the
# app icon (src/app.ico) and "Run as administrator" turned on.
$d   = Split-Path -Parent $MyInvocation.MyCommand.Path
$lnk = Join-Path $d 'Genshin Unlocker FPS.lnk'
$w = New-Object -ComObject WScript.Shell
$s = $w.CreateShortcut($lnk)
$s.TargetPath = "$env:windir\System32\WindowsPowerShell\v1.0\powershell.exe"
$s.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$d\src\GenshinUnlockerFPS.ps1`""
$s.WorkingDirectory = $d
$s.IconLocation = "$d\src\app.ico,0"
$s.WindowStyle = 7
$s.Save()
$b = [IO.File]::ReadAllBytes($lnk); $b[0x15] = $b[0x15] -bor 0x20; [IO.File]::WriteAllBytes($lnk, $b)
Write-Host "Shortcut created: $lnk"
