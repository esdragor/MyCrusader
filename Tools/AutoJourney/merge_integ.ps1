# merge_integ.ps1 (ARWEN-1255, axe 5 du 2026-12-11) : fusion d'une branche d'integration dans main, UN script, ARRET AU PREMIER FAIL. ASCII seulement.
# Mesure du 2026-12-11 : la fusion d'integ-188 est partie malgre un FAIL du gate (gate et merge lances dans une meme commande). Ici le gate est lu AVANT
# l'avance rapide et un FAIL (code <> 0 OU une ligne qui commence par FAIL) arrete tout : main n'avance jamais apres un FAIL.
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier> -Branch integ-N -IntegRoot <worktree sur integ-N> [-MainRoot <copie principale>] [-Docs "a,b"] [-DryRun]
# Etapes :
#   1. commit_docs.ps1 -Only <-Docs> dans -MainRoot (les docs de main sont commites PAR NOM, jamais les autres ; sans -Docs : etape sautee)
#   2. verifie que main n'a, depuis le depart d'integ-N, que des DOCS (sinon FAIL : du code de main n'a pas ete teste avec integ-N), puis `git merge main` dans -IntegRoot
#   3. session_gate.ps1 -Phase Merge -MainRoot <-MainRoot> -Branches <-Branch> (FAIL = arret, rien n'est fusionne dans main)
#   4. `git merge --ff-only <-Branch>` dans -MainRoot (jamais un merge commit dans main)
# -DryRun : imprime les lignes "PLAN <n> <commande>" et fait les verifications en lecture seule (branche de -IntegRoot, docs seuls) ; aucun commit, aucun merge.
# Lit integrate.ps1 sans l'editer : integrate.ps1 construit integ-N (build + tests), ce script ne fait QUE la fusion finale.
# Parametres reserves au test (merge_integ_test.ps1) : -GateScript, -CommitDocsScript. Codes : 0 PASS ; 1 FAIL (premier FAIL imprime) ; 3 usage.
param(
  [string] $Branch = '',
  [string] $IntegRoot = '',
  [string] $MainRoot = 'C:\Users\baudo\Documents\MyCrusader',
  [string[]] $Docs = @(),
  [string] $GateScript = '',
  [string] $CommitDocsScript = '',
  [switch] $DryRun
)
$ErrorActionPreference = 'Continue'
if (-not $GateScript) { $GateScript = Join-Path $PSScriptRoot 'session_gate.ps1' }
if (-not $CommitDocsScript) { $CommitDocsScript = Join-Path $PSScriptRoot 'commit_docs.ps1' }
$Docs = @($Docs | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
function Stop-Fail([string] $Why) { Write-Output "FAIL merge_integ : $Why"; exit 1 }
function Git-Text([string] $Dir, [string[]] $GitArgs) { return ((& git.exe -C $Dir -c core.quotepath=false @GitArgs 2>&1 | Out-String).Trim()) }
if (-not $Branch -or -not $IntegRoot) { Write-Output 'merge_integ : ERROR -Branch et -IntegRoot sont obligatoires'; exit 3 }
$IntegRoot = $IntegRoot.TrimEnd('\'); $MainRoot = $MainRoot.TrimEnd('\')
foreach ($d in @($IntegRoot, $MainRoot)) { if ((Git-Text $d @('rev-parse', '--is-inside-work-tree')) -ne 'true') { Stop-Fail "$d n'est pas un depot git" } }

# Verifications en lecture seule (aussi en -DryRun)
$cur = Git-Text $IntegRoot @('branch', '--show-current')
if ($cur -ne $Branch) { Stop-Fail "-IntegRoot est sur '$cur', pas sur '$Branch' (rien ne bouge)" }
$mainCur = Git-Text $MainRoot @('branch', '--show-current')
if ($mainCur -ne 'main') { Stop-Fail "-MainRoot est sur '$mainCur', pas sur main" }
$dirtyInteg = @((Git-Text $IntegRoot @('status', '--short', '--untracked-files=no')) -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($dirtyInteg.Count -gt 0) { Stop-Fail ("-IntegRoot a des fichiers suivis modifies : " + ($dirtyInteg -join ' ; ')) }
$DocRe = '^(Auto_Journey[^/]*\.md|EtapeDefini\.md|GDD\.md|Retours/.+|Placeholders[^/]*\.(txt|md)|[^/]*InProgress\.md|Docs/(GDD|Sujets|Rapports|Archive)/.+|Docs/[^/]+\.(md|txt|log))$'
$base = Git-Text $MainRoot @('merge-base', $Branch, 'main')
if (-not $base -or $base -match '\s') { Stop-Fail "pas de base commune entre $Branch et main : $base" }
$changed = @((Git-Text $MainRoot @('diff', '--name-only', "$base..main")) -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$codeOnMain = @($changed | Where-Object { $_ -notmatch $DocRe })
if ($codeOnMain.Count -gt 0) { Stop-Fail ("main a du CODE neuf depuis le depart de $Branch (non teste avec elle ; refaire l'integration sur main) : " + (($codeOnMain | Select-Object -First 10) -join ', ')) }

$docsArg = ($Docs -join ',')
if ($DryRun) {
  Write-Output ("PLAN 1 commit_docs.ps1 -Root $MainRoot -Only " + $(if ($Docs.Count) { $docsArg } else { '(sautee : pas de -Docs)' }))
  Write-Output "PLAN 2 git -C $IntegRoot merge --no-edit main ($($changed.Count) doc(s) de main depuis la base $($base.Substring(0, 9)))"
  Write-Output "PLAN 3 session_gate.ps1 -Phase Merge -MainRoot $MainRoot -Branches $Branch"
  Write-Output "PLAN 4 git -C $MainRoot merge --ff-only $Branch"
  Write-Output 'PASS merge_integ (DryRun) : verifications lues, rien commite ni fusionne'
  exit 0
}

# 1. docs de main, par nom
if ($Docs.Count -gt 0) {
  $cd = & powershell -NoProfile -ExecutionPolicy Bypass -File $CommitDocsScript -Root $MainRoot -Only $docsArg -Message ("Docs: session docs before merging $Branch") 2>&1 | Out-String
  $cdCode = $LASTEXITCODE
  Write-Output $cd.Trim()
  if ($cdCode -ne 0) { Stop-Fail "commit_docs.ps1 a refuse (code $cdCode) : rien fusionne" }
}

# 2. main dans la branche d'integration (la liste des docs de main a pu changer avec l'etape 1 : on refait le controle)
$changed = @((Git-Text $MainRoot @('diff', '--name-only', "$base..main")) -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$codeOnMain = @($changed | Where-Object { $_ -notmatch $DocRe })
if ($codeOnMain.Count -gt 0) { Stop-Fail ("apres l'etape 1, main a du CODE : " + ($codeOnMain -join ', ')) }
$mg = Git-Text $IntegRoot @('merge', '--no-edit', 'main')
$mgCode = $LASTEXITCODE
Write-Output $mg
if ($mgCode -ne 0) {
  Git-Text $IntegRoot @('merge', '--abort') | Out-Null
  Stop-Fail "git merge main dans $Branch a echoue (code $mgCode, merge annule) : rien dans main"
}

# 3. gate : FAIL = arret AVANT toute avance de main
$gt = & powershell -NoProfile -ExecutionPolicy Bypass -File $GateScript -Phase Merge -MainRoot $MainRoot -Branches $Branch 2>&1 | Out-String
$gtCode = $LASTEXITCODE
Write-Output $gt.Trim()
$gtFails = @($gt -split "`r?`n" | Where-Object { $_.Trim() -match '^FAIL\b' })
if ($gtCode -ne 0 -or $gtFails.Count -gt 0) { Stop-Fail ("session_gate -Phase Merge : code $gtCode, " + $gtFails.Count + " ligne(s) FAIL ; main n'avance pas") }

# 4. avance rapide de main
$ff = Git-Text $MainRoot @('merge', '--ff-only', $Branch)
$ffCode = $LASTEXITCODE
Write-Output $ff
if ($ffCode -ne 0) { Stop-Fail "git merge --ff-only $Branch refuse dans main (code $ffCode) : main inchange" }
Write-Output ("PASS merge_integ : main = " + (Git-Text $MainRoot @('rev-parse', '--short', 'HEAD')) + " (= $Branch)")
exit 0
