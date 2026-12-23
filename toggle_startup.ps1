# Turns "start Claude Voice with Windows" on or off (a shortcut in your Startup folder).
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$lnk = Join-Path ([Environment]::GetFolderPath("Startup")) "Claude Voice.lnk"
if (Test-Path $lnk) { Remove-Item $lnk -Force; Write-Host "Claude Voice will no longer start with Windows." }
else {
    $s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
    $s.TargetPath = Join-Path $root "Start Claude Voice.cmd"
    $s.WorkingDirectory = $root
    $s.WindowStyle = 7
    $s.Save()
    Write-Host "Claude Voice will now start with Windows."
}
