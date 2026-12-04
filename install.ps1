# install.ps1 - download Jiggler to %LOCALAPPDATA%\Jiggler and launch it in the tray.
# Usage:
#   irm https://raw.githubusercontent.com/htpark09/jiggler/main/install.ps1 | iex
#   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/htpark09/jiggler/main/install.ps1))) -Startup
param([switch]$Startup)

$ErrorActionPreference = 'Stop'
$base = 'https://raw.githubusercontent.com/htpark09/jiggler/main'
$dir  = Join-Path $env:LOCALAPPDATA 'Jiggler'
$ps1  = Join-Path $dir 'Jiggler.ps1'

New-Item -ItemType Directory -Force -Path $dir | Out-Null
Invoke-WebRequest "$base/Jiggler.ps1" -OutFile $ps1 -UseBasicParsing

$argList = "-NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$ps1`""

if ($Startup) {
    $lnkPath = Join-Path ([Environment]::GetFolderPath('Startup')) 'Jiggler.lnk'
    $lnk = (New-Object -ComObject WScript.Shell).CreateShortcut($lnkPath)
    $lnk.TargetPath  = 'powershell.exe'
    $lnk.Arguments   = $argList
    $lnk.WindowStyle = 7
    $lnk.Save()
    Write-Host "Startup shortcut created: $lnkPath"
}

Start-Process powershell.exe -ArgumentList $argList -WindowStyle Hidden
Write-Host "Jiggler installed to $dir and running in the tray."
