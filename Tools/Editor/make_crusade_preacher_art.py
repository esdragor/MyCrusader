"""SAURON-1128f: the art asset of the Templars' Crusade Preacher (D135), PROVISIONAL (Tools/Data/ArtVisuals.csv, Status Provisoire).

The Crusade Preacher is a copy of the Monk in Tools/Data/UnitTypes.csv (no healing), so its first art is the Monk's:
/Game/Art/Units/CrusadePreacher/DA_Art_CrusadePreacher is a duplicate of /Game/Art/Units/Monk/DA_Art_Monk whose TypeName is
CrusadePreacher (HeroesOfLiberty.Art.Visual.MigrationKeepsEveryType wants one asset per unit type, dressing its own type, for every
faction). Idempotent: an asset already there is only checked. Run once, hidden, build queue empty:
  UnrealEditor-Cmd.exe <project> -run=pythonscript -script=<this file> -unattended -nullrhi -nosplash -nosound -Multiprocess
"""
import unreal

SOURCE = "/Game/Art/Units/Monk/DA_Art_Monk"
TARGET = "/Game/Art/Units/CrusadePreacher/DA_Art_CrusadePreacher"
TYPE_NAME = "CrusadePreacher"


def main():
    if not unreal.EditorAssetLibrary.does_asset_exist(TARGET):
        if not unreal.EditorAssetLibrary.does_asset_exist(SOURCE):
            raise RuntimeError(SOURCE + " is missing")
        if unreal.EditorAssetLibrary.duplicate_asset(SOURCE, TARGET) is None:
            raise RuntimeError("Could not duplicate " + SOURCE + " to " + TARGET)
    asset = unreal.load_asset(TARGET)
    if asset is None or not isinstance(asset, unreal.HOLArtVisual):
        raise RuntimeError(TARGET + " is not a HOLArtVisual")
    asset.set_editor_property("type_name", unreal.Name(TYPE_NAME))
    asset.set_editor_property("status", unreal.HOLArtStatus.PLACEHOLDER)
    if not unreal.EditorAssetLibrary.save_loaded_asset(asset, False):
        raise RuntimeError("Could not save " + TARGET)
    unreal.log("make_crusade_preacher_art: %s dresses %s (saved)" % (TARGET, TYPE_NAME))


main()
