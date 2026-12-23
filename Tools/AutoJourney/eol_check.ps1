# eol_check.ps1 : L8-6. Liste les fichiers suivis dont l'arbre de travail a des fins de ligne MELEES (CRLF et LF dans le meme fichier) ;
# ces fichiers font refuser les Edit multi-lignes. .gitattributes (text=auto eol=crlf) garde l'index en LF et l'arbre en CRLF : rien
# n'est reecrit dans le depot. -Fix remet l'arbre de travail en CRLF partout (octets : BOM et accents intacts, aucun diff git).
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\AutoJourney\eol_check.ps1 [-Root <worktree>] [-Fix]
# Code de sortie : 1 s'il reste des fichiers mixtes (sans -Fix), 0 sinon.
param(
  [string]$Root = '',
  [switch]$Fix,
  [switch]$ReportsOnly   # prio:332 : ne releve (et ne corrige) QUE les rapports non suivis de Docs\Rapports ; les fichiers suivis mixtes sont ignores (etape de cloture de session_gate)
)
if (-not $Root) { $Root = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)) }   # <worktree>\Tools\AutoJourney\eol_check.ps1
# 2026-11-12 (L9-4, session_gate Close le lance sur chaque worktree) : les binaires sont exclus du releve, git lisait leur contenu pour rien
# (Haldir : 3303 fichiers en 47 s, 2 s sans Content ; aucun fichier mixte dans Content). Un binaire n'a pas de fins de ligne a corriger.
$BinarySpecs = @('.', ':(exclude)*.uasset', ':(exclude)*.umap', ':(exclude)*.png', ':(exclude)*.jpg', ':(exclude)*.wav', ':(exclude)*.ogg', ':(exclude)*.fbx', ':(exclude)*.dll', ':(exclude)*.exe', ':(exclude)*.zip')
# Ligne 99 (recette 2026-11-12) : `git ls-files` en echec (pas un depot, .git casse) donnait une liste vide = « aucun fichier mixte » a tort : code 2.
$listed = @(git -C $Root ls-files --eol -- $BinarySpecs 2>$null)
if ($LASTEXITCODE -ne 0) { Write-Output "ERREUR git ls-files a echoue dans $Root (code $LASTEXITCODE) : fins de ligne NON controlees"; exit 2 }
$mixed = @($listed | Where-Object { $_ -match '\bw/mixed\b' } | ForEach-Object { ($_ -split "`t", 2)[1] })
# ARWEN-1813 (prio:312) : les rapports d'agents (Docs\Rapports) naissent mixtes : Write ecrit en LF, puis Add-Content / une redirection
# PowerShell ajoute une ligne en CRLF (ARWEN-1115.md L15, ARWEN-1127m1.md L29). Tant qu'ils ne sont pas commites, `git ls-files --eol`
# ne les voit pas (la cloture les signale apres coup, fichier suivi). On releve donc aussi les fichiers texte NON SUIVIS (non ignores) de
# Docs\Rapports ; -Fix les remet en CRLF sans jamais les mettre en scene.
$untracked = @()
# 2026-12-23 : .gitignore ignore tout Docs/Rapports/ : on liste les non suivis SANS --exclude-standard (ignores compris), mais jamais un sous-dossier
# a point (Docs/Rapports/.lu/ : marques de batch_report). Test : eol_check_test.ps1 (cas "Docs/Rapports/ ignore").
$others = @(git -C $Root ls-files --others -- 'Docs/Rapports' 2>$null)
foreach ($u in $others) {
  if ($u -notmatch '\.(md|txt|log)$' -or $u -match '/\.') { continue }
  # un rapport en cours d'ecriture par un autre agent est verrouille : on le saute (releve au prochain passage), jamais une exception
  try { $ub = [IO.File]::ReadAllBytes((Join-Path $Root $u)) } catch { continue }
  $hasCrlf = $false; $hasLf = $false
  for ($i = 0; $i -lt $ub.Length; $i++) { if ($ub[$i] -eq 10) { if ($i -gt 0 -and $ub[$i - 1] -eq 13) { $hasCrlf = $true } else { $hasLf = $true }; if ($hasCrlf -and $hasLf) { $untracked += $u; break } } }
}
if ($ReportsOnly) { $mixed = @() }   # prio:332 : seuls les rapports non suivis (releves ci-dessus) restent
if ($mixed.Count -eq 0 -and $untracked.Count -eq 0) { Write-Output "aucun fichier mixte dans $Root"; exit 0 }
$mixed = @($mixed) + @($untracked)
foreach ($f in $mixed) {
  $path = Join-Path $Root $f
  if (-not $Fix) { Write-Output "MIXTE $f"; continue }
  $in = [IO.File]::ReadAllBytes($path)
  $out = New-Object 'System.Collections.Generic.List[byte]' ($in.Length + 1024)
  for ($i = 0; $i -lt $in.Length; $i++) {
    $b = $in[$i]
    if ($b -eq 10 -and ($i -eq 0 -or $in[$i - 1] -ne 13)) { $out.Add(13); $out.Add(10) }   # LF seul -> CRLF
    else { $out.Add($b) }                                                                    # CRLF et le reste inchanges
  }
  [IO.File]::WriteAllBytes($path, $out.ToArray())
  # git prend un changement de taille pour une modification (status ' M' alors que diff est vide) : si le contenu converti est celui de l'index,
  # `git add` ne met en scene que le releve (aucun changement de contenu) ; un fichier vraiment modifie par ailleurs n'est jamais mis en scene.
  if ($untracked -notcontains $f) {   # un rapport non suivi n'est jamais mis en scene (git add) : l'agent ou commit_docs le commite
    git -C $Root diff --quiet -- $f 2>$null
    if ($LASTEXITCODE -eq 0) { git -C $Root add -- $f 2>$null }
  }
  Write-Output "CORRIGE $f"
}
if ($Fix) { exit 0 } else { Write-Output "$($mixed.Count) fichier(s) mixte(s) : relancer avec -Fix"; exit 1 }
