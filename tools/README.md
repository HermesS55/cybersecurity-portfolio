# Tools

Two small PowerShell scripts for reading encoded commands. They only decode the text and **never run it**. Output is in Turkish.

Both use the same word list, [keywords.txt](keywords.txt): `whoami`, `hostname` and `net user`.

Run them from this folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\decode-command.ps1
powershell -ExecutionPolicy Bypass -File .\scan-commands.ps1
```

## decode-command.ps1

Asks for one encoded command, decodes it, and warns if it contains a word from the list.

```text
Kod ver: dwBoAG8AYQBtAGkA
Kodlu: dwBoAG8AYQBtAGkA
Cozulen: whoami
DIKKAT: supheli komut
```

| Output | Meaning |
|---|---|
| `Kod ver` | Enter the code |
| `Kodlu` | Encoded |
| `Cozulen` | Decoded |
| `DIKKAT: supheli komut` | Warning: suspicious command |

## scan-commands.ps1

Reads encoded commands from the Windows PowerShell log and prints the ones that contain a word from the list (`SUPHELI` means suspicious). It uses [the detection rule](../detections/encoded-powershell.ps1) to find and decode them, so keep the folder structure as it is.

It reads the last 7 days by default. To choose the dates:

```powershell
powershell -ExecutionPolicy Bypass -File .\scan-commands.ps1 -StartTime 2026-12-24 -EndTime 2026-12-25
```

Output on my machine for that day. The last line means "encoded commands: 2, suspicious: 1":

```text
SUPHELI: 2026-12-24 08:09:27  Get-Date; whoami
Kodlu komut: 2, supheli: 1
```

## Limits

- The word list is short, so other suspicious commands are not flagged. The last line of `scan-commands.ps1` shows how many encoded commands were found in total.
- A listed word does not prove an attack. Administrators use these commands too.
