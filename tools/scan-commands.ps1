# Reads encoded commands from the real Windows PowerShell log (Event ID 400)
# and prints the ones that contain a word from keywords.txt.
# Finding and decoding is done by ../detections/encoded-powershell.ps1.
# The decoded text is only displayed. It is never run.
#
# Examples:
#   .\scan-commands.ps1                            (last 7 days)
#   .\scan-commands.ps1 -StartTime '2026-12-24'

param(
    [datetime]$StartTime = (Get-Date).AddDays(-7),
    [datetime]$EndTime = (Get-Date)
)

$kelimeler = Get-Content (Join-Path $PSScriptRoot 'keywords.txt') | Where-Object { $_.Trim() }
$kural = Join-Path $PSScriptRoot '..\detections\encoded-powershell.ps1'
$olaylar = @(& $kural -StartTime $StartTime -EndTime $EndTime)

$supheli = 0
foreach ($olay in $olaylar) {
    $sonuc = $olay.Decoded
    # OrdinalIgnoreCase: also finds WHOAMI on Turkish Windows, where I and i are different letters.
    $bulunan = $kelimeler | Where-Object { $sonuc.IndexOf($_, [StringComparison]::OrdinalIgnoreCase) -ge 0 }
    if ($bulunan) {
        $supheli++
        "SUPHELI: $($olay.TimeCreated.ToString('yyyy-MM-dd HH:mm:ss'))  $sonuc"
    }
}
"Kodlu komut: $($olaylar.Count), supheli: $supheli"
