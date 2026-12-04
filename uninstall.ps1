# uninstall.ps1 - stop Jiggler and remove its files and startup shortcut.
# Usage:
#   irm https://raw.githubusercontent.com/htpark09/jiggler/main/uninstall.ps1 | iex

Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
    Where-Object { $_.CommandLine -like '*Jiggler.ps1*' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force }

Remove-Item (Join-Path ([Environment]::GetFolderPath('Startup')) 'Jiggler.lnk') -ErrorAction SilentlyContinue
Remove-Item (Join-Path $env:LOCALAPPDATA 'Jiggler') -Recurse -Force -ErrorAction SilentlyContinue

Write-Host 'Jiggler removed.'
