$kodlar = 'dwBoAG8AYQBtAGkA', 'RwBlAHQALQBEAGEAdABlAA==', 'aABvAHMAdABuAGEAbQBlAA=='
foreach ($kod in $kodlar) {
    $sayilar = [Convert]::FromBase64String($kod)
    $sonuc = [Text.Encoding]::Unicode.GetString($sayilar)
    if ($sonuc -match 'whoami|hostname') { "SUPHELI: $sonuc" }
}
