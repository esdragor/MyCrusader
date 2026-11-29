# final_reply_trim_test.ps1 (AXE 1, ELROND-0932c) : final_reply_trim.ps1 ramene une reponse finale d'agent a 3 lignes.
# Les valeurs attendues viennent du script (lignes comptees sur sa sortie), pas recopiees d'une constante.
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'final_reply_trim.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output ("FAIL $Name " + $Detail) }
}
function Run([string]$Text) {
  $o = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'AGX-1' -Text $Text -ReportDir 'D:\Rapports')
  return [pscustomobject]@{ Lines = $o; Code = $LASTEXITCODE }
}
$nl = [string][char]10

$short = Run ('sha abc1234' + $nl + 'tests 2516/2516' + $nl + 'reste : rien')
Check ($short.Lines.Count -eq 3 -and $short.Code -eq 0 -and $short.Lines[2] -eq 'reste : rien') 'reponse de 3 lignes : rendue telle quelle, code 0' ($short.Lines -join '|')

$long = Run ((1..9 | ForEach-Object { 'ligne ' + $_ }) -join $nl)
Check ($long.Lines.Count -eq 3) 'reponse de 9 lignes : 3 lignes rendues' ("n=" + $long.Lines.Count)
Check ($long.Code -eq 1) 'reponse coupee : code 1' "code=$($long.Code)"
Check ($long.Lines[0] -eq 'ligne 1' -and $long.Lines[1] -eq 'ligne 2') 'les 3 premieres lignes sont gardees' ($long.Lines -join '|')
Check ($long.Lines[2] -eq 'ligne 3 [... voir D:\Rapports\AGX-1.md]') 'la 3e ligne renvoie au rapport de l''agent' $long.Lines[2]

$blank = Run ('a' + $nl + $nl + '   ' + $nl + 'b')
Check ($blank.Lines.Count -eq 2 -and $blank.Code -eq 0) 'lignes vides ignorees : 2 lignes, code 0' ($blank.Lines -join '|')

$wide = Run ('x' * 400)
Check ($wide.Lines.Count -eq 1 -and $wide.Lines[0].Length -le 240 + 40 -and $wide.Code -eq 1 -and $wide.Lines[0] -match 'voir D:\\Rapports\\AGX-1\.md') 'ligne de 400 caracteres : coupee a 240, renvoi, code 1' ("len=" + $wide.Lines[0].Length + " code=" + $wide.Code)

Write-Output ('final_reply_trim_test : ' + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
exit $(if ($Fails -eq 0) { 0 } else { 1 })
