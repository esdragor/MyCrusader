# ARWEN-1440i (RECETTE-1300 bug prio:4 point 3, decision of the user 2026-12-23: generated 2D icons, PROVISIONAL until the real art): the building icons of the grid
# looked all alike (icon booth shots of the engine shapes). The 17 icons the user validated are now 2D images, sources ArtSource\Icons\Buildings\<Name>.png (LFS), cropped
# T_Building_<Name>.png in Tools\Editor\Data\Icons\Buildings made by Tools\Editor\make_building_icons.py, and imported over /Game/UI/Icons/Buildings/T_Building_<Name> (same paths: DA_Art and
# UHOLGameScreen::GetGridCommandIconPath unchanged). Checks, without the editor:
#   - each cropped PNG exists, is square, 256 x 256 (the size of the icon booth's T_Building_*);
#   - each texture asset was imported from THAT file: its import data names Tools/Editor/Data/Icons/Buildings/T_Building_<Name>.png with the PNG's MD5;
#   - LumberCamp and TowerWood (to be redone) keep their icon booth shot (imported from Saved/ArtIcons).
# Exit code 0 = green, 1 = red.
param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path)
$ErrorActionPreference = 'Stop'
$Generated = @('ArcheryRange', 'Barracks', 'Chapel', 'Farm', 'Forge', 'House', 'MainCentre', 'Market', 'Mill', 'MiningCamp', 'Palisade', 'PalisadeGate',
    'Sanctuary', 'SecondaryCentre', 'SiegeWorkshop', 'Stable', 'StoneWall')
$BoothKept = @('LumberCamp', 'TowerWood')
$Size = 256
$fails = 0
function Fail([string]$Text) { Write-Output "FAIL $Text"; $script:fails++ }

function Get-ImportData([string]$Asset) {
    # The texture's AssetImportData (JSON written by the editor): RelativeFilename and FileMD5 of the file it was imported from.
    $text = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($Asset))
    if ($text -match '"RelativeFilename" : "([^"]+)", "Timestamp" : "\d+", "FileMD5" : "([0-9a-f]{32})"') { return @{ File = $Matches[1]; Md5 = $Matches[2] } }
    return $null
}

foreach ($Name in $Generated) {
    $Png = Join-Path $Root "Tools\Editor\Data\Icons\Buildings\T_Building_$Name.png"
    $Asset = Join-Path $Root "Content\UI\Icons\Buildings\T_Building_$Name.uasset"
    if (-not (Test-Path -LiteralPath $Png)) { Fail "$Name : no cropped PNG $Png"; continue }
    $Bytes = [IO.File]::ReadAllBytes($Png)
    # PNG header: width and height, big endian, at bytes 16 and 20.
    $Width = ([int]$Bytes[16] -shl 24) -bor ([int]$Bytes[17] -shl 16) -bor ([int]$Bytes[18] -shl 8) -bor [int]$Bytes[19]
    $Height = ([int]$Bytes[20] -shl 24) -bor ([int]$Bytes[21] -shl 16) -bor ([int]$Bytes[22] -shl 8) -bor [int]$Bytes[23]
    if ($Width -ne $Size -or $Height -ne $Size) { Fail "$Name : PNG is $Width x $Height, want $Size x $Size" } else { Write-Output "ok $Name PNG $Width x $Height" }
    $Md5 = (Get-FileHash -LiteralPath $Png -Algorithm MD5).Hash.ToLowerInvariant()
    $Import = Get-ImportData $Asset
    if (-not $Import) { Fail "$Name : no import data in $Asset"; continue }
    if ($Import.File -notlike "*Tools/Editor/Data/Icons/Buildings/T_Building_$Name.png") { Fail "$Name : texture imported from '$($Import.File)', not from Tools/Editor/Data/Icons/Buildings" }
    elseif ($Import.Md5 -ne $Md5) { Fail "$Name : texture imported from another version of the PNG (MD5 $($Import.Md5), PNG $Md5)" }
    else { Write-Output "ok $Name texture imported from its 2D icon" }
}
foreach ($Name in $BoothKept) {
    $Import = Get-ImportData (Join-Path $Root "Content\UI\Icons\Buildings\T_Building_$Name.uasset")
    if (-not $Import -or $Import.File -notlike '*Saved/ArtIcons/*') { Fail "$Name : should keep its icon booth shot (got '$($Import.File)')" } else { Write-Output "ok $Name keeps its icon booth shot" }
}
if ($fails) { Write-Output "building_icons_test : FAIL ($fails)"; exit 1 }
Write-Output "building_icons_test : PASS"
exit 0
