# Attacking my own Cowrie honeypot

| | |
|---|---|
| **Date** | 29 December 2026 |
| **Honeypot** | Cowrie (Docker image `cowrie/cowrie:latest`) |
| **Host** | My own Kali Linux machine |
| **Exposure** | Local only (`127.0.0.1:2222`), never reachable from the internet |
| **Attacker** | Me |

## Summary

My [first honeypot](../honeypot/) only recorded usernames and passwords. Cowrie goes further: it lets the attacker into a fake Linux system and records every command. I set it up, broke into it over SSH, read my own traces in the log, and found two details that reveal the system is fake.

## Setup

```bash
docker run --name cowrie -p 127.0.0.1:2222:2222 cowrie/cowrie:latest
ssh -p 2222 root@127.0.0.1
```

## What the log recorded

### Login attempts

```bash
docker logs cowrie 2>&1 | grep "login attempt"
```

| Time (UTC) | Session | User | Password | Result |
|---|---|---|---|---|
| 06:48:55 | `afc6f6b05b19` | root | (empty) | succeeded |
| 07:00:23 | `e83d0d82563d` | root | (empty) | succeeded |
| 07:08:49 | `9793b6c3df21` | root | `admin` | succeeded |
| 07:15:24 | `8ffdd06d859d` | root | `root` | failed |
| 07:15:30 | `8ffdd06d859d` | root | `123456` | failed |

The last two attempts share a session ID, so they came from the same connection.

### Commands in the first session

```text
06:48:57  ls
06:48:59  pwd
06:49:29  netstat
06:49:36  net user     (command not found)
06:49:37  netuser      (command not found)
06:49:39  ls
06:49:40  cd ..
06:49:42  ls
06:49:44  cd root
06:49:45  ls
```

What this says about the attacker:

- **Typed by hand.** There are pauses of one to thirty seconds between commands. A script would normally run faster and more evenly.
- **Used to Windows.** `net user` is a Windows command. On Linux, `cat /etc/passwd` lists the accounts.

The source address is `172.17.0.1`, which is Docker's internal gateway, not a real attacker address.

## How I could tell it was fake

1. **A default user.** `/etc/passwd` contains `phil:x:1000:1000:Phil California`. This account comes with Cowrie, so anyone who knows the tool can recognise it.
2. **Files disappear.** I created `iz.txt`, logged out and logged in again. The file was gone. On a real server it would still be there.

## Limits

- All activity was my own, so this shows how the honeypot works, not how real attackers behave.
- The honeypot ran with default settings.

## What I learned

- A log can show how someone works, not only what they did.
- Search for the part of a log line that stays the same (`login attempt`), not the part that changes (`root`).
- A honeypot with default settings can give itself away.

## Next step

Replace the default user and system details so the honeypot is harder to recognise.
