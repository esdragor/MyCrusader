"""Makes /Game/Maps/Tutorial_Small, the one file of the scripted tutorial's map (D1066 C, prio:311 lot 2 of Docs/GDD/Systemes/15_Interface/Tutoriel.md):
Plain's recipe (maps/plain.py: the two bases, their resources, the trees) at a smaller side than the Small size, two places facing each other so
that the AI's wave of the combat chapter has a short walk. OUTSIDE the table of maps (Tools/Data/Maps.csv): never listed by the New game screen,
the lobbies or the manager; the tutorial's configuration names /Game/Maps/Tutorial.Tutorial at the Small size, whose file is this one
(FHOLMapSizeRules::GetMapFile), and UHOLNewGameScreen::SetConfig keeps it (FHOLMapRules::GetTutorialAssetPath).
Run by Tools/make_tutorial_map.ps1 (full editor, quits when done):
  UnrealEditor.exe <project> -nosplash -unattended -Multiprocess -ExecCmds="py <this file>"
A file already there is never overwritten: delete Content/Maps/Tutorial_Small.umap first (the .ps1 does it)."""
import os
import sys

import unreal

try:
    EDITOR_TOOLS = os.path.dirname(os.path.abspath(__file__))
except NameError:
    EDITOR_TOOLS = os.path.join(unreal.Paths.convert_relative_path_to_full(unreal.Paths.project_dir()), "Tools", "Editor")
sys.path.insert(0, EDITOR_TOOLS)

from maps import common, plain

# The side of the tutorial's map in tiles of the building grid (the Small size has 110): the two bases about 290 m apart.
TUTORIAL_SIDE_TILES = 96


def main():
    recipe = common.sized_recipe("Plain", "Small", 2, TUTORIAL_SIDE_TILES)
    recipe.map_path = "%s/Tutorial_Small" % common.MAPS_ROOT
    if os.path.exists(common.map_file(recipe)):
        raise RuntimeError("Already there, delete first: %s" % common.map_file(recipe))

    def done():
        unreal.SystemLibrary.quit_editor()

    try:
        common.make_map(recipe, plain, done)
    except Exception as error:
        unreal.log_error("Match map: %s" % error)
        unreal.SystemLibrary.quit_editor()


main()
