# PublishCheck.ps1 (CELEBORN-1801, prio:2) : a dot-sourcer (sync_worktrees.ps1, session_gate.ps1 -Phase Launch).
# Une publication (Tools\Package\publish.ps1, qui lance RunUAT BuildCookRun) en cours sur la copie principale n'etait vue ni par ETAPE0
# ni par sync_worktrees.ps1 : la principale l'a vue a la main le 2026-12-19. Cet outil la DETECTE, il n'arrete JAMAIS rien.
# Get-PublishInProgress [-FakeFile <fichier>] : une chaine par processus de publication ("PID n (nom) : publish.ps1" ou "... : BuildCookRun"),
# tableau vide si aucune. Un processus compte seulement s'il EXECUTE la publication :
#  - publish.ps1 : powershell / pwsh lance avec -File <...>\publish.ps1 ;
#  - BuildCookRun : cmd / dotnet / AutomationTool / UnrealEditor... dont la ligne de commande a BuildCookRun en argument (RunUAT.bat BuildCookRun
#    ou -run=BuildCookRun). Une recherche qui ne fait que CITER ces mots (rg, Select-String, powershell -Command ...) n'en est pas une.
# -FakeFile (test) : une ligne de commande par ligne du fichier, a la place des vrais processus ; fichier absent ou vide = aucune publication.

function Get-PublishInProgress([string]$FakeFile = '') {
    $procs = @()
    if ($FakeFile) {
        if (Test-Path -LiteralPath $FakeFile) {
            $i = 0
            foreach ($ln in @(Get-Content -LiteralPath $FakeFile)) {
                if ($ln -and $ln.Trim()) {
                    $i++
                    $nm = if ($ln.Trim() -match '^"?(?:[^\s"]*[\\/])?([^\s"\\/]+?)(?:\.exe)?"?(\s|$)') { $Matches[1] } else { 'fake' }
                    $procs += [pscustomobject]@{ ProcessId = 900000 + $i; Name = $nm; CommandLine = $ln }
                }
            }
        }
    }
    else {
        $procs = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -and $_.ProcessId -ne $PID })
    }
    $found = @()
    foreach ($p in $procs) {
        $c = [string]$p.CommandLine
        $n = ([string]$p.Name) -replace '\.exe$', ''
        if ($c -match '(?i)sync_worktrees|session_gate|publish_check_test') { continue }   # nos propres outils et leur test ne sont pas une publication
        $kind = ''
        if ($n -match '(?i)^(powershell|pwsh)$' -and $c -match '(?i)\s-File\s+"?[^\s"]*[\\/]publish\.ps1"?(\s|$)') { $kind = 'publish.ps1' }
        elseif ($n -match '(?i)^(cmd|dotnet|AutomationTool|RunUAT|UnrealEditor|UnrealEditor-Cmd)$' -and $c -match '(?i)(^|[\s"])(-run=)?BuildCookRun(["\s]|$)') { $kind = 'BuildCookRun' }
        if ($kind) { $found += ("PID {0} ({1}) : {2}" -f $p.ProcessId, $n, $kind) }
    }
    return $found
}
