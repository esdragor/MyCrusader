"""The stealth dither of the unit materials (D887 A): Masked, the opacity mask = dither of the stealth opacity (custom data 4).

The processor writes the stealth opacity of each unit into custom data 4 (HOLUnitOpacity.h; 1 = opaque, 0.5 = in a stealth zone).
make_material of make_skinned_mannequin.py and make_peasant_mesh.py, and make_stealth_unit_materials.py, all call make_masked, so
that rebuilding a material never drops the fade (ARWEN-1428: they used to leave it Opaque). One source of the node graph.
Masked, not translucent: the units stay in the opaque instanced pass (no sorting, no extra overdraw of 2000 units).
"""
import unreal

OPACITY_INDEX = 4  # FInstanceCustomData float 4 (HOLUnitOpacity.h)

# 1 when the pixel stays, 0 when it is dropped; the noise is in [0, 1), so an opacity of 1 keeps every pixel.
# SvPosition, not SVPosition: the member of FMaterialPixelParameters is case-sensitive (ELROND-1125, SVPosition failed to compile).
DITHER_CODE = """float2 Pixel = floor(Parameters.SvPosition.xy);
float Noise = frac(52.9829189 * frac(dot(Pixel, float2(0.06711056, 0.00583715))));
return Opacity > Noise ? 1.0 : 0.0;"""


def remove_dither(material):
    """Delete any previous StealthDither node and the nodes feeding it, so a rerun leaves one dither (no stale code kept)."""
    lib = unreal.MaterialEditingLibrary
    for expression in list(lib.get_material_expressions(material)):
        if expression is None or expression.get_class().get_name() != "MaterialExpressionCustom":
            continue
        if expression.get_editor_property("description") != "StealthDither":
            continue
        for source in lib.get_inputs_for_material_expression(material, expression):
            if source is not None:
                lib.delete_material_expression(material, source)
        lib.delete_material_expression(material, expression)


def make_masked(material):
    """Blend mode Masked and an opacity mask = interleaved-gradient noise against the stealth opacity. The caller recompiles."""
    lib = unreal.MaterialEditingLibrary
    material.set_editor_property("blend_mode", unreal.BlendMode.BLEND_MASKED)
    remove_dither(material)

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
        raise RuntimeError("Could not connect the opacity to the dither of " + material.get_name())
    if not lib.connect_material_property(dither, "", unreal.MaterialProperty.MP_OPACITY_MASK):
        raise RuntimeError("Could not connect the dither to the opacity mask of " + material.get_name())