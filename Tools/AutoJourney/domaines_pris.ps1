# domaines_pris.ps1 (AXE 4, TOOLS-1128) : releve des domaines et fichiers pris, lu par launch_agent.ps1 avant d'ecrire l'enonce.
# Releve : <copie principale>\Docs\Domaines_pris.md, un tableau `| Domaine | Agent | Fichiers | Depuis |` tenu par un agent de docs.
# Usage (dot-source) : . domaines_pris.ps1 ; Get-DomainConflict -TableLines (Get-Content <releve>) -Domain 'HOLHunt, Script\AI' -Agent 'ALPHA-1'
# Fonction pure : renvoie une chaine `<AGENT> (<domaine>)` par ligne du releve tenue par UN AUTRE agent dont le domaine ou les fichiers
# recoupent -Domain (liste separee par , ou ;) : meme mot (casse ignoree) ou meme chemin / dossier parent. Aucun recoupement : rien.
function Get-DomainConflict {
  param([string[]]$TableLines = @(), [string]$Domain = '', [string]$Agent = '')
  $norm = { param([string]$s) @(($s -split '[,;]') | ForEach-Object { $_.Trim().ToLower().Replace('/', '\').TrimEnd('\') } | Where-Object { $_ }) }
  $mine = & $norm $Domain
  if (-not $mine.Count) { return @() }
  $found = New-Object System.Collections.Generic.List[string]
  foreach ($line in $TableLines) {
    if (-not $line -or $line.Trim() -notmatch '^\|') { continue }
    $cells = @($line.Trim().Trim('|') -split '\|' | ForEach-Object { $_.Trim() })
    if ($cells.Count -lt 3) { continue }
    if ($cells[0] -match '^(domaine|:?-+:?)$') { continue }
    if ($Agent -and $cells[1] -ieq $Agent) { continue }
    $theirs = & $norm ($cells[0] + ',' + $cells[2])
    $hit = $false
    foreach ($a in $mine) {
      foreach ($b in $theirs) {
        if ($a -eq $b -or $a.StartsWith($b + '\') -or $b.StartsWith($a + '\')) { $hit = $true }
      }
    }
    if ($hit) { $label = '{0} ({1})' -f $cells[1], $cells[0]; if (-not $found.Contains($label)) { $found.Add($label) } }
  }
  return @($found)
}
