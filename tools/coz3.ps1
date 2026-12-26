$kod = Read-Host 'Kod ver'
$sayilar = [Convert]::FromBase64String($kod)
$sonuc = [Text.Encoding]::Unicode.GetString($sayilar)
"Kodlu: $kod"
"Cozulen: $sonuc"
if ($sonuc -match 'whoami|hostname|net user') { "DIKKAT: supheli komut" }
