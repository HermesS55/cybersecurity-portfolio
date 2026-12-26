# Investigating an encoded PowerShell command

| | |
|---|---|
| **Event investigated** | 24 December 2026, 08:09:27 (UTC+3) |
| **Log source** | Windows PowerShell log, Event ID 400 |
| **Host** | My own Windows computer |
| **Verdict** | Benign: my own test. The rule worked correctly. |

## Summary

A search for encoded PowerShell commands returned three events. I had created two of them that night to test the search. The third was from the previous morning and I did not recognise it, so I investigated it. It decoded to `Get-Date; whoami`, and I traced it back to an earlier exercise of mine.

## Why encoded commands matter

PowerShell can run a command written in Base64 with the `-EncodedCommand` parameter. Administrators use this too, but attackers use it to hide the real command from anyone, or any filter, looking for words like `whoami`.

## Investigation

### 1. First search: missed

My first idea was to search for `whoami`. That cannot work, because Event ID 400 stores the command line as it was typed, still encoded:

```text
HostApplication=...\powershell.exe -EncodedCommand dwBoAG8AYQBtAGkA
```

The attacker can hide the command, but PowerShell still needs the parameter. So I searched for `-EncodedCommand` instead.

### 2. Bypassing my own filter

PowerShell also accepts shortened parameter names:

```powershell
powershell -enc dwBoAG8AYQBtAGkA
```

This does not contain the text `-EncodedCommand`, so that filter misses it. I changed the filter to `-enc`, which matches both forms:

```powershell
Get-WinEvent -FilterHashtable @{LogName='Windows PowerShell'; Id=400} -MaxEvents 50 |
    Where-Object { $_.Message -match '-enc' } |
    Format-List TimeCreated, Message
```

### 3. Results

| Time (UTC+3) | Parameter | Encoded text | Decoded |
|---|---|---|---|
| 25.12.2026 03:42:28 | `-enc` | `dwBoAG8AYQBtAGkA` | `whoami` |
| 25.12.2026 02:41:03 | `-EncodedCommand` | `dwBoAG8AYQBtAGkA` | `whoami` |
| **24.12.2026 08:09:27** | `-enc` | `RwBlAHQALQBEAGEAdABlADsAIAB3AGgAbwBhAG0AaQA=` | `Get-Date; whoami` |

### 4. The unexpected event

The decoded command shows the date and time, then the current user. Neither changes anything on the system, but `whoami` is a common first step after a break-in, so the content alone could not close the case.

I checked the saved chat with my AI tutor from that morning. It contained the same command, and log output with the same timestamp, to the second.

## Verdict

| | |
|---|---|
| **What I know** | PowerShell was started with an encoded command that decodes to `Get-Date; whoami` |
| **What looked suspicious** | A simple command had been encoded, which can be a way to avoid filters |
| **How I verified it** | Timestamp and command match the saved record of my exercise |
| **Conclusion** | Benign true positive: the rule was right to fire, and the activity was authorised |

## Limits of this rule

- PowerShell accepts even shorter forms, such as `-e` and `-ec`. This filter misses them.
- It reads only the latest 50 events with ID 400.
- It finds encoded commands, not malicious ones. Each result still has to be decoded and checked.

## MITRE ATT&CK

| Technique | Where it appears |
|---|---|
| [T1059.001](https://attack.mitre.org/techniques/T1059/001/) PowerShell | The command was run with PowerShell |
| [T1027.010](https://attack.mitre.org/techniques/T1027/010/) Command Obfuscation | The command was hidden with Base64 |
| [T1033](https://attack.mitre.org/techniques/T1033/) System Owner/User Discovery | `whoami` |

## What I learned

- Search for what the attacker cannot hide, not for what they can.
- After writing a rule, try to bypass it.
- A log shows what happened. It does not show who is guilty.
