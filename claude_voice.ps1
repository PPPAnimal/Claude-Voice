# Claude Voice for the Purchasing Power Project: speaks the AI commander's in-game replies aloud.
# It follows your Arma 3 log for "PPPVOICE|..." lines that the PPP server's in-game handler writes, and speaks
#   - system chat lines (channel 16), and
#   - any chat line that starts with "Claude:", and
#   - airport radio calls (from atc-pilot / atc-tower): pilots in the Ryan voice when installed, the tower in Danny.
# Voice: Piper when the optional pack is installed (folder piper\ next to this script), else a Windows voice.
# Nothing is sent anywhere. Settings: claude_voice.json (next to this script).
# Run:  powershell -File claude_voice.ps1            (use "Start Claude Voice.cmd")
#       powershell -File claude_voice.ps1 -Test "text"  speak one line and exit
#       powershell -File claude_voice.ps1 -TestPilot "text"  the same in the pilot voice
param([string]$Test = "", [string]$TestPilot = "")
$ErrorActionPreference = "Continue"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$state = Join-Path $env:LOCALAPPDATA "ClaudeVoice"
New-Item -ItemType Directory -Force $state | Out-Null
$cfgPath = Join-Path $root "claude_voice.json"
$cfg = [pscustomobject]@{ engine = "auto"; piper_voice = "en_US-danny-low"; pilot_voice = "en_US-ryan-low"; pilot_length_scale = 0.9
                          length_scale = 0.8; sentence_silence = 0.35; period_pause = 0.6; pitch = 1.0
                          speak_system_chat = $true; speak_claude_lines = $true; speak_radio = $true; log_dir = "" }
if (Test-Path $cfgPath) {
    $user = Get-Content $cfgPath -Raw | ConvertFrom-Json
    foreach ($p in $user.PSObject.Properties) { $cfg | Add-Member -NotePropertyName $p.Name -NotePropertyValue $p.Value -Force }
}
Add-Type -AssemblyName System.Speech
$win = New-Object System.Speech.Synthesis.SpeechSynthesizer
$piper = Join-Path $root "piper\piper\piper.exe"
$model = Join-Path $root ("piper\voices\" + $cfg.piper_voice + ".onnx")
$usePiper = ($cfg.engine -ne "windows") -and (Test-Path $piper) -and (Test-Path $model)
# pilot radio calls: the pilot voice (Ryan) when it is installed, else the main voice
$pilotModel = Join-Path $root ("piper\voices\" + $cfg.pilot_voice + ".onnx")
$usePilot = $usePiper -and (Test-Path $pilotModel)
$wav = Join-Path $state "say.wav"
$logf = Join-Path $state "claude_voice.log"

function Log([string]$m) {
    try {
        if ((Test-Path $logf) -and ((Get-Item $logf).Length -gt 500KB)) { Move-Item $logf ($logf + ".old") -Force }
        Add-Content -LiteralPath $logf -Value ((Get-Date -Format "yyyy-MM-dd HH:mm:ss") + " " + $m)
    } catch { }
}
function Esc([string]$t) { [Security.SecurityElement]::Escape($t) }

# Words written in capitals are spelled out letter by letter by the voices (AIR -> "A I R"). Lowercase them, except real acronyms.
$acro = @("AI","AA","AT","HQ","UAV","APC","IFV","PPP","CTI","LED","GPS","HMG","LMG","RPG","FPS","UI","PC","HE","AP","ATGM","MG","IR","NV","TV","US","UK","USA","UN","VIP","OK","ID","DLC","USB","CAS","CC","TNT","KIA","MIA","POW","ETA","AFK","MP","NPC","DPS")
function Fix-Caps([string]$t) {
    [regex]::Replace($t, '\b[A-Z]{2,}\b', { param($m) if ($acro -contains $m.Value) { $m.Value } else { $m.Value.ToLower() } })
}
function Speak-Line([string]$text, [bool]$pilot = $false) {
    $text = ($text -replace '\s+', ' ').Trim()
    $text = Fix-Caps $text
    if ($text.Length -lt 2) { return }
    $pv = $pilot -and $usePilot
    Log ("speak" + $(if ($pv) { " (pilot)" } else { "" }) + ": " + $text)
    if ($usePiper) {
        try {
            $len = [double]$cfg.length_scale; $sil = [double]$cfg.sentence_silence; $pt = [double]$cfg.pitch; $m = $model
            # the pilot voice as recorded: its own speed, no pitch change
            if ($pv) { $len = [double]$cfg.pilot_length_scale; $pt = 1.0; $m = $pilotModel }
            if (Test-Path $wav) { Remove-Item $wav -Force }
            # each sentence is spoken on its own and joined with a real pause: Piper runs "at 6. Good hunting" together (a period after a number is not a stop for it)
            $parts = @([regex]::Split($text, '(?<=[.!?])\s+') | Where-Object { $_.Trim() -ne "" })
            $one = Join-Path $state "part.wav"
            $ms = New-Object IO.MemoryStream; $hdr = $null; $rate = 0
            for ($i = 0; $i -lt $parts.Count; $i++) {
                if (Test-Path $one) { Remove-Item $one -Force }
                $parts[$i] | & $piper -m $m -f $one --length_scale ($len * $pt) --sentence_silence ($sil * $pt) 2>$null | Out-Null
                if (-not (Test-Path $one)) { continue }
                $b = [IO.File]::ReadAllBytes($one)
                $k = 12; $d0 = -1; $dl = 0
                while ($k + 8 -le $b.Length) { $id = [Text.Encoding]::ASCII.GetString($b, $k, 4); $sz = [BitConverter]::ToInt32($b, $k + 4); if ($id -eq "data") { $d0 = $k + 8; $dl = [Math]::Min($sz, $b.Length - $d0); break }; $k += 8 + $sz }
                if ($d0 -lt 0) { continue }
                if ($null -eq $hdr) { $hdr = New-Object byte[] $d0; [Array]::Copy($b, 0, $hdr, 0, $d0); $rate = [BitConverter]::ToInt32($b, 24) }
                $ms.Write($b, $d0, $dl)
                if ($i -lt $parts.Count - 1) { $z = New-Object byte[] ([int]($rate * [double]$cfg.period_pause) * 2); $ms.Write($z, 0, $z.Length) }
            }
            if ($null -ne $hdr) {
                $pcm = $ms.ToArray()
                [BitConverter]::GetBytes([int]($hdr.Length + $pcm.Length - 8)).CopyTo($hdr, 4)
                [BitConverter]::GetBytes([int]$pcm.Length).CopyTo($hdr, $hdr.Length - 4)
                $out = [IO.File]::Create($wav); $out.Write($hdr, 0, $hdr.Length); $out.Write($pcm, 0, $pcm.Length); $out.Close()
            }
            if (Test-Path $wav) {
                if ($pt -ne 1.0) {
                    $b = [IO.File]::ReadAllBytes($wav); $r = [BitConverter]::ToInt32($b, 24); $n = [int]($r * $pt)
                    [BitConverter]::GetBytes($n).CopyTo($b, 24); [BitConverter]::GetBytes([int]($n * 2)).CopyTo($b, 28)
                    [IO.File]::WriteAllBytes($wav, $b)
                }
                (New-Object System.Media.SoundPlayer $wav).PlaySync()
                return
            }
        } catch { Log ("piper failed, using the Windows voice: " + $_) }
    }
    $body = ""
    foreach ($s in [regex]::Split($text, '(?<=[.!?])\s+')) {
        if ($s -eq "") { continue }
        if ($s.EndsWith("!")) { $body += '<prosody pitch="-7st" rate="+22%" volume="100"><emphasis level="strong">' + (Esc $s) + '</emphasis></prosody><break time="250ms"/>' }
        else { $body += '<prosody pitch="-5st" rate="+12%" volume="100">' + (Esc $s) + '</prosody><break time="120ms"/>' }
    }
    $voice = ($win.GetInstalledVoices() | Where-Object { $_.VoiceInfo.Gender -eq "Male" } | Select-Object -First 1)
    $vn = if ($voice) { $voice.VoiceInfo.Name } else { $win.Voice.Name }
    try { $win.SpeakSsml('<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="en-US"><voice name="' + $vn + '">' + $body + '</voice></speak>') }
    catch { $win.Speak($text) }
}

if ($Test -ne "") { Speak-Line $Test; exit }
if ($TestPilot -ne "") { Speak-Line $TestPilot $true; exit }

$pidf = Join-Path $state "claude_voice.pid"
if (Test-Path $pidf) {
    $old = [int](Get-Content $pidf -ErrorAction SilentlyContinue)
    if ($old -and (Get-Process -Id $old -ErrorAction SilentlyContinue)) { Log "already running"; exit }
}
Set-Content -LiteralPath $pidf -Value $PID
Log ("started; voice engine: " + $(if ($usePiper) { "Piper " + $cfg.piper_voice } else { "Windows" }) + "; pilot voice: " + $(if ($usePilot) { $cfg.pilot_voice } else { "same" }))

$dir = if ($cfg.log_dir) { $cfg.log_dir } else { Join-Path $env:LOCALAPPDATA "Arma 3" }
$cur = ""; $pos = 0L
while ($true) {
    $f = Get-ChildItem $dir -Filter "arma3_x64_*.rpt" -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
    if ($null -eq $f) { Start-Sleep 3; continue }
    # the directory entry of a log Arma still has open is not kept current: the size is read from an open handle
    $fs = $null
    try { $fs = [IO.File]::Open($f.FullName, "Open", "Read", "ReadWrite") } catch { Start-Sleep 1; continue }
    if ($f.FullName -ne $cur) { $cur = $f.FullName; $pos = $fs.Length; Log ("watching " + $cur) }
    if ($fs.Length -lt $pos) { $pos = 0 }
    if ($fs.Length -gt $pos) {
        $fs.Seek($pos, "Begin") | Out-Null
        $sr = New-Object IO.StreamReader($fs, [Text.Encoding]::UTF8)
        $chunk = $sr.ReadToEnd(); $pos = $fs.Position
        $sr.Close(); $fs.Close()
        $todo = @()
        foreach ($ln in ($chunk -split "`r?`n")) {
            if (-not ($ln -match 'PPPVOICE\|ch (-?\d+)\|from ([^|]*)\|name [^|]*\|(.*)$')) { continue }
            $ch = [int]$Matches[1]; $fr = $Matches[2].Trim(); $tx = $Matches[3]
            # airport radio: "from atc-pilot" (pilot voice) or "from atc-tower" (main voice), on any channel
            if ($fr -like "atc-*") { if ($cfg.speak_radio) { $todo += ,@($tx, ($fr -eq "atc-pilot")) } }
            elseif ($ch -eq 16 -and $cfg.speak_system_chat) { $todo += ,@($tx, $false) }
            elseif ($tx -match '^Claude:\s*(.*)$' -and $cfg.speak_claude_lines) { $todo += ,@($Matches[1], $false) }
        }
        if ($todo.Count -gt 6) { $todo = $todo[($todo.Count - 6)..($todo.Count - 1)] }
        foreach ($t in $todo) { Speak-Line $t[0] $t[1] }
    } else { $fs.Close(); Start-Sleep -Milliseconds 400 }
}
