# Third-party software and voices

Claude Voice itself (the scripts in this repository) is MIT licensed. It does not contain any of the items below.
The optional "Install Better Voice" and "Install Pilot Voice" steps download them from their original sources onto your own PC and checks them
against fixed SHA-256 sums; they are not redistributed from this repository.

| Item | Source | License |
|---|---|---|
| Piper speech engine, release 2023.11.14-2 | https://github.com/rhasspy/piper | MIT. The release also contains espeak-ng (GPL v3, https://github.com/espeak-ng/espeak-ng); its license text is in the downloaded files. |
| Danny voice (en_US-danny-low) | https://huggingface.co/rhasspy/piper-voices | The model card says "See URL" (https://github.com/MycroftAI/mimic3-voices), and notes it was fine-tuned from the Ryan voice. We could not confirm its terms; it is downloaded by you, from the source, for your own use. |
| Ryan voice (en_US-ryan-low), optional pilot voice | https://huggingface.co/rhasspy/piper-voices (dataset: https://www.kaggle.com/datasets/roholazandie/ryanspeech) | CC BY-NC-SA 4.0: free for non-commercial use with credit. Downloaded by "Install Pilot Voice", from the source, onto your own PC; not redistributed here. |
| Windows voices (fallback) | Built into Windows | Part of Windows. |

Piper voices are trained by their authors on datasets with their own licenses. If you change the voice in
`claude_voice.json`, check the license on that voice's model card first (for example the Ryan voice is
CC BY-NC-SA 4.0: free for non-commercial use with credit).
