# Installs the optional pilot voice: Ryan (en_US-ryan-low), used for pilot radio calls at airports. Downloaded from its
# original source and checked against fixed SHA-256 sums. Needs the better voice (Install Better Voice.cmd) first.
# Ryan is CC BY-NC-SA 4.0 (non-commercial use, with credit); see THIRD_PARTY.md. Nothing here is bundled with Claude Voice.
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$dest = Join-Path $root "piper"
if (!(Test-Path (Join-Path $dest "piper\piper.exe"))) { throw "Install the better voice first (Install Better Voice.cmd), then run this again." }
$files = @(
  @{ name = "Ryan voice"; url = "https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/ryan/low/en_US-ryan-low.onnx"; out = "voices\en_US-ryan-low.onnx";
     sha = "8d21a085cc4c0010f1f3e91d5008c8691277ccfa744eb0d747becd33a3444baf" },
  @{ name = "Ryan voice settings"; url = "https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/ryan/low/en_US-ryan-low.onnx.json"; out = "voices\en_US-ryan-low.onnx.json";
     sha = "b27147e56b0525962609f82f58171f4618cbf17c6fb043d7d724ff28cc4aed60" }
)
Write-Host "This downloads about 63 MB from huggingface.co into: $dest\voices"
Write-Host "The Ryan voice is CC BY-NC-SA 4.0: free for non-commercial use with credit (THIRD_PARTY.md). Press Ctrl+C now to cancel."
Start-Sleep 3
New-Item -ItemType Directory -Force (Join-Path $dest "voices") | Out-Null
foreach ($f in $files) {
    $path = Join-Path $dest $f.out
    Write-Host ("Downloading " + $f.name + " ...")
    Invoke-WebRequest -Uri $f.url -OutFile $path -UseBasicParsing
    $h = (Get-FileHash $path -Algorithm SHA256).Hash.ToLower()
    if ($h -ne $f.sha) { Remove-Item $path -Force; throw ("Checksum mismatch for " + $f.name + " - download deleted. Try again, or report it.") }
}
Write-Host ""
Write-Host "Done. Restart Claude Voice (Stop, then Start). Pilot radio calls now use Ryan; the tower and Claude stay Danny."
