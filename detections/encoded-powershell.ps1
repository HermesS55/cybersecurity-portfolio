# Finds PowerShell sessions started with an encoded command.
# Source: Windows PowerShell log, Event ID 400 (engine started)
#
# Matches every short form PowerShell accepts: -e, -ec, -en, -enc ... -EncodedCommand,
# also with / instead of -. Does not match -Encoding or -ExecutionPolicy.
# A match is reported only if the value after the parameter is valid Base64.
#
# Examples:
#   .\encoded-powershell.ps1                                  (last 7 days)
#   .\encoded-powershell.ps1 -StartTime '2026-12-24' -EndTime '2026-12-26'
#   .\encoded-powershell.ps1 -CommandLine 'powershell -e dwBoAG8AYQBtAGkA'   (test one line, no log)
#
# The decoded text is only displayed. It is never run.
# The report ../reports/encoded-powershell.md describes the first version of this rule.

param(
    [datetime]$StartTime = (Get-Date).AddDays(-7),
    [datetime]$EndTime = (Get-Date),
    [string[]]$CommandLine
)

# CultureInvariant matters: on Turkish Windows, a normal case-insensitive
# match does not treat I and i as the same letter.
$options = [Text.RegularExpressions.RegexOptions]'IgnoreCase, CultureInvariant'
$names = 'e|ec|en|enc|enco|encod|encode|encoded|encodedc|encodedco|encodedcom|encodedcomm|encodedcomma|encodedcomman|encodedcommand'
# \u2013-\u2015 are long dashes, which PowerShell also accepts.
$pattern = '(?:^|\s)["'']?[-/\u2013\u2014\u2015](?<name>' + $names + ')["'']?\s+["'']?(?<code>[A-Za-z0-9+/]{4,}={0,2})(?=["''\s]|$)'
$rule = New-Object Text.RegularExpressions.Regex($pattern, $options)

function Find-EncodedCommand([string]$Line) {
    foreach ($match in $rule.Matches($Line)) {
        $code = $match.Groups['code'].Value
        try { $bytes = [Convert]::FromBase64String($code) } catch { continue }
        [pscustomobject]@{
            Parameter = $match.Groups['name'].Value
            Encoded   = $code
            Decoded   = [Text.Encoding]::Unicode.GetString($bytes)
        }
    }
}

if ($PSBoundParameters.ContainsKey('CommandLine')) {
    foreach ($line in $CommandLine) { Find-EncodedCommand $line }
    return
}

$filter = @{ LogName = 'Windows PowerShell'; Id = 400; StartTime = $StartTime; EndTime = $EndTime }
try {
    $events = @(Get-WinEvent -FilterHashtable $filter -ErrorAction Stop)
} catch {
    if ($_.FullyQualifiedErrorId -like 'NoMatchingEventsFound*') { return }
    throw
}

foreach ($logEvent in $events) {
    # The third field holds the event details, including the command line.
    $line = [regex]::Match($logEvent.Properties[2].Value, 'HostApplication=(.*)').Groups[1].Value
    foreach ($hit in Find-EncodedCommand $line) {
        [pscustomobject]@{
            TimeCreated = $logEvent.TimeCreated
            RecordId    = $logEvent.RecordId
            Parameter   = $hit.Parameter
            Decoded     = $hit.Decoded
            Encoded     = $hit.Encoded
        }
    }
}
