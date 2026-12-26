# Tools

Two small PowerShell scripts for reading encoded commands. They only decode the text and **never run it**. Output is in Turkish.

Run them from this folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\coz3.ps1
powershell -ExecutionPolicy Bypass -File .\tara.ps1
```

## coz3.ps1

Asks for one encoded command, decodes it, and warns if it contains `whoami`, `hostname` or `net user`.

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

## tara.ps1

Decodes the three sample commands in the script and prints only the suspicious ones (`SUPHELI` means suspicious). `Get-Date` is decoded too, but not reported.

```text
SUPHELI: whoami
SUPHELI: hostname
```

## Limits

- The keyword lists are short, so other suspicious commands are not flagged.
- `tara.ps1` uses a fixed list. Reading from the Windows event log is the next step.
