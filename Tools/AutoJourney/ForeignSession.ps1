# ForeignSession.ps1 (L14-3, 2026-11-14) : a dot-sourcer (sync_worktrees.ps1, status.ps1).
# 2026-11-13 : une AUTRE session de l'utilisateur commitait dans le worktree Arwen (d751-root, "Faction choice", 19:11-19:17) ;
# sync_worktrees y a fusionne main et la recette a conclu a tort. Un worktree est "d'une autre session" quand il a un commit
# (hors fusion) de moins de $Hours heures absent de main, ET que son nom court (HeroesOfLiberty-<Nom> -> <Nom>) ou sa branche
# n'apparait dans aucune section '## Agents du <aujourd'hui ou hier>' d'Auto_Journey_Jour.md (hier : seance passee minuit).

# Texte des sections '## Agents du <date>' d'aujourd'hui et d'hier (vide si le fichier manque).
function Get-SessionAgentsText([string]$JourFile) {
    if (-not $JourFile -or -not (Test-Path -LiteralPath $JourFile)) { return '' }
    $dates = @((Get-Date).ToString('yyyy-MM-dd'), (Get-Date).AddDays(-1).ToString('yyyy-MM-dd'))
    $out = New-Object System.Text.StringBuilder
    $in = $false
    foreach ($l in (Get-Content -LiteralPath $JourFile -Encoding UTF8)) {
        if ($l -match '^## ') { $in = $false; foreach ($d in $dates) { if ($l -match ('^## Agents du ' + [regex]::Escape($d))) { $in = $true } } }
        if ($in) { [void]$out.AppendLine($l) }
    }
    $out.ToString()
}

# Renvoie $null si le worktree est de la seance (ou sans commit recent hors de main), sinon une phrase qui nomme le commit.
function Get-ForeignSessionNote([string]$Dir, [string]$JourFile, [double]$Hours = 2) {
    $since = [int64]([DateTimeOffset]::Now.AddHours(-$Hours).ToUnixTimeSeconds())
    $recent = @(git -C $Dir log --no-merges --format='%ct|%h|%s' 'main..HEAD' 2>$null | Where-Object { $_ -and [int64](($_ -split '\|')[0]) -ge $since })
    if ($recent.Count -eq 0) { return $null }
    $short = (Split-Path $Dir -Leaf) -replace '^HeroesOfLiberty-', ''
    $branch = (git -C $Dir rev-parse --abbrev-ref HEAD 2>$null)
    $agents = Get-SessionAgentsText $JourFile
    foreach ($n in @($short, $branch)) { if ($n -and $agents -match ('(?i)(^|[^A-Za-z0-9_])' + [regex]::Escape($n) + '($|[^A-Za-z0-9_])')) { return $null } }
    $p = $recent[0] -split '\|', 3
    $at = [DateTimeOffset]::FromUnixTimeSeconds([int64]$p[0]).LocalDateTime.ToString('HH:mm')
    return ("autre session ? {0} commit(s) de moins de {1} h hors de main (dernier {2} a {3} : {4}) et worktree absent des sections '## Agents du' d'aujourd'hui/hier ({5})" -f $recent.Count, $Hours, $p[1], $at, $p[2], $(if ($JourFile) { Split-Path $JourFile -Leaf } else { 'pas de fichier' }))
}
# L29-6 (2026-11-26, SAURON-1126m) : un worktree est « pris » quand la 1re ligne de son IN_USE.txt commence par OCCUPE (un agent y travaille),
# ou, avec $SkipReadyBranches (defaut ON : une ligne a changer, sync_worktrees.ps1), quand elle annonce une branche PRETE / PRETES
# (« libre : X fini ... BRANCHE PRETE pour integrate.ps1 » : la branche attend l'integration, y fusionner main la deplace sous elle).
# Cas vu : la sync de fin a fusionne main dans tests-bindings-1125s (Faramir) alors qu'elle l'avait sautee au debut.
# Renvoie $null (libre ou pas d'IN_USE.txt) ou une phrase « pris : <1re ligne> ».
function Get-InUseTakenNote([string]$Dir, [bool]$SkipReadyBranches = $true) {
    $f = Join-Path $Dir 'IN_USE.txt'
    if (-not (Test-Path -LiteralPath $f)) { return $null }
    $first = [string](@(Get-Content -LiteralPath $f -Encoding UTF8 -TotalCount 1)[0])
    $first = $first.Trim()
    if ($first -match '^OCCUPE\b') { return "pris : $first" }
    if ($SkipReadyBranches -and $first -match '(?i)\bPR.TES?\b') {
        # 2026-11-28 (FARAMIR-1128c) : « PRETE » est verifie par git, pas cru sur parole : la branche n'attend integrate.ps1 que si elle a
        # des commits (hors fusions) absents de main. ahead = 0 : tout son travail est deja dans main, rien a deplacer sous elle, on fusionne.
        # Si git ne repond pas (compte illisible), on saute comme avant (prudence).
        $aheadText = [string](@(git -C $Dir rev-list --count --no-merges 'main..HEAD' 2>$null)[0])
        if ($aheadText -match '^\d+$' -and [int]$aheadText -eq 0) { return $null }
        return "pris : $first"
    }
    return $null
}

# TOOLS-1100 (2026-12-15) : worktrees DECLARES etrangers a la seance (crees par une autre session de l'utilisateur, jamais a toucher).
# Fichier Docs\ForeignWorktrees.txt : une ligne = `<chemin absolu> | <raison> | <date>` ; '#' = commentaire. Lu par session_gate.ps1 (L28-8 : ne
# compte pas ces worktrees, WARN nomme), launch_agent.ps1 (refuse -Root etranger) et status.ps1 (ligne ETRANGER). Retirer la ligne quand l'autre session a fini.
function ConvertTo-WorktreeKey([string]$Path) { return (($Path -replace '/', '\').TrimEnd('\')).ToLowerInvariant() }
# Renvoie des objets { Path; Key; Reason; Date } (liste vide si le fichier manque).
function Get-ForeignWorktrees([string]$File) {
    $out = @()
    if (-not $File -or -not (Test-Path -LiteralPath $File)) { return $out }
    foreach ($l in (Get-Content -LiteralPath $File -Encoding UTF8)) {
        if (-not $l -or $l.Trim().StartsWith('#')) { continue }
        $p = @($l -split '\|' | ForEach-Object { $_.Trim() })
        if ($p.Count -lt 1 -or -not $p[0]) { continue }
        $out += [pscustomobject]@{ Path = $p[0]; Key = (ConvertTo-WorktreeKey $p[0]); Reason = $(if ($p.Count -ge 2) { $p[1] } else { '' }); Date = $(if ($p.Count -ge 3) { $p[2] } else { '' }) }
    }
    return $out
}
# Renvoie l'entree declaree pour ce chemin de worktree, ou $null.
function Get-ForeignWorktreeEntry([string]$File, [string]$Dir) {
    if (-not $Dir) { return $null }
    $k = ConvertTo-WorktreeKey $Dir
    return @(Get-ForeignWorktrees $File | Where-Object { $_.Key -eq $k } | Select-Object -First 1)[0]
}
