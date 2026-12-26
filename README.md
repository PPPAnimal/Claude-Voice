# Claude Voice

Hear the AI commander in the **Purchasing Power Project** (Arma 3 CTI) instead of reading the chat. Claude's replies,
the truck, shuttle, air and fire-call notices, and the server tips are spoken aloud in a gruff drill-sergeant style.

It only reads Claude's lines, system chat and airport radio calls, not other players' chat.

## Install (about one minute)

1. Download **ClaudeVoice-x.y.z.zip** from the [Releases](../../releases) page and unzip it anywhere you can write to
   (for example your Documents folder).
2. Double-click **Test Voice.cmd**. You should hear a spoken line. (No sound? Check that your Windows default playback
   device is the one you listen on.)
3. Double-click **Start Claude Voice.cmd**. It runs in the background with no window.
4. Play. Chat with the commander with `@claude ...` in game and listen.

To stop it, double-click **Stop Claude Voice.cmd**. To have it start with Windows, run **Toggle Start With Windows.cmd**.

It works with the Purchasing Power Project server, which writes the lines Claude Voice listens for into your Arma log.
Run the game as normal; nothing needs installing inside Arma.

## Better voice (optional, about 85 MB)

The default uses a Windows voice, pitched down and sped up for the sergeant style. For a smoother, more natural voice,
double-click **Install Better Voice.cmd**. It downloads the Piper speech engine and the Danny voice from their original
sources, checks them, and Claude Voice uses them automatically next time you start it. Stop and start it once after
installing. If anything goes wrong with Piper it falls back to the Windows voice.

## Pilot voice (optional, about 63 MB)

Airport radio calls come in two voices: the tower in Danny, the pilots (AI pilots and players) in **Ryan**. After
the better voice is installed, double-click **Install Pilot Voice.cmd**. It downloads the Ryan voice from its original
source ([en_US-ryan-low on Hugging Face](https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/ryan/low))
and checks it. Stop and start Claude Voice once. Without it, pilot calls are spoken in Danny.
Ryan is CC BY-NC-SA 4.0 (non-commercial use, with credit); see THIRD_PARTY.md.

## Settings

Edit `claude_voice.json` (Notepad is fine), then stop and start Claude Voice:

| Setting | What it does |
|---|---|
| `engine` | `auto` (Piper if installed, else Windows) or `windows` |
| `piper_voice` | name of an installed Piper voice, default `en_US-danny-low` |
| `pilot_voice` | Piper voice for pilot radio calls, default `en_US-ryan-low` (falls back to `piper_voice` when not installed) |
| `pilot_length_scale` | speed of the pilot voice, default `0.9` |
| `length_scale` | speed with Piper: lower is faster, `0.8` is brisk, `1.0` is normal |
| `sentence_silence` | pause between sentences, seconds |
| `period_pause` | extra pause after each . ! or ? (each sentence is spoken on its own, so a stop after a number like "at 6." is kept), seconds |
| `pitch` | `1.0` is the voice as is; lower numbers (for example `0.88`) make it deeper and slower |
| `speak_system_chat` | read system chat lines (service trucks, tips, notices) |
| `speak_claude_lines` | read chat lines that start with `Claude:` |
| `speak_radio` | read airport radio calls (tower and pilots) |
| `log_dir` | only if your Arma logs are not in `%LOCALAPPDATA%\Arma 3` |

## How it works, and privacy

The server's in-game chat handler writes lines like `PPPVOICE|ch 16|...|text` into your own Arma log.
Claude Voice reads new lines from the newest `arma3_x64_*.rpt` in your Arma log folder and speaks the ones above.
Radio calls carry `from atc-pilot` or `from atc-tower`; the server only sends them to players in radio range of the airport.
It sends nothing anywhere and has no network access. The only downloads are the optional Piper files, from
github.com and huggingface.co, checked against fixed checksums.

Its own log (what it spoke, errors) is `%LOCALAPPDATA%\ClaudeVoice\claude_voice.log`.

## Troubleshooting

- **Nothing is spoken:** run Test Voice first. Then check the log above for "watching ...". The in-game handler is
  pushed by the server when you join, so rejoin after the server updates.
- **A Windows security prompt:** the .cmd files only run the PowerShell script next to them. You can open them in
  Notepad to see.
- **Stuck copy running:** run Stop Claude Voice, or end the PowerShell process in Task Manager.

## Credits and licenses

Scripts: MIT (see LICENSE). Piper, espeak-ng and the voices are separate projects with their own licenses; see
[THIRD_PARTY.md](THIRD_PARTY.md). Made by PPPAnimal.
