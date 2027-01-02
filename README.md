# Cybersecurity Portfolio

Cybersecurity lab work by [Nihatcan Şatıroğlu](https://github.com/HermesS55), from both sides: I solve attack machines, and I run techniques on my own computer to find the traces they leave in the logs.

Inside: three investigation reports, a detection rule with its own test set, and the scripts behind them. Everything runs in my own lab, on my own logs.

**Start here:** [Investigating an encoded PowerShell command](reports/encoded-powershell.md). My first filter missed the short form of the parameter. The fixed version turned up an event I did not recognise, so I decoded it and traced it back to an earlier exercise of mine.

## Reports

| Report | Data source | Result |
|---|---|---|
| [Encoded PowerShell command](reports/encoded-powershell.md) | Windows PowerShell log, Event ID 400 | Benign true positive: my own test |
| [Not every 4625 is a password attack](reports/failed-logons.md) | Windows Security log, Event ID 4625 | Five failures from my own test with two different causes, one unexplained app event. 4625 to 4624 not tested |
| [Attacking my own Cowrie honeypot](reports/cowrie-honeypot.md) | Cowrie log (Docker, local only) | Read my own session in the log and found two signs that the system is fake |

## Detection

PowerShell started with an encoded command ([T1059.001](https://attack.mitre.org/techniques/T1059/001/), [T1027.010](https://attack.mitre.org/techniques/T1027/010/)).

| File | What it is |
|---|---|
| [encoded-powershell.ps1](detections/encoded-powershell.ps1) | The rule. Reads Event ID 400 for a chosen date range and decodes each match |
| [encoded-powershell.sigma.yml](detections/encoded-powershell.sigma.yml) | Sigma version for process creation logs (status: experimental, SIEM testing is next) |
| [encoded-powershell.tests.ps1](detections/tests/encoded-powershell.tests.ps1) | Sample command lines that should and should not match |

- **Matches:** `-e`, `-ec`, `-en`, `-enc`, `-EncodedCommand` and the forms in between, also with `/`. Ignores `-Encoding` and `-ExecutionPolicy`.
- **Scope:** An on-demand hunting query. It finds encoded commands, and the analyst decides if they are malicious: on my machine it also matched a developer tool. Event ID 400 does not record the user or the parent process, so the Sigma version uses process creation logs.
- The report above describes the first version of this rule, which missed `-e` and `-ec`.

## Scripts

| Script | What it does |
|---|---|
| [tools/decode-command.ps1](tools/decode-command.ps1) | Decodes one encoded command and warns if it contains a listed keyword |
| [tools/scan-commands.ps1](tools/scan-commands.ps1) | Reads encoded commands from the Windows PowerShell log and prints the ones that contain a listed keyword |
| [honeypot/](honeypot/) | Small Python honeypot that logs login attempts, with a script that counts them (README in Turkish) |

How to run the PowerShell scripts: [tools/README.md](tools/README.md)

## CTF write-ups (in Turkish, on Medium)

Offensive practice in TryHackMe rooms:

- [Pickle Rick: from web enumeration to root](https://medium.com/@HermesS55/pickle-rick-web-enumerasyonundan-roota-tam-bir-s%C4%B1zma-hikayesi-a7e869798af6)
- [Capture!: brute-forcing a CAPTCHA-protected login](https://medium.com/@HermesS55/capture-captcha-korumal%C4%B1-login-sayfas%C4%B1n%C4%B1-brute-force-ile-a%C5%9Fmak-025e1b3fdd45)
- [Mr. Robot CTF](https://medium.com/@HermesS55/tryhackme-mr-robot-ctf-walkthrough-0978630baaec)
- [Room 404](https://medium.com/@HermesS55/tryhackme-room-404-walkthrough-ve-%C3%B6%C4%9Frenme-notlar%C4%B1-3a4e97756581)

## Next

- [ ] Sysmon: trace a malicious process chain
- [ ] Wazuh home lab and first alert
- [ ] Test the Sigma rule in a SIEM and add two more detection rules
- [ ] Wireshark: DNS and beaconing analysis
- [ ] Phishing email header analysis
- [ ] Web attack logs: LFI and SQL injection
- [ ] One incident investigated from start to finish

## About this work

Everything here was run on my own computer or in TryHackMe rooms.
