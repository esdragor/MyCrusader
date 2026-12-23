"""ARWEN-1440i (RECETTE-1300 bug prio:4, D1104): the PROVISIONAL icon of the Dawn's Field Chapel (FieldChapel, V cell of the Peasant's grid).

The Field Chapel has no mesh (an engine shape, Placeholders.txt), so the icon booth (hol.Art.Icon, import_art_icons.py) has nothing to shoot:
its art asset /Game/Art/Buildings/FieldChapel/DA_Art_FieldChapel BORROWS the Chapel's icon (/Game/UI/Icons/Buildings/T_Building_Chapel), the
same scheme as the 8 units with a borrowed icon (Placeholders.txt). The grid reads it through UHOLArtVisualRegistry::GetArtIconPath
(UHOLGameScreen::GetGridCommandIconPath); checked by HeroesOfLiberty.UI.GridCell.ProvisionalIcons. Idempotent. Run once, hidden, build queue empty:
  UnrealEditor-Cmd.exe <project> -run=pythonscript -script=<this file> -unattended -nullrhi -nosplash -nosound -Multiprocess
"""
import unreal

TARGET = "/Game/Art/Buildings/FieldChapel/DA_Art_FieldChapel"
LENDER = "/Game/UI/Icons/Buildings/T_Building_Chapel"


def main():
    asset = unreal.load_asset(TARGET)
    if asset is None or not isinstance(asset, unreal.HOLArtVisual):
        raise RuntimeError(TARGET + " is not a HOLArtVisual")
    texture = unreal.load_asset(LENDER)
    if not isinstance(texture, unreal.Texture2D):
        raise RuntimeError(LENDER + " is not a texture")
    asset.set_editor_property("icon", texture)
    if not unreal.EditorAssetLibrary.save_loaded_asset(asset, False):
        raise RuntimeError("Could not save " + TARGET)
    unreal.log("make_fieldchapel_icon: %s.Icon = %s (borrowed, saved)" % (TARGET, LENDER))


main()
