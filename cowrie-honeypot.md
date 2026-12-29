# Cybersecurity Portfolio

Blue team lab work by [Nihatcan Şatıroğlu](https://github.com/HermesS55). I run a technique on my own machine, find the trace it leaves in the logs, then write a rule that catches it.

**Start here:** [Investigating an encoded PowerShell command](reports/encoded-powershell.md). My filter missed the short form of the parameter, I fixed it, and the fixed version turned up an event I had forgotten about.

## Contents

| File | What it is |
|---|---|
| [reports/encoded-powershell.md](reports/encoded-powershell.md) | Investigation report: Event ID 400, Base64 decoding, verdict |
| [detections/encoded-powershell.ps1](detections/encoded-powershell.ps1) | Log query that finds PowerShell started with an encoded command |
| [tools/coz3.ps1](tools/coz3.ps1) | Decodes one encoded command and warns if it looks suspicious |
| [tools/tara.ps1](tools/tara.ps1) | Decodes a list of encoded commands and prints only the suspicious ones |
| [honeypot/](honeypot/) | Low-interaction Python honeypot that logs login attempts, plus a log analysis script (README in Turkish) |
| [reports/cowrie-honeypot.md](reports/cowrie-honeypot.md) | Cowrie honeypot in Docker: I attacked it, read my traces in the log and found what gives it away |

How to run the scripts: [tools/README.md](tools/README.md)

## CTF write-ups (in Turkish, on Medium)

- [Pickle Rick: from web enumeration to root](https://medium.com/@HermesS55/pickle-rick-web-enumerasyonundan-roota-tam-bir-s%C4%B1zma-hikayesi-a7e869798af6)
- [Capture!: brute-forcing a CAPTCHA-protected login](https://medium.com/@HermesS55/capture-captcha-korumal%C4%B1-login-sayfas%C4%B1n%C4%B1-brute-force-ile-a%C5%9Fmak-025e1b3fdd45)
- [Mr. Robot CTF](https://medium.com/@HermesS55/tryhackme-mr-robot-ctf-walkthrough-0978630baaec)
- [Room 404](https://medium.com/@HermesS55/tryhackme-room-404-walkthrough-ve-%C3%B6%C4%9Frenme-notlar%C4%B1-3a4e97756581)

## Roadmap

- [x] Windows logs: find and decode an encoded PowerShell command
- [ ] Make `tara.ps1` read directly from the Windows event log
- [ ] Sysmon: trace a malicious process chain
- [ ] Wazuh home lab and first alert
- [ ] Three detection rules of my own
- [ ] Wireshark: DNS and beaconing analysis
- [ ] Phishing email header analysis
- [ ] Web attack logs: LFI and SQL injection
- [ ] One incident investigated from start to finish

## About this work

I am learning, and these are guided exercises: I study with an AI tutor, and write and test the scripts on my own machine. Everything here was run on my own computer or in TryHackMe rooms.
