# D869b : le scenario deploy.txt doit prendre deploy_deploying / deploy_packing PENDANT le montage / demontage, avec au moins UN diese
# dans la barre (la barre de la case D a 8 crans : Filled = permille * 8 / 1000), quel que soit le debit d'images (fenetre cachee
# ~150 images/s, fenetre visible ~60, machine chargee ~30). Un `frames N` entre la touche D et la capture donne un temps qui suit le
# debit d'images : il est mesure ici entre 150 et 30 images/s ; un `wait X` est exact (temps du jeu).
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\Scenarios\deploy_timing_test.ps1 [-Root <worktree>] ; code 0 = vert.
param([string] $Root = (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent))

$Scenario = Join-Path $Root "Tools\Scenarios\deploy.txt"
$Lines = @(Get-Content $Scenario)

function Get-ProposedMs([string]$Name, [int]$Fallback) {
    $Hit = Get-ChildItem (Join-Path $Root "Source\HeroesOfLiberty\Siege") -Filter "HOLDeployRules.*" |
        Select-String -Pattern ("{0}\D{{1,12}}(\d+)" -f $Name) | Select-Object -First 1
    if ($Hit) { return [int]$Hit.Matches[0].Groups[1].Value }
    return $Fallback
}

$DeployMs = Get-ProposedMs "ProposedDeployMs" 1500
$PackMs = Get-ProposedMs "ProposedPackMs" 1000
$Fail = 0
$HudLagS = 0.25

# ARWEN-1720 : deploy_arrive_mounting et deploy_attack_mounting suivent un ordre (journal), pas la touche D : le `wait` juste avant leur
# HUD.Report doit depasser le retard du HUD (sinon D=Mounting0 : barre vide) et rester sous la duree du montage.
function Test-WaitBeforeReport([string]$Capture, [int]$DurationMs) {
    $Index = [array]::IndexOf($Lines, ($Lines | Where-Object { $_ -match ("^capture\s+{0}\s*$" -f $Capture) } | Select-Object -First 1))
    if ($Index -lt 0) { Write-Host "FAIL $Capture : capture absente de deploy.txt"; return 1 }
    $Report = -1
    for ($i = $Index; $i -ge 0; $i--) { if ($Lines[$i] -match '^hol\.HUD\.Report') { $Report = $i; break } }
    $WaitS = 0.0
    if ($Report -gt 0 -and $Lines[$Report - 1] -match '^wait\s+([\d.]+)') { $WaitS = [double]$Matches[1] }
    $Duration = $DurationMs / 1000.0
    $Ok = ($WaitS - $HudLagS -gt 0.1) -and ($WaitS -lt $Duration)
    Write-Host ("{0} {1} : wait {2:N2} s avant le HUD.Report (retard du HUD {3:N2} s, duree {4:N2} s)" -f $(if ($Ok) { "PASS" } else { "FAIL" }), $Capture, $WaitS, $HudLagS, $Duration)
    if ($Ok) { return 0 } else { return 1 }
}

function Test-Capture([string]$Capture, [int]$DurationMs) {
    $Index = [array]::IndexOf($Lines, ($Lines | Where-Object { $_ -match ("^capture\s+{0}\s*$" -f $Capture) } | Select-Object -First 1))
    if ($Index -lt 0) { Write-Host "FAIL $Capture : capture absente de deploy.txt"; return 1 }
    $Key = -1
    for ($i = $Index; $i -ge 0; $i--) { if ($Lines[$i] -match '^hol\.UI\.Key\s+D\b') { $Key = $i; break } }
    if ($Key -lt 0) { Write-Host "FAIL $Capture : pas de touche D avant la capture"; return 1 }
    $MinS = 0.0; $MaxS = 0.0
    for ($i = $Key + 1; $i -lt $Index; $i++) {
        if ($Lines[$i] -match '^wait\s+([\d.]+)') { $MinS += [double]$Matches[1]; $MaxS += [double]$Matches[1] }
        elseif ($Lines[$i] -match '^frames\s+(\d+)') { $MinS += [int]$Matches[1] / 150.0; $MaxS += [int]$Matches[1] / 30.0 }
    }
    $Duration = $DurationMs / 1000.0
    # ARWEN-1720 : le HUD ne voit la phase qu'apres ~0,25 s (mesure 17:33 : ordre a 0 ms, D=Deploy a 22 ms, Mounting0 a 139 et 248 ms,
    # Mounting1 a 398 ms ; un engin de 1,5 s est a 2 dieses a 398 ms en theorie) : la barre ne se remplit qu'apres ce retard.
    $HashesLow = [Math]::Floor([Math]::Min(1000, [Math]::Max(0.0, $MinS - $HudLagS) / $Duration * 1000) * 8 / 1000)
    $Ok = ($HashesLow -ge 1) -and ($MaxS -lt $Duration)
    Write-Host ("{0} {1} : entre {2:N2} s et {3:N2} s apres la touche D (duree {4:N2} s), au moins {5} diese(s) a coup sur" -f $(if ($Ok) { "PASS" } else { "FAIL" }), $Capture, $MinS, $MaxS, $Duration, $HashesLow)
    if ($Ok) { return 0 } else { return 1 }
}

# ELROND-1121a (ETAPE0-1121) : deploy_move_unmounting suit un clic droit au sol (pas la touche D) ; `frames 20` y donnait 125 ms
# (la case disait encore Demonter). Il faut un `wait >= 0.3` (temps du jeu, exact) apres l'ordre et rester sous la duree du demontage.
function Test-OrderCapture([string]$Capture, [double]$MinWaitS, [int]$DurationMs) {
    $Index = [array]::IndexOf($Lines, ($Lines | Where-Object { $_ -match ("^capture\s+{0}\s*$" -f $Capture) } | Select-Object -First 1))
    if ($Index -lt 0) { Write-Host "FAIL $Capture : capture absente de deploy.txt"; return 1 }
    $Order = -1
    for ($i = $Index; $i -ge 0; $i--) { if ($Lines[$i] -match '^waitlog\s+Order: 1 units to \(') { $Order = $i; break } }
    if ($Order -lt 0) { Write-Host "FAIL $Capture : pas d'ordre de deplacement avant la capture"; return 1 }
    $WaitS = 0.0; $FramesMax = 0.0
    for ($i = $Order + 1; $i -lt $Index; $i++) {
        if ($Lines[$i] -match '^wait\s+([\d.]+)') { $WaitS += [double]$Matches[1] }
        elseif ($Lines[$i] -match '^frames\s+(\d+)') { $FramesMax += [int]$Matches[1] / 30.0 }
    }
    $Ok = ($WaitS -ge $MinWaitS) -and (($WaitS + $FramesMax) -lt ($DurationMs / 1000.0))
    Write-Host ("{0} {1} : {2:N2} s d'attente exacte apres l'ordre (min {3:N2} s), au plus {4:N2} s en tout (duree {5:N2} s)" -f $(if ($Ok) { "PASS" } else { "FAIL" }), $Capture, $WaitS, $MinWaitS, ($WaitS + $FramesMax), ($DurationMs / 1000.0))
    if ($Ok) { return 0 } else { return 1 }
}

# ELROND-V5-1515 (E-deploy, prio:175) : la camera du scenario est un VRAI geste (defilement de bord : hol.Camera.TestCursor puis wait, comme
# un joueur qui pousse le curseur au bord), plus hol.Camera.FocusNear. On REJOUE les defilements du texte (vitesse mesuree 2026-12-19 15:18 :
# ~4080 cm/s a la hauteur 3500, un seul axe a la fois ; haut = X+, bas = X-, droite = Y+, gauche = Y-) depuis le centre principal (0,0) et on
# exige que la vue soit la bonne a chaque clic de souris (le Mangonneau est en 3000 1500 sur la crete 3000 0 +-1050, la Maison en 5300 0 et 3000 -6500).
function Test-RealCamera() {
    $Speed = 4080.0; $Tol = 350.0
    $Fails = 0
    $Focus = @($Lines | Where-Object { $_ -match '^hol\.Camera\.FocusNear' })
    $X = 0.0; $Y = 0.0; $Cx = 0.5; $Cy = 0.5
    $Views = @()
    foreach ($Line in $Lines) {
        if ($Line -match '^hol\.Camera\.TestCursor\s+([\d.]+)\s+([\d.]+)\s*$') { $Cx = [double]$Matches[1]; $Cy = [double]$Matches[2] }
        elseif ($Line -match '^hol\.Camera\.TestCursor\s+(off|\"\")') { $Cx = 0.5; $Cy = 0.5 }
        elseif ($Line -match '^wait\s+([\d.]+)') {
            $S = [double]$Matches[1]
            if ($Cy -le 0.05) { $X += $Speed * $S } elseif ($Cy -ge 0.95) { $X -= $Speed * $S }
            if ($Cx -ge 0.95) { $Y += $Speed * $S } elseif ($Cx -le 0.05) { $Y -= $Speed * $S }
        }
        elseif ($Line -match '^hol\.(Mouse\.(Click|Drag)|Select\.LeftClickGround)\s+') { $Views += ,@($X, $Y, $Line) }
    }
    # Vue attendue a chaque clic de souris (dans l'ordre du scenario) : (X, Y) du repere du centre principal, comme l'ancien FocusNear.
    $Want = @(@(3000,1500), @(4200,0), @(3000,1500), @(4200,0), @(3000,-3700), @(3000,-3700))
    $Names = @("selection du Mangonneau", "PV de la Maison", "re-selection", "PV de la Maison touchee", "glisser de boite", "PV de la 2e Maison")
    $Wanted = @($Views | Where-Object { $_[2] -match 'hol\.(Mouse\.(Click|Drag)|Select\.LeftClickGround)' })
    $Seq = @()
    foreach ($V in $Wanted) { $Seq += ,$V }
    if ($Seq.Count -lt 6) { Write-Host ("FAIL camera reelle : {0} geste(s) de souris, 6 attendus" -f $Seq.Count); $Fails++ }
    for ($i = 0; $i -lt [Math]::Min($Seq.Count, $Want.Count); $i++) {
        $Dx = $Seq[$i][0] - $Want[$i][0]; $Dy = $Seq[$i][1] - $Want[$i][1]
        $Ok = ([Math]::Abs($Dx) -le $Tol) -and ([Math]::Abs($Dy) -le $Tol)
        Write-Host ("{0} camera reelle, {1} : vue ({2:N0}, {3:N0}) pour ({4}, {5}) attendue ({6})" -f $(if ($Ok) { "PASS" } else { "FAIL" }), $Names[$i], $Seq[$i][0], $Seq[$i][1], $Want[$i][0], $Want[$i][1], $Seq[$i][2])
        if (-not $Ok) { $Fails++ }
    }
    $Ok = ($Focus.Count -eq 0)
    Write-Host ("{0} camera reelle : {1} ligne(s) hol.Camera.FocusNear (0 attendue : defilement de bord)" -f $(if ($Ok) { "PASS" } else { "FAIL" }), $Focus.Count)
    if (-not $Ok) { $Fails++ }
    # ELROND-1915 : "off" est une chaine NON vide, donc bScriptedCursor reste vrai (HOLPlayerController.cpp:1034) et contourne l'option bEdgeScroll=False des outils de test :
    # le curseur reel pousse alors la camera (focus Y -2627 puis -2886 en 6 images, run charge 2026-12-19 19:29). Le curseur de script se VIDE par `hol.Camera.TestCursor ""`.
    $Off = @($Lines | Where-Object { $_ -match '^hol\.Camera\.TestCursor\s+off\s*$' })
    $Ok = ($Off.Count -eq 0)
    Write-Host ("{0} camera reelle : {1} ligne(s) hol.Camera.TestCursor off (0 attendue : le curseur de script se vide par TestCursor et une valeur vide)" -f $(if ($Ok) { "PASS" } else { "FAIL" }), $Off.Count)
    if (-not $Ok) { $Fails++ }
    # ELROND-2045 (prio:320, step 29 sous charge) : le defilement de bord dure `wait X` secondes de jeu mais avance par IMAGES entieres (pas = vitesse x DeltaSeconds) : sous charge
    # (16 boucles, 2026-12-19 19:41) la vue a l'instant du clic etait (-13119, 1729) pour (-13400, 1500) attendu, soit 281 x 229 cm de decalage : le clic au centre manque le Mangonneau
    # (selection par projection a l'ecran, HOLPlayerController::SelectAt) -> timeout `waitlog Selection: Mangonel`. Le clic de selection du Mangonneau vise donc son POINT AU SOL
    # (hol.Select.LeftClickGround : vrai clic par les gestionnaires d'entree, la ou ce point est dessine), pas le centre de l'ecran.
    $Blind = @(); $Prev = ''
    foreach ($L in $Lines) {
        if ($L -match '^waitlog\s+Selection: Mangonel' -and $Prev -match '^hol\.Mouse\.Click\s+0\.5\s+0\.5\s*$') { $Blind += $L }
        if ($L -notmatch '^\s*#' -and $L -notmatch '^hol\.Camera\.Report' -and $L -notmatch '^frames\s') { $Prev = $L }
    }
    $Ok = ($Blind.Count -eq 0)
    Write-Host ("{0} clic de selection du Mangonneau : {1} clic(s) au centre de l'ecran (0 attendu : hol.Select.LeftClickGround sur son point au sol, la vue depend du debit d'images)" -f $(if ($Ok) { "PASS" } else { "FAIL" }), $Blind.Count)
    if (-not $Ok) { $Fails++ }
    if ($Fails -eq 0) { return 0 } else { return 1 }
}
# ELROND-2150 (prio:175, E-deploy, mise en place par triche) : toute la triche (hol.Units.Spawn, hol.Cheat.SpawnBuilding) est UN seul bloc de mise en place,
# AVANT le premier geste (hol.Select.* / hol.Mouse.* / hol.UI.Key / hol.Select.RightClickGround) : apres lui, le scenario ne fait plus que des gestes
# reels (une Maison posee par triche au milieu du defilement de camera de l'etape 11 melangeait triche et geste).
function Test-SetupBlock() {
    $FirstGesture = -1; $Late = @()
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        $L = $Lines[$i]
        if ($L -match '^\s*#') { continue }
        if ($FirstGesture -lt 0 -and $L -match '^hol\.(Select\.(LeftClickGround|RightClickGround|ClickUnit)|Mouse\.(Click|Drag)|UI\.Key)\b') { $FirstGesture = $i; continue }
        if ($FirstGesture -ge 0 -and $L -match '^hol\.(Units\.Spawn|Cheat\.SpawnBuilding)\b') { $Late += ("l.{0} {1}" -f ($i + 1), $L) }
    }
    $Ok = ($FirstGesture -ge 0) -and ($Late.Count -eq 0)
    Write-Host ("{0} mise en place par triche : premier geste l.{1}, {2} ligne(s) de triche apres lui (0 attendue){3}" -f $(if ($Ok) { "PASS" } else { "FAIL" }), ($FirstGesture + 1), $Late.Count, $(if ($Late.Count) { " : " + ($Late -join " | ") } else { "" }))
    if ($Ok) { return 0 } else { return 1 }
}
$Fail += Test-Capture "deploy_deploying" $DeployMs
$Fail += Test-Capture "deploy_packing" $PackMs
$Fail += Test-SetupBlock
$Fail += Test-WaitBeforeReport "deploy_arrive_mounting" $DeployMs
$Fail += Test-WaitBeforeReport "deploy_attack_mounting" $DeployMs
$Fail += Test-OrderCapture "deploy_move_unmounting" 0.3 $PackMs
$Fail += Test-RealCamera
if ($Fail -gt 0) { Write-Host "deploy_timing_test : FAIL ($Fail)"; exit 1 }
Write-Host "deploy_timing_test : PASS"
exit 0
