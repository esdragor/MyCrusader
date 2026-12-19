# Test de Tools\AutoJourney\PublishCheck.ps1 (CELEBORN-1801, prio:2) : une publication en cours (publish.ps1 / BuildCookRun) est SIGNALEE
# par sync_worktrees.ps1 (qui attend, sans rien arreter) et par session_gate.ps1 -Phase Launch (WARN, chemin ordinaire ET -Integration).
# Aucun vrai processus de publication : les lignes de commande sont fournies par -FakePublishFile (un fichier, une ligne = un processus).
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\Tests\publish_check_test.ps1 ; code de sortie = nombre d'assertions rouges.
$ErrorActionPreference = 'Continue'
$Tools = Split-Path $PSScriptRoot
$AJ = Join-Path $Tools 'AutoJourney'
$Sync = Join-Path $AJ 'sync_worktrees.ps1'
$Gate = Join-Path $AJ 'session_gate.ps1'
$Tmp = Join-Path $env:TEMP ('publish_check_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$Fake = Join-Path $Tmp 'fake_procs.txt'
$EmptyDocs = Join-Path $Tmp 'Docs'
$Fails = 0
function Check([bool]$Ok, [string]$What, [string]$Detail = '') {
    if ($Ok) { Write-Output "PASS $What" } else { $script:Fails++; Write-Output ("FAIL $What  " + $(if ($Detail.Length -gt 200) { $Detail.Substring(0, 200) } else { $Detail })) }
}
function Run-Sync([string[]]$Extra) {
    (& powershell -NoProfile -ExecutionPolicy Bypass -File $Sync -Docs $EmptyDocs -FakePublishFile $Fake @Extra 2>&1 | Out-String)
}
$pubLine = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Users\x\Documents\MyCrusader\Tools\Package\publish.ps1 -Notes n.txt'
$uatLine = 'cmd.exe /c C:\UE\UE_5.8_HOL\Engine\Build\BatchFiles\RunUAT.bat BuildCookRun -project=C:\p\HeroesOfLiberty.uproject -cook'
$noise1 = 'powershell.exe -NoProfile -Command Select-String -Pattern BuildCookRun,publish.ps1 -Path x.txt'
$noise2 = 'rg.exe publish.ps1 C:\Users\x\Documents\MyCrusader'

try {
    New-Item -ItemType Directory -Force $Tmp, $EmptyDocs | Out-Null
    . (Join-Path $AJ 'PublishCheck.ps1')

    # 1. le detecteur (liste de lignes de commande fournie)
    Set-Content $Fake $pubLine
    Check (@(Get-PublishInProgress $Fake).Count -eq 1) 'detecteur : publish.ps1 -File vu' ('vu ' + @(Get-PublishInProgress $Fake).Count)
    Set-Content $Fake $uatLine
    Check (@(Get-PublishInProgress $Fake).Count -eq 1) 'detecteur : RunUAT BuildCookRun vu' ('vu ' + @(Get-PublishInProgress $Fake).Count)
    Set-Content $Fake @($noise1, $noise2)
    Check (@(Get-PublishInProgress $Fake).Count -eq 0) 'detecteur : une recherche qui cite publish.ps1 / BuildCookRun n est pas une publication' ('vu ' + @(Get-PublishInProgress $Fake).Count)
    Set-Content $Fake ''
    Check (@(Get-PublishInProgress $Fake).Count -eq 0) 'detecteur : fichier vide = aucune publication'

    # 2. sync_worktrees.ps1 -DryRun : signale, ne bloque pas, n arrete rien
    Set-Content $Fake @($pubLine, $uatLine)
    $o = Run-Sync @('-DryRun')
    Check ($o -match 'PUBLICATION en cours') 'sync -DryRun : ligne PUBLICATION en cours' $o
    Check ($o -match 'Heure PowerShell') 'sync -DryRun : continue (DryRun n attend pas)' $o

    # 3. sync_worktrees.ps1 : attend la fin de la publication puis reprend
    Set-Content $Fake $pubLine
    $job = Start-Job -ScriptBlock { param($s, $d, $f) & powershell -NoProfile -ExecutionPolicy Bypass -File $s -Docs $d -FakePublishFile $f -PublishWaitSec 60 -PublishPollSec 1 2>&1 | Out-String } -ArgumentList $Sync, $EmptyDocs, $Fake
    Start-Sleep -Seconds 4
    Check ($job.State -eq 'Running') 'sync : attend tant que la publication tourne' ("etat " + $job.State)
    Remove-Item $Fake -Force
    $null = Wait-Job $job -Timeout 60
    $o = (Receive-Job $job) -join "`n"; Remove-Job $job -Force
    Check ($o -match 'PUBLICATION en cours' -and $o -match 'publication terminee' -and $o -match 'Heure PowerShell') 'sync : publication finie = sync reprise' $o

    # 4. sync_worktrees.ps1 : publication qui dure = REFUS code 5, aucun worktree touche
    Set-Content $Fake $pubLine
    $o = Run-Sync @('-PublishWaitSec', '3', '-PublishPollSec', '1')
    Check ($LASTEXITCODE -eq 5) 'sync : publication trop longue = code 5' ("code $LASTEXITCODE")
    Check ($o -match 'REFUS' -and $o -notmatch 'Heure PowerShell') 'sync : REFUS sans toucher de worktree' $o

    # 5. gate Launch : WARN publication sur le chemin ordinaire ET sur -Integration, avec -AgentName
    Set-Content $Fake $pubLine
    foreach ($case in @(@{ N = 'ordinaire'; A = @('-AgentName', 'CELEBORN-1801') }, @{ N = 'integration'; A = @('-Integration', '-AgentName', 'INTEG-1801') })) {
        $g = (& powershell -NoProfile -ExecutionPolicy Bypass -File $Gate -Phase Launch -End 23:59 -FakePublishFile $Fake @($case.A) 2>&1 | Out-String)
        Check ($g -match 'WARN\s+publication en cours') ("gate Launch ($($case.N)) : WARN publication en cours") $g
    }
    Set-Content $Fake ''
    $g = (& powershell -NoProfile -ExecutionPolicy Bypass -File $Gate -Phase Launch -End 23:59 -FakePublishFile $Fake -AgentName CELEBORN-1801 2>&1 | Out-String)
    Check ($g -notmatch 'publication en cours') 'gate Launch : sans publication, pas de ligne publication' $g
}
finally {
    Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
}
Write-Output ("publish_check_test : {0} assertion(s) rouge(s)" -f $Fails)
exit $Fails
