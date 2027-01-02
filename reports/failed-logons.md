# Not every 4625 is a password attack

| | |
|---|---|
| **Events investigated** | Six failed logons: 26 December 2026 and 2 January 2027 (UTC+3) |
| **Log source** | Windows Security log, Event ID 4625 |
| **Host** | My own Windows computer (name masked) |
| **Verdict** | Five events: benign, my own test. One event: cause unknown, no sign of an attack |
| **Not tested** | A failed logon followed by a successful one (4625 → 4624) |

## Summary

My Security log contained six failed logons. Five were on `labtest`, a test account I had created on my own computer, and came from my `runas` attempts. The other one came from the Spotify app a week earlier.

The `labtest` events look alike but have two different causes. The first four were wrong passwords. The last one was an account restriction, which matches error 1327 that I saw on screen. A blank password is the likely reason, but the log does not prove it.

## Evidence

| Time (UTC+3) | Account | LogonType | Status | SubStatus | Process | Source |
|---|---|---|---|---|---|---|
| 26.12.2026 10:25:38 | `-` (not recorded) | 2 | `0xC000006D` | `0xC000006A` | `Spotify.exe` | `-` |
| 02.01.2027 13:13:32 | `labtest` | 2 | `0xC000006D` | `0xC000006A` | `svchost.exe` | `::1` |
| 02.01.2027 13:13:34 | `labtest` | 2 | `0xC000006D` | `0xC000006A` | `svchost.exe` | `::1` |
| 02.01.2027 13:13:36 | `labtest` | 2 | `0xC000006D` | `0xC000006A` | `svchost.exe` | `::1` |
| 02.01.2027 13:13:37 | `labtest` | 2 | `0xC000006D` | `0xC000006A` | `svchost.exe` | `::1` |
| **02.01.2027 13:14:01** | `labtest` | 2 | **`0xC000006E`** | **`0xC000006E`** | `svchost.exe` | `::1` |

The five `labtest` events also have the logon process `seclogo`. This is the Secondary Logon service, which `runas` uses. `::1` means the computer itself.

## What the codes mean

| Field | Value | Meaning |
|---|---|---|
| LogonType | `2` | Interactive logon on this computer. `runas` also creates this type |
| Status | `0xC000006D` | Logon failed: bad user name or authentication information. This is the general reason |
| SubStatus | `0xC000006A` | Wrong password. This is the specific reason |
| Status and SubStatus | `0xC000006E` | The user name and password are valid, but an account restriction blocked the logon |

Sources: Microsoft's pages on [Event 4625](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-10/security/threat-protection/auditing/event-4625) and [NTSTATUS values](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-erref/596a1078-e883-4972-9bbc-49e60bebca55).

## Checking my explanation: was it a blank password?

[Error 1327](https://learn.microsoft.com/en-us/windows/win32/debug/system-error-codes--1300-1699-) means that an account restriction stopped the logon. Microsoft gives blank passwords as one example. The matching code in a 4625 event is `0xC000006E`.

My first export did not contain that code, so at that point the records did not support my explanation. I had made the 1327 attempt after the export. I exported the log again and found it at 13:14:01.

| Claim | Result |
|---|---|
| I got an account restriction error | **Confirmed.** The event at 13:14:01 has `0xC000006E` |
| All my failed attempts had that cause | **Wrong.** The first four were wrong passwords |
| The restriction was about a blank password | **Likely, not proven.** The code says that a restriction blocked the logon, but not which one |

## How to tell this from a real password attack

Five failures on one account in 29 seconds can look like password guessing. The number alone does not decide it.

| Question | In these `labtest` events | Would worry me |
|---|---|---|
| Where did it come from? | `::1`, the same computer | Another computer or an internet address |
| What is the LogonType? | 2, interactive | 3 (network) or 10 (Remote Desktop), especially from an unknown address |
| Which process? | The service behind `runas` | An unknown program, or one running from a temporary folder |
| How many accounts? | One | Many accounts with a few attempts each (password spraying) |
| How many attempts? | Five, then they stop | Many attempts, or a steady pace for a long time |
| What does SubStatus say? | Four wrong passwords, then an account restriction | Many `0xC0000064` (no such user): someone may be guessing user names |
| Can someone explain it? | Yes, it was my test | The account owner does not recognise it |
| What came next? | No 4624 for this account by 13:18, when I exported the log | A successful logon (4624) on the same account |

No single answer is enough. An attacker who already controls the computer would also appear as `::1`, so I would check the activity around the events as well.

The last code also deserves attention. `0xC000006E` means the password was accepted but the logon was blocked. In a real case, wrong passwords followed by this code could mean that someone found the right password, even without a 4624.

### The Spotify event

One failed logon, with no account name and no source address, from an app installed in the Windows apps folder. There was no repetition. This does not look like password guessing, but the record does not say why Spotify tried to log on. **Cause: unknown.**

## If this were real

1. Ask the account owner if they made the attempts.
2. Look for a 4624 on the same account after the failures. If there is one, treat the account as possibly compromised.
3. Search for the same source address and account on other computers.
4. Check what ran on the computer before and after the attempts.
5. If nobody can explain it, save the logs and escalate. Resetting the password or isolating the computer would follow the company's procedure.

## MITRE ATT&CK

| Technique | Where it appears |
|---|---|
| [T1110](https://attack.mitre.org/techniques/T1110/) Brute Force | Considered and ruled out for the `labtest` events. It was not observed |

## Limits

- **The 4625 → 4624 chain was not tested.** I did not complete a successful logon, so this report does not show how to detect one.
- The log does not say which account restriction blocked the last attempt.
- Six events from one computer are a very small sample. The "would worry me" column is general guidance, not something I observed.

## What I learned

- At first, I thought the cause was a blank password.
- The first four attempts had a wrong password. In the fifth, the password was valid but an account restriction blocked the logon. There was more than one cause.
- When I see a 4625, I will check the SubStatus first. A 4625 only says that the logon failed; the SubStatus shows why. I also guessed the cause wrong at first.
