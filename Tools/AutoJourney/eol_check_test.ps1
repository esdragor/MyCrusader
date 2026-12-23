# eol_check_test.ps1 : ARWEN-1813 (prio:312). Les rapports ecrits par les agents (Docs\Rapports\*.md|txt) naissent a fins de ligne MELEES :
# l'outil Write ecrit en LF, puis un Add-Content / une redirection PowerShell ajoute une ligne en CRLF (ARWEN-1115.md L15, ARWEN-1127m1.md L29,
# 0a-RETOURSDIR-0917.md L17). Tant que le rapport n'est pas commite, `git ls-files --eol` ne le voit pas : la cloture le signale trop tard
# (fichier suivi, mixte) et l'Edit multi-lignes est refuse. eol_check.ps1 doit donc releve et corriger AUSSI les fichiers texte non suivis
# (non ignores) de Docs\Rapports, sans jamais les mettre en scene (git add).
# La valeur attendue vient de l'outil (sortie, code, octets du fichier apres -Fix), pas d'une constante recopiee.
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\AutoJourney\eol_check_test.ps1   (code 0 = vert)
$ErrorActionPreference = 'Continue'   # git ecrit ses avertissements LF/CRLF sur stderr : ils ne doivent pas arreter le test
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Eol = Join-Path $Here 'eol_check.ps1'
$script:Fails = 0
function Check([bool]$ok, [string]$name, [string]$detail = '') {
  if ($ok) { Write-Output "PASS  $name" } else { $script:Fails++; Write-Output "FAIL  $name $detail" }
}
function Count-Eol([string]$Path) {
  $b = [IO.File]::ReadAllBytes($Path); $crlf = 0; $lf = 0
  for ($i = 0; $i -lt $b.Length; $i++) { if ($b[$i] -eq 10) { if ($i -gt 0 -and $b[$i - 1] -eq 13) { $crlf++ } else { $lf++ } } }
  return @{ Crlf = $crlf; Lf = $lf }
}
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('eolchk_' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path (Join-Path $Tmp 'Docs\Rapports') -Force | Out-Null
try {
  git -C $Tmp init -q 2>$null
  git -C $Tmp config user.email 'eol@test.local'; git -C $Tmp config user.name 'eol test'
  [IO.File]::WriteAllText((Join-Path $Tmp '.gitattributes'), "* text=auto eol=crlf`n")
  [IO.File]::WriteAllText((Join-Path $Tmp 'README.md'), "a`r`nb`r`n")
  git -C $Tmp add -- .gitattributes README.md 2>$null
  git -C $Tmp commit -q -m 'init' 2>$null
  # rapport d'agent non commite : 14 lignes LF (Write) + 1 ligne CRLF (Add-Content), comme ARWEN-1115.md
  $rep = Join-Path $Tmp 'Docs\Rapports\AGENT-1.md'
  $enc = New-Object Text.UTF8Encoding $false
  [IO.File]::WriteAllText($rep, ((1..14 | ForEach-Object { "ligne $_" }) -join "`n") + "`n", $enc)
  [IO.File]::AppendAllText($rep, "AFTER_COMMIT: PASS`r`n", $enc)
  # rapport propre non commite : LF seul (sortie de Write), ne doit PAS etre signale
  $lfOnly = Join-Path $Tmp 'Docs\Rapports\AGENT-2.md'
  [IO.File]::WriteAllText($lfOnly, "x`ny`n", $enc)
  $before = Count-Eol $rep
  Check ($before.Crlf -gt 0 -and $before.Lf -gt 0) 'fixture : le rapport non suivi est bien mixte' ("crlf=" + $before.Crlf + " lf=" + $before.Lf)

  $out = @(& $Eol -Root $Tmp 2>&1); $code = $LASTEXITCODE
  $txt = $out -join "`n"
  Check ($txt -match 'MIXTE\s+Docs/Rapports/AGENT-1\.md' -and $code -eq 1) 'sans -Fix : le rapport non suivi est liste MIXTE, code 1' "code=$code out=$txt"
  Check (-not ($txt -match 'AGENT-2\.md')) 'sans -Fix : un rapport LF seul (non mixte) n''est pas signale' $txt

  $out2 = @(& $Eol -Root $Tmp -Fix 2>&1); $code2 = $LASTEXITCODE
  $after = Count-Eol $rep
  Check ($code2 -eq 0 -and $after.Lf -eq 0 -and $after.Crlf -eq ($before.Crlf + $before.Lf)) 'avec -Fix : tout le rapport est en CRLF, aucune ligne perdue' ("code=$code2 crlf=" + $after.Crlf + " lf=" + $after.Lf + " out=" + ($out2 -join ' '))
  $staged = @(git -C $Tmp diff --cached --name-only 2>$null)
  Check ($staged.Count -eq 0) 'avec -Fix : le rapport non suivi n''est jamais mis en scene (git add)' ($staged -join ',')
  $out3 = @(& $Eol -Root $Tmp 2>&1); $code3 = $LASTEXITCODE
  Check ($code3 -eq 0) 'apres -Fix : eol_check code 0' ($out3 -join ' ')
  # prio:332 (FARAMIR-0955) : -ReportsOnly (etape de cloture de session_gate) ne releve et ne corrige que les rapports NON SUIVIS ; un fichier SUIVI mixte reste intact
  [IO.File]::WriteAllBytes((Join-Path $Tmp 'README.md'), [Text.Encoding]::UTF8.GetBytes("a`r`nb`nc`r`n"))
  $rep5 = Join-Path $Tmp 'Docs\Rapports\AGENT-5.md'
  [IO.File]::WriteAllText($rep5, "p`nq`n", $enc); [IO.File]::AppendAllText($rep5, "r`r`n", $enc)
  $readmeBefore = Count-Eol (Join-Path $Tmp 'README.md'); $rep5Before = Count-Eol $rep5
  $o5 = @(& $Eol -Root $Tmp -ReportsOnly 2>&1) -join "`n"
  Check ($o5 -match 'MIXTE\s+Docs/Rapports/AGENT-5\.md' -and -not ($o5 -match 'README\.md')) 'prio:332 -ReportsOnly : liste le rapport non suivi mixte, pas le fichier suivi mixte' $o5
  $o6 = @(& $Eol -Root $Tmp -ReportsOnly -Fix 2>&1) -join "`n"; $code6 = $LASTEXITCODE
  $readmeAfter = Count-Eol (Join-Path $Tmp 'README.md'); $rep5After = Count-Eol $rep5
  Check ($code6 -eq 0 -and $rep5After.Lf -eq 0 -and $rep5After.Crlf -eq ($rep5Before.Crlf + $rep5Before.Lf)) 'prio:332 -ReportsOnly -Fix : le rapport non suivi est en CRLF, aucune ligne perdue' ("code=$code6 crlf=" + $rep5After.Crlf + " lf=" + $rep5After.Lf + " out=" + $o6)
  Check ($readmeAfter.Lf -eq $readmeBefore.Lf -and $readmeAfter.Crlf -eq $readmeBefore.Crlf) 'prio:332 -ReportsOnly -Fix : le fichier suivi mixte n''est pas modifie' ("avant lf=" + $readmeBefore.Lf + " apres lf=" + $readmeAfter.Lf)
  [IO.File]::WriteAllBytes((Join-Path $Tmp 'README.md'), [Text.Encoding]::UTF8.GetBytes("a`r`nb`r`n"))   # remet le fichier suivi propre pour le cas du rapport verrouille ci-dessous
  # un rapport verrouille (un autre agent l'ecrit) ne fait pas planter l'outil (GLORFINDEL-1813_red.txt, 18:15) : saute, code 0
  $locked = Join-Path $Tmp 'Docs\Rapports\AGENT-3.md'
  [IO.File]::WriteAllText($locked, "a`nb`r`n", $enc)
  $fs = [IO.File]::Open($locked, [IO.FileMode]::Open, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
  try { $out4 = @(& $Eol -Root $Tmp 2>&1); $code4 = $LASTEXITCODE } finally { $fs.Dispose() }
  Check ($code4 -eq 0 -and -not ($out4 -join ' ' -match 'Exception')) 'un rapport verrouille est saute, pas d''exception, code 0' ("code=$code4 out=" + ($out4 -join ' '))
  # 2026-12-23 : .gitignore ignore tout Docs/Rapports/ ; un rapport non suivi IGNORE et mixte est toujours releve et corrige (jamais mis en scene),
  # mais les marques de batch_report (Docs/Rapports/.lu/, sous-dossier a point) ne sont jamais touchees.
  [IO.File]::WriteAllText((Join-Path $Tmp '.gitignore'), "Docs/Rapports/`n")
  $rep6 = Join-Path $Tmp 'Docs\Rapports\AGENT-6.md'
  [IO.File]::WriteAllText($rep6, "s`nt`n", $enc); [IO.File]::AppendAllText($rep6, "u`r`n", $enc)
  New-Item -ItemType Directory -Path (Join-Path $Tmp 'Docs\Rapports\.lu') -Force | Out-Null
  $mark = Join-Path $Tmp 'Docs\Rapports\.lu\AGENT.txt'
  [IO.File]::WriteAllText($mark, "h1`nh2`r`n", $enc)
  $markBefore = [IO.File]::ReadAllBytes($mark)
  $o7 = @(& $Eol -Root $Tmp -ReportsOnly 2>&1) -join "`n"
  Check ($o7 -match 'MIXTE\s+Docs/Rapports/AGENT-6\.md' -and -not ($o7 -match '\.lu/')) 'Docs/Rapports/ ignore : le rapport ignore mixte est liste, pas la marque .lu/' $o7
  $o8 = @(& $Eol -Root $Tmp -ReportsOnly -Fix 2>&1) -join "`n"
  $rep6After = Count-Eol $rep6
  $staged8 = @(git -C $Tmp diff --cached --name-only 2>$null)
  Check ($rep6After.Lf -eq 0 -and $rep6After.Crlf -eq 3 -and $staged8.Count -eq 0) 'Docs/Rapports/ ignore : -Fix met le rapport ignore en CRLF, sans git add' ("crlf=" + $rep6After.Crlf + " lf=" + $rep6After.Lf + " staged=" + ($staged8 -join ',') + " out=$o8")
  Check ((@(Compare-Object $markBefore ([IO.File]::ReadAllBytes($mark))).Count -eq 0)) 'Docs/Rapports/ ignore : -Fix ne touche pas la marque .lu/'
} finally {
  Remove-Item -LiteralPath $Tmp -Recurse -Force -ErrorAction SilentlyContinue
}
if ($script:Fails -gt 0) { Write-Output "eol_check_test : $($script:Fails) FAIL"; exit 1 }
Write-Output 'eol_check_test : PASS'; exit 0
