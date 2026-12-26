# Finds PowerShell sessions started with an encoded command.
# Source: Windows PowerShell log, Event ID 400 (engine started)
# Matches -enc and -EncodedCommand. Does not match -e or -ec.
# Details: ../reports/encoded-powershell.md

Get-WinEvent -FilterHashtable @{LogName='Windows PowerShell'; Id=400} -MaxEvents 50 |
    Where-Object { $_.Message -match '-enc' } |
    Format-List TimeCreated, Message
