# SAURON-2350: net_match.ps1 -ServerSettings must reach the server of an ORDINARY match (no -Units). It sat inside the `if ($Units -gt 0)` block, so a
# client-side rule test (-ClientSequenceFile with "hol.Dawn.Reinforcements 1" on the server) lost its settings silently.
# Reads the script's syntax tree (nothing is launched): the statement `$ServerCommands += $ServerSettings` must exist and have no `if` whose
# condition mentions $Units among its ancestors. Exit 0 = green, 1 = red.
param([string] $File = (Join-Path $PSScriptRoot "net_match.ps1"))
$Errors = $null
$Ast = [System.Management.Automation.Language.Parser]::ParseFile($File, [ref]$null, [ref]$Errors)
if ($Errors.Count -gt 0) { Write-Host "net_match_serversettings_test: $File does not parse"; exit 1 }
$Found = $Ast.FindAll({ param($Node)
    $Node -is [System.Management.Automation.Language.AssignmentStatementAst] -and
    $Node.Operator -eq 'PlusEquals' -and
    $Node.Left.Extent.Text -eq '$ServerCommands' -and
    $Node.Right.Extent.Text -eq '$ServerSettings' }, $true)
if ($Found.Count -ne 1) { Write-Host "net_match_serversettings_test: RED, found $($Found.Count) statement(s) `$ServerCommands += `$ServerSettings (want 1)"; exit 1 }
$Node = $Found[0]
$Parent = $Node.Parent
while ($Parent) {
    if ($Parent -is [System.Management.Automation.Language.IfStatementAst]) {
        foreach ($Clause in $Parent.Clauses) {
            if ($Clause.Item2.Extent.StartOffset -le $Node.Extent.StartOffset -and $Node.Extent.EndOffset -le $Clause.Item2.Extent.EndOffset -and $Clause.Item1.Extent.Text -match '\$Units') {
                Write-Host "net_match_serversettings_test: RED, -ServerSettings is applied only under: if ($($Clause.Item1.Extent.Text)) (line $($Node.Extent.StartLineNumber))"
                exit 1
            }
        }
    }
    $Parent = $Parent.Parent
}
Write-Host "net_match_serversettings_test: PASS (-ServerSettings applied outside any -Units condition, line $($Node.Extent.StartLineNumber))"
exit 0
