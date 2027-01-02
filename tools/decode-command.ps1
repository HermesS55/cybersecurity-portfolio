# Decodes one encoded command and warns if it contains a word from keywords.txt.
# The decoded text is only displayed. It is never run.

$kelimeler = Get-Content (Join-Path $PSScriptRoot 'keywords.txt') | Where-Object { $_.Trim() }

$kod = Read-Host 'Kod ver'
$sayilar = [Convert]::FromBase64String($kod)
$sonuc = [Text.Encoding]::Unicode.GetString($sayilar)
"Kodlu: $kod"
"Cozulen: $sonuc"
# OrdinalIgnoreCase: also finds WHOAMI on Turkish Windows, where I and i are different letters.
$bulunan = $kelimeler | Where-Object { $sonuc.IndexOf($_, [StringComparison]::OrdinalIgnoreCase) -ge 0 }
if ($bulunan) { "DIKKAT: supheli komut" }
