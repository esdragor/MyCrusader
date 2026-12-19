# agent_rules_fields_test.ps1 (FARAMIR-1115, prio:294, L19-2) : le bloc « Rapport final » d'agent_rules.md porte le champ
# DIAGNOSTICS_AS (consigne de brief_commun.md : relire les diagnostics Angelscript avant le rapport), et ce champ ne bloque pas
# batch_report.ps1 (un rapport aux 13 champs d'origine reste « fini » : les agents deja lances n'ont pas ce champ).
# Les valeurs attendues viennent des fichiers lus (bloc d'agent_rules.md, sortie de batch_report.ps1), jamais recopiees ici.
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Rules = Join-Path $Here 'agent_rules.md'
$Brief = Join-Path $Here 'brief_commun.md'
$Tool = Join-Path $Here 'batch_report.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output ("FAIL $Name " + $Detail) }
}
$rules = Get-Content -LiteralPath $Rules -Raw -Encoding UTF8
$block = if ($rules -match '(?s)## Rapport final.*?```\r?\n(.*?)```') { $Matches[1] } else { '' }
$blockLines = @($block -split '\r?\n' | Where-Object { $_.Trim() })
Check ($blockLines.Count -ge 13) 'agent_rules: le bloc Rapport final se lit (13 lignes de champs au moins)' "lignes=$($blockLines.Count)"
Check (@($blockLines | Where-Object { $_ -match '^DIAGNOSTICS_AS:' }).Count -eq 1) 'agent_rules: le bloc Rapport final porte UNE ligne DIAGNOSTICS_AS:' "bloc=$($blockLines.Count) lignes"
$brief = Get-Content -LiteralPath $Brief -Raw -Encoding UTF8
Check ($brief -match 'DIAGNOSTICS_AS: 0 erreur') 'brief_commun: la consigne DIAGNOSTICS_AS: 0 erreur existe (le champ de agent_rules.md la reprend)'
# Garde : un rapport fait des lignes du bloc SAUF DIAGNOSTICS_AS reste fini (13/13) pour batch_report.ps1.
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('agentrulesfields-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Tmp -Force | Out-Null
$enc = New-Object Text.UTF8Encoding $false
$old = @($blockLines | Where-Object { $_ -notmatch '^DIAGNOSTICS_AS:' })
[IO.File]::WriteAllText((Join-Path $Tmp 'AGX-1.md'), (($old -join "`r`n") + "`r`n"), $enc)
$out = (@(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agents 'AGX-1' -ReportDir $Tmp) -join "`n")
Check ($out -match 'AGX-1 13/13' -and $out -match '^BILAN LOT 1/1 finis') 'batch_report: un rapport sans DIAGNOSTICS_AS reste fini (13/13)' $out
Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
Write-Output ('agent_rules_fields_test : ' + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
exit $(if ($Fails -eq 0) { 0 } else { 1 })
