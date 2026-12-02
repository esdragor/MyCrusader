"""FARAMIR-1110 (D1011, PREP-2316 3): the art asset of the Dawn's Luminous Monk (LuminousMonk), PROVISIONAL (Tools/Data/ArtVisuals.csv, Status Provisoire).

The Luminous Monk is a copy of the common Monk (Tools/Data/UnitTypes.csv), so its first art is the Monk's:
/Game/Art/Units/LuminousMonk/DA_Art_LuminousMonk is a duplicate of /Game/Art/Units/Monk/DA_Art_Monk whose TypeName is LuminousMonk
(HeroesOfLiberty.Art.Visual.MigrationKeepsEveryType wants one asset per unit type, dressing its own type, and a frozen reference
in HOLArtMigrationFrozen.inl). Idempotent: an asset already there is only checked. Run once, hidden, build queue empty:
  UnrealEditor-Cmd.exe <project> -run=pythonscript -script=<this file> -unattended -nullrhi -nosplash -nosound -Multiprocess
"""
import unreal

SOURCE = "/Game/Art/Units/Monk/DA_Art_Monk"
TARGET = "/Game/Art/Units/LuminousMonk/DA_Art_LuminousMonk"
TYPE_NAME = "LuminousMonk"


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
    unreal.log("make_luminousmonk_art: %s dresses %s (saved)" % (TARGET, TYPE_NAME))


main()
