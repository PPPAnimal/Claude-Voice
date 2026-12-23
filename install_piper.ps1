# Installs the optional better voice: the Piper speech engine plus the Danny voice, downloaded from their original
# sources and checked against fixed SHA-256 sums. Nothing here is bundled with Claude Voice itself.
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$dest = Join-Path $root "piper"
$files = @(
  @{ name = "Piper speech engine (MIT license)"; url = "https://github.com/rhasspy/piper/releases/download/2023.11.14-2/piper_windows_amd64.zip"; out = "piper.zip";
     sha = "f3c58906402b24f3a96d92145f58acba6d86c9b5db896d207f78dc80811efcea" },
  @{ name = "Danny voice"; url = "https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/danny/low/en_US-danny-low.onnx"; out = "voices\en_US-danny-low.onnx";
     sha = "56a9ae9499e961514f060aac2866cb323a21e5989592fc4f208e56fdc323ab64" },
  @{ name = "Danny voice settings"; url = "https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/danny/low/en_US-danny-low.onnx.json"; out = "voices\en_US-danny-low.onnx.json";
     sha = "191dea1ba9863199d8ca2e9048f83b219219fb450f62767ee02f1bc4568ce4f4" }
)
Write-Host "This downloads about 85 MB from github.com and huggingface.co into: $dest"
Write-Host "Licenses and credits: see THIRD_PARTY.md. Press Ctrl+C now to cancel."
Start-Sleep 3
New-Item -ItemType Directory -Force (Join-Path $dest "voices") | Out-Null
foreach ($f in $files) {
    $path = Join-Path $dest $f.out
    Write-Host ("Downloading " + $f.name + " ...")
    Invoke-WebRequest -Uri $f.url -OutFile $path -UseBasicParsing
    $h = (Get-FileHash $path -Algorithm SHA256).Hash.ToLower()
    if ($h -ne $f.sha) { Remove-Item $path -Force; throw ("Checksum mismatch for " + $f.name + " - download deleted. Try again, or report it.") }
}
$zip = Join-Path $dest "piper.zip"
Write-Host "Unpacking the engine ..."
Expand-Archive -Path $zip -DestinationPath $dest -Force
Remove-Item $zip -Force
if (!(Test-Path (Join-Path $dest "piper\piper.exe"))) { throw "piper.exe not found after unpacking." }
Write-Host ""
Write-Host "Done. Restart Claude Voice (Stop, then Start) to use the new voice. Use 'Test Voice' to hear it."
