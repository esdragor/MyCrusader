"""D887 A (ARWEN-1530, prio:131): the three unit materials drop pixels by the stealth opacity, dithered.

The processor already writes the stealth opacity of each unit into custom data 4 (HOLUnitOpacity.h; 1 = opaque, 0.5 = in a stealth
zone), but M_UnitPlayerColor, M_UnitPlayerColorProps and M_UnitPlayerColorWeapons were BLEND_Opaque, so nothing showed on screen.
This script turns each one into BLEND_Masked and wires an opacity mask: interleaved-gradient noise on the screen pixel against the
opacity (a 0.5 unit loses about half of its pixels, a 1.0 unit none). Masked, not translucent: the units stay in the opaque
instanced pass (no sorting, no extra overdraw of 2000 units). Run it AFTER make_skinned_mannequin.py / make_peasant_mesh.py (they
delete every expression of their material and rebuild it Opaque); run twice, it leaves one unused node pair per material.

  UnrealEditor-Cmd.exe <project> -run=pythonscript -script="<this file>" -unattended -nullrhi -nosplash -nosound

Checked by Script/Fog/HOLStealthMaterial_Test.as (the blend mode of the real assets).
"""
import unreal

FOLDER = "/Game/Units/Materials/"
NAMES = ["M_UnitPlayerColor", "M_UnitPlayerColorProps", "M_UnitPlayerColorWeapons"]
OPACITY_INDEX = 4  # FInstanceCustomData float 4 (HOLUnitOpacity.h)

# 1 when the pixel stays, 0 when it is dropped; the noise is in [0, 1), so an opacity of 1 keeps every pixel.
DITHER_CODE = """float2 Pixel = floor(Parameters.SVPosition.xy);
float Noise = frac(52.9829189 * frac(dot(Pixel, float2(0.06711056, 0.00583715))));
return Opacity > Noise ? 1.0 : 0.0;"""

lib = unreal.MaterialEditingLibrary
assets = unreal.EditorAssetLibrary

for name in NAMES:
    path = FOLDER + name
    material = unreal.load_asset(path)
    if material is None:
        raise RuntimeError("Missing " + path)
    material.set_editor_property("blend_mode", unreal.BlendMode.BLEND_MASKED)

    opacity = lib.create_material_expression(material, unreal.MaterialExpressionPerInstanceCustomData, -1400, 900)
    opacity.set_editor_property("data_index", OPACITY_INDEX)
    opacity.set_editor_property("const_default_value", 1.0)

    dither = lib.create_material_expression(material, unreal.MaterialExpressionCustom, -1100, 900)
    dither.set_editor_property("description", "StealthDither")
    dither.set_editor_property("code", DITHER_CODE)
    dither.set_editor_property("output_type", unreal.CustomMaterialOutputType.CMOT_FLOAT1)
    custom_input = unreal.CustomInput()
    custom_input.set_editor_property("input_name", "Opacity")
    dither.set_editor_property("inputs", [custom_input])
    if not lib.connect_material_expressions(opacity, "", dither, "Opacity"):
        raise RuntimeError("Could not connect the opacity to the dither of " + name)
    if not lib.connect_material_property(dither, "", unreal.MaterialProperty.MP_OPACITY_MASK):
        raise RuntimeError("Could not connect the dither to the opacity mask of " + name)

    lib.recompile_material(material)
    assets.save_loaded_asset(material)
    unreal.log("make_stealth_unit_materials: %s Masked, opacity mask = dither(custom data %d)" % (name, OPACITY_INDEX))
