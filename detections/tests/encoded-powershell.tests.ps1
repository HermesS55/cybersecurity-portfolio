# Tests for encoded-powershell.ps1 and the regular expression in the Sigma version.
# The sample command lines are only text. Nothing in them is run.
#
# Run:  powershell -ExecutionPolicy Bypass -File .\encoded-powershell.tests.ps1

$rule = Join-Path $PSScriptRoot '..\encoded-powershell.ps1'
$sigmaText = [IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\encoded-powershell.sigma.yml'))
$sigmaPattern = [regex]::Match($sigmaText, "CommandLine\|re: '(.+)'").Groups[1].Value.Replace("''", "'")
if (-not $sigmaPattern) { 'Could not read the Sigma pattern'; exit 1 }

$code = 'dwBoAG8AYQBtAGkA'                                  # whoami
$long = 'RwBlAHQALQBEAGEAdABlADsAIAB3AGgAbwBhAG0AaQA='      # Get-Date; whoami
$dash = [char]0x2013

# Catch = expected result. Sigma is set only where the Sigma version should differ.
$cases = @(
    @{ Catch = $true;  Line = "powershell.exe -e $code" }
    @{ Catch = $true;  Line = "powershell.exe -ec $code" }
    @{ Catch = $true;  Line = "powershell.exe -en $code" }
    @{ Catch = $true;  Line = "powershell.exe -enc $code" }
    @{ Catch = $true;  Line = "powershell.exe -encod $code" }
    @{ Catch = $true;  Line = "powershell.exe -EncodedCommand $code" }
    @{ Catch = $true;  Line = "powershell.exe -ENCODEDCOMMAND $code" }
    @{ Catch = $true;  Line = "powershell.exe /e $code" }
    @{ Catch = $true;  Line = "powershell.exe /ec $code" }
    @{ Catch = $true;  Line = "powershell.exe /enc $code" }
    @{ Catch = $true;  Line = "powershell.exe /EncodedCommand $code" }
    @{ Catch = $true;  Line = "powershell.exe -NoProfile -ExecutionPolicy Bypass -enc $long" }
    @{ Catch = $true;  Line = "powershell.exe -enc `"$code`"" }
    @{ Catch = $true;  Line = "powershell.exe ${dash}enc $code"; Sigma = $false }

    @{ Catch = $false; Line = 'powershell.exe' }
    @{ Catch = $false; Line = 'powershell.exe -Command "Get-Content a.txt -Encoding utf8"' }
    @{ Catch = $false; Line = 'powershell.exe -Command "Get-Content a.txt -Encoding Unicode"' }
    @{ Catch = $false; Line = 'powershell.exe -ExecutionPolicy Bypass -File a.ps1' }
    @{ Catch = $false; Line = 'powershell.exe -ex Bypass -File a.ps1' }
    @{ Catch = $false; Line = 'powershell.exe -ep Bypass -File a.ps1' }
    @{ Catch = $false; Line = 'powershell.exe -NoProfile -File C:\my-enc\run.ps1' }
    @{ Catch = $false; Line = 'powershell.exe -Command "Write-Output -enc"' }
    @{ Catch = $false; Line = 'powershell.exe -enc notbase64'; Sigma = $true }
)

$failed = 0
foreach ($case in $cases) {
    $sigmaExpected = if ($case.ContainsKey('Sigma')) { $case.Sigma } else { $case.Catch }
    $ruleResult = @(& $rule -CommandLine $case.Line).Count -gt 0
    $sigmaResult = [regex]::IsMatch($case.Line, $sigmaPattern, 'CultureInvariant')
    $ok = ($ruleResult -eq $case.Catch) -and ($sigmaResult -eq $sigmaExpected)
    if (-not $ok) { $failed++ }
    '{0}  rule={1,-5} sigma={2,-5} {3}' -f $(if ($ok) { 'PASS' } else { 'FAIL' }), $ruleResult, $sigmaResult, $case.Line
}

# The decoded text must be complete, not only matched.
$decoded = (& $rule -CommandLine "powershell.exe -enc $long").Decoded
$ok = $decoded -ceq 'Get-Date; whoami'
if (-not $ok) { $failed++ }
'{0}  decoded text: {1}' -f $(if ($ok) { 'PASS' } else { 'FAIL' }), $decoded

''
'{0} passed, {1} failed' -f ($cases.Count + 1 - $failed), $failed
exit $failed
