# domaines_pris_test.ps1 (AXE 4, TOOLS-1128) : test de domaines_pris.ps1 (Get-DomainConflict, fonction pure) et de son branchement dans launch_agent.ps1 (-Domain).
# Aucun C++, aucun editeur, aucun build. Usage : powershell -ExecutionPolicy Bypass -File <ce fichier>   (PASS/FAIL par cas, code 1 s'il y a un FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
. (Join-Path $Here 'domaines_pris.ps1')

# --- fonction pure ---
$table = @(
  '# Domaines pris',
  '| Domaine | Agent | Fichiers | Depuis |',
  '|---|---|---|---|',
  '| chasse IA | ALPHA-1 | Script\AI\Hunt.as, HOLHunt | 10:00 |',
  '| croisade | BETA-2 | Script\Rules\HOLCrusadeRules.as | 10:05 |',
  '| outils | GAMMA-3 | Tools\AutoJourney | 10:10 |'
)
$r = @(Get-DomainConflict -TableLines $table -Domain 'HOLHunt' -Agent 'ZETA-9')
Check ($r.Count -eq 1 -and $r[0] -eq 'ALPHA-1 (chasse IA)') 'meme mot qu''un fichier du releve = conflit nomme <AGENT> (<domaine>)' ($r -join '|')
$r = @(Get-DomainConflict -TableLines $table -Domain 'Script/AI' -Agent 'ZETA-9')
Check ($r.Count -eq 1 -and $r[0] -like 'ALPHA-1*') 'dossier parent (Script/AI, barre normalisee) recoupe Script\AI\Hunt.as' ($r -join '|')
$r = @(Get-DomainConflict -TableLines $table -Domain 'Tools\AutoJourney\launch_agent.ps1' -Agent 'ZETA-9')
Check ($r.Count -eq 1 -and $r[0] -like 'GAMMA-3*') 'fichier sous un dossier pris = conflit' ($r -join '|')
$r = @(Get-DomainConflict -TableLines $table -Domain 'CROISADE' -Agent 'ZETA-9')
Check ($r.Count -eq 1 -and $r[0] -like 'BETA-2*') 'domaine : casse ignoree' ($r -join '|')
$r = @(Get-DomainConflict -TableLines $table -Domain 'Script\UI' -Agent 'ZETA-9')
Check ($r.Count -eq 0) 'domaine libre : aucun conflit' ($r -join '|')
$r = @(Get-DomainConflict -TableLines $table -Domain 'HOLHunt' -Agent 'alpha-1')
Check ($r.Count -eq 0) 'ses propres lignes ne sont pas un conflit (casse ignoree)' ($r -join '|')
$r = @(Get-DomainConflict -TableLines $table -Domain 'HOLHunt, croisade' -Agent 'ZETA-9')
Check ($r.Count -eq 2) 'deux domaines vises = deux agents nommes' ($r -join '|')
$r = @(Get-DomainConflict -TableLines $table -Domain '' -Agent 'ZETA-9')
Check ($r.Count -eq 0) 'sans domaine : rien' ($r -join '|')

# --- branchement dans launch_agent.ps1 (-Domain / -DomainsFile) ---
$Tool = Join-Path $Here 'launch_agent.ps1'
# HALDIR-1100: on an integ-N worktree launch_agent.ps1 (SAURON-1010) refuses -Root $Here without -FeuVert.
$FvHere = Join-Path ([IO.Path]::GetTempPath()) 'domaines-feuvert-here.txt'; [IO.File]::WriteAllText($FvHere, 'test accord')
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('domaines-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Tmp -Force | Out-Null
$Jour = Join-Path $Tmp 'Auto_Journey_Jour.md'
$Ren = Join-Path $Tmp 'Rapports'
$Dom = Join-Path $Tmp 'Domaines_pris.md'
$d = Get-Date -Format 'yyyy-MM-dd'
[IO.File]::WriteAllText($Jour, "## Agents du $d`r`n`r`n| Agent | Worktree | Branche | Commits | Tache | C++ |`r`n| OLD-1 | HeroesOfLiberty-Old | b | - | x | sans C++ |`r`n")
[IO.File]::WriteAllText($Dom, (($table -join "`r`n") + "`r`n"))
function Get-Enonce([string]$Name) { $p = Join-Path $Ren "ENONCE-$Name.txt"; if (Test-Path -LiteralPath $p) { [IO.File]::ReadAllText($p) } else { '' } }

$o1 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'ZETA-9' -Root $Here -FeuVert $FvHere -Task 'chasse' -Domain 'HOLHunt' -DomainsFile $Dom -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate)
$e1 = Get-Enonce 'ZETA-9'
Check ($o1.Count -eq 1 -and $o1[0] -match '^PASS ZETA-9 arret 10:30 enonce .* WARN domaine pris par ALPHA-1 \(chasse IA\)$') 'launch_agent -Domain pris : UNE ligne PASS ... WARN domaine pris par <AGENT>' ($o1 -join '|')
Check ($e1 -match 'Domaines_pris\.md' -and $e1 -match 'ALPHA-1') 'launch_agent -Domain pris : l''enonce (ligne Fichiers deja pris) nomme Domaines_pris.md et l''agent' $e1
Check (@($e1 -split "`r?`n" | Where-Object { $_.Trim() }).Count -eq 8) 'launch_agent -Domain pris : l''enonce reste a 8 lignes' $e1

$o2 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'ZETA-8' -Root $Here -FeuVert $FvHere -Task 'ui' -Domain 'Script\UI' -DomainsFile $Dom -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate)
Check ($o2.Count -eq 1 -and $o2[0] -notmatch 'WARN') 'launch_agent -Domain libre : pas d''avertissement' ($o2 -join '|')
Check ((Get-Enonce 'ZETA-8') -notmatch 'Domaines_pris') 'launch_agent -Domain libre : l''enonce ne cite pas Domaines_pris.md'

$o3 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'ZETA-7' -Root $Here -FeuVert $FvHere -Task 'x' -Domain 'HOLHunt' -DomainsFile (Join-Path $Tmp 'absent.md') -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate)
Check ($LASTEXITCODE -eq 0 -and $o3.Count -eq 1 -and $o3[0] -match '^PASS ZETA-7 ' -and $o3[0] -notmatch 'WARN') 'launch_agent -Domain, releve absent : PASS sans avertissement' ($o3 -join '|')

$o4 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'ZETA-6' -Root $Here -FeuVert $FvHere -Task 'x' -DomainsFile $Dom -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate)
Check ($o4.Count -eq 1 -and $o4[0] -notmatch 'WARN') 'launch_agent sans -Domain : aucun avertissement (comportement inchange)' ($o4 -join '|')

Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
Write-Output ("domaines_pris_test : " + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
exit $(if ($Fails -eq 0) { 0 } else { 1 })
