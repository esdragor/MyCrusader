"""D887 A (ARWEN-1530, prio:131): the three unit materials drop pixels by the stealth opacity, dithered.

The processor already writes the stealth opacity of each unit into custom data 4 (HOLUnitOpacity.h; 1 = opaque, 0.5 = in a stealth
zone), but M_UnitPlayerColor, M_UnitPlayerColorProps and M_UnitPlayerColorWeapons were BLEND_Opaque, so nothing showed on screen.
This script turns each one into BLEND_Masked and wires an opacity mask: interleaved-gradient noise on the screen pixel against the
opacity (a 0.5 unit loses about half of its pixels, a 1.0 unit none). Masked, not translucent: the units stay in the opaque
instanced pass (no sorting, no extra overdraw of 2000 units). Since ARWEN-1428 make_skinned_mannequin.py / make_peasant_mesh.py call the same stealth_dither.make_masked, so this script is only needed
for assets that were rebuilt before; make_masked removes the previous StealthDither pair first (ELROND-1125), so a rerun leaves
one dither per material (it was rerun to replace the SVPosition code, which did not compile, by SvPosition).

  UnrealEditor-Cmd.exe <project> -run=pythonscript -script="<this file>" -unattended -nullrhi -nosplash -nosound

Checked by Script/Fog/HOLStealthMaterial_Test.as (the blend mode of the real assets).
"""
import os
import sys

import unreal

TOOLS_DIR = os.path.join(unreal.Paths.convert_relative_path_to_full(unreal.Paths.project_dir()), "Tools", "Editor")
sys.dont_write_bytecode = True  # no __pycache__ in Tools/Editor
sys.path.insert(0, TOOLS_DIR)
import stealth_dither  # noqa: E402  (the node graph, shared with the two mesh scripts since ARWEN-1428)

FOLDER = "/Game/Units/Materials/"
NAMES = ["M_UnitPlayerColor", "M_UnitPlayerColorProps", "M_UnitPlayerColorWeapons"]

lib = unreal.MaterialEditingLibrary
assets = unreal.EditorAssetLibrary

for name in NAMES:
    path = FOLDER + name
    material = unreal.load_asset(path)
    if material is None:
        raise RuntimeError("Missing " + path)
    stealth_dither.make_masked(material)
    lib.recompile_material(material)
    assets.save_loaded_asset(material)
    unreal.log("make_stealth_unit_materials: %s Masked, opacity mask = dither(custom data %d)" % (name, stealth_dither.OPACITY_INDEX))
