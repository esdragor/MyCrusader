"""make_skinned_mannequin.py and make_peasant_mesh.py keep the three unit materials Masked with the stealth dither (ARWEN-1428).

D887 A (e349c28ed, make_stealth_unit_materials.py) turned M_UnitPlayerColor, M_UnitPlayerColorProps and
M_UnitPlayerColorWeapons into BLEND_Masked with an opacity mask = dither(custom data 4). Both mesh scripts rebuild their material
(delete_all_material_expressions on an existing asset, a fresh Opaque asset otherwise), which undid it: regenerating the
mannequin or the peasant left the units opaque to the stealth zones again (ARWEN-1357 trap).
This test runs the real make_material of each script (--material-only, and the soldiers' fold=False variant) against a fake
`unreal` module that records the blend mode and the node graph, in two cases: the asset already exists (as in main: Masked, mask
wired) and the asset is new (Opaque). The effect asserted per material: blend mode Masked, and the opacity mask reached through
a Custom node from the PerInstanceCustomData node of data index 4.
Since ELROND-1125 (bug D887 A, found by INTEG-200 on 2026-12-16): the Custom code must read Parameters.SvPosition (the HLSL member
of FMaterialPixelParameters); SVPosition does not compile (MaterialTemplate.ush "no member named 'SVPosition'"), the game froze
53 to 95 s compiling the shaders and the net clients timed out. Checked three ways: the DITHER_CODE constant of stealth_dither.py,
the code really stored in the three .uasset of Content/Units/Materials (bytes of the package), and make_stealth_unit_materials.py
run on the assets of main, which must leave ONE dither per material (the stale SVPosition node removed, not left beside the new one).
Runs WITHOUT the editor:
  python -I Tools/Tests/stealth_materials_regen_test.py      (exit 0 = PASS)
"""
import ast
import os
import runpy
import sys
import types
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))

PROJECT = os.path.normpath(os.path.join(HERE, "..", ".."))
EDITOR = os.path.join(PROJECT, "Tools", "Editor")
FOLDER = "/Game/Units/Materials/"
OPACITY_INDEX = 4


class Enum:
    """An engine enum: every member is its own name, so two fake modules compare equal."""

    def __getattr__(self, name):
        return name


BLEND_OPAQUE, BLEND_MASKED, MASK_PROPERTY = "BLEND_OPAQUE", "BLEND_MASKED", "MP_OPACITY_MASK"


class FakeExpression:
    def __init__(self, kind):
        self.kind = kind
        self.props = {}
        self.inputs = {}  # input name -> (source expression, output name)

    def set_editor_property(self, name, value):
        self.props[name] = value

    def get_editor_property(self, name):
        return self.props.get(name)

    def get_class(self):
        return types.SimpleNamespace(get_name=lambda: self.kind)


class FakeMaterial:
    def __init__(self, blend_mode):
        self.props = {"blend_mode": blend_mode}
        self.expressions = []
        self.properties = {}  # material property -> source expression

    def set_editor_property(self, name, value):
        self.props[name] = value

    def get_editor_property(self, name):
        return self.props.get(name)


class FakeUnreal(types.ModuleType):
    """Anything the scripts touch that the test does not model is a MagicMock; the material graph is modelled."""

    def __init__(self, store):
        super().__init__("unreal")
        self.store = store
        self._kinds = {}
        self.Paths = types.SimpleNamespace(project_dir=lambda: PROJECT + os.sep, convert_relative_path_to_full=lambda p: p)
        self.log = lambda text: None
        self.log_warning = lambda text: None
        self.load_asset = self._load
        self.AssetToolsHelpers = types.SimpleNamespace(get_asset_tools=lambda: types.SimpleNamespace(create_asset=self._create))
        self.EditorAssetLibrary = types.SimpleNamespace(
            does_asset_exist=lambda path: path in self.store, save_loaded_asset=lambda asset, only_dirty=True: True)
        self.MaterialEditingLibrary = types.SimpleNamespace(
            delete_all_material_expressions=self._delete_all, create_material_expression=self._expression,
            connect_material_expressions=self._connect, connect_material_property=self._connect_property,
            recompile_material=lambda material: None, set_base_material_usage=lambda material, usage, flag: True,
            get_num_material_expressions=lambda material: len(material.expressions),
            get_material_expressions=lambda material: list(material.expressions),
            delete_material_expression=self._delete_one,
            get_inputs_for_material_expression=lambda material, expression: [s for s, o in expression.inputs.values()])
        self.BlendMode = Enum()
        self.MaterialProperty = Enum()
        self.current = None

    def _create(self, name, folder, asset_class, factory):
        material = FakeMaterial(BLEND_OPAQUE)
        self.store[folder + "/" + name] = material
        self.current = material
        return material

    def _delete_all(self, material):
        # The real call empties the graph; the blend mode is a property of the asset and stays.
        self.current = material
        material.expressions = []
        material.properties = {}

    def _load(self, path):
        # make_stealth_unit_materials.py loads the asset then wires it: the loaded one is the current one.
        material = self.store.get(path)
        if material is not None:
            self.current = material
        return material

    def _delete_one(self, material, expression):
        material.expressions = [e for e in material.expressions if e is not expression]
        material.properties = {p: e for p, e in material.properties.items() if e is not expression}

    def _expression(self, material, kind, x, y):
        expression = FakeExpression(kind.__name__ if isinstance(kind, type) else str(kind))
        material.expressions.append(expression)
        return expression

    def _connect(self, source, output, target, input_name):
        target.inputs[input_name] = (source, output)
        return True

    def _connect_property(self, source, output, material_property):
        # The scripts connect to a material property of the asset they are building: the one built last is the current one.
        self.current.properties[material_property] = source
        return True

    def __getattr__(self, name):
        if name.startswith("MaterialExpression"):
            kind = self._kinds.setdefault(name, type(name, (), {}))
            return kind
        if name.startswith("__"):
            raise AttributeError(name)
        value = mock.MagicMock()
        setattr(self, name, value)
        return value


def prefilled_store():
    """The state in main: the three assets exist, Masked, the mask wired to a dither of custom data 4."""
    store = {}
    for name in ("M_UnitPlayerColor", "M_UnitPlayerColorProps", "M_UnitPlayerColorWeapons"):
        material = FakeMaterial(BLEND_MASKED)
        data = FakeExpression("MaterialExpressionPerInstanceCustomData")
        data.props["data_index"] = OPACITY_INDEX
        dither = FakeExpression("MaterialExpressionCustom")
        dither.props["description"] = "StealthDither"
        dither.props["code"] = "float2 Pixel = floor(Parameters.SVPosition.xy);"  # the code of main before ELROND-1125
        dither.inputs["Opacity"] = (data, "")
        material.expressions = [data, dither]
        material.properties[MASK_PROPERTY] = dither
        store[FOLDER + name] = material
    return store


def stealth_problem(material):
    """None when the material is Masked with the dither of custom data 4 on the opacity mask, else what is wrong."""
    if material.props.get("blend_mode") != BLEND_MASKED:
        return "blend mode is %r, expected BLEND_MASKED" % (material.props.get("blend_mode"),)
    mask = material.properties.get(MASK_PROPERTY)
    if mask is None:
        return "Masked but nothing is wired to the opacity mask (every pixel stays, no stealth fade)"
    if mask.kind != "MaterialExpressionCustom":
        return "the opacity mask is %s, expected the Custom dither" % mask.kind
    source = mask.inputs.get("Opacity", (None, ""))[0]
    if source is None or source.kind != "MaterialExpressionPerInstanceCustomData" or source.props.get("data_index") != OPACITY_INDEX:
        return "the dither does not read the PerInstanceCustomData of index %d" % OPACITY_INDEX
    return None


def run_script(name, store, soldiers):
    unreal_module = FakeUnreal(store)
    saved_argv, saved_modules, saved_path = sys.argv, dict(sys.modules), list(sys.path)
    sys.argv = [name, "--material-only"]
    sys.modules["unreal"] = unreal_module
    sys.path.insert(0, EDITOR)
    for module in ("anim_rig", "peasant_props", "soldier_props", "art_visual_io", "stealth_dither"):
        sys.modules.pop(module, None)
    try:
        namespace = runpy.run_path(os.path.join(EDITOR, name), run_name="regen_test")
        if soldiers:
            namespace["make_material"](namespace["SOLDIER_MATERIAL_NAME"], fold=False)
    finally:
        sys.argv = saved_argv
        sys.path[:] = saved_path
        sys.modules.clear()
        sys.modules.update(saved_modules)



NAMES = ("M_UnitPlayerColor", "M_UnitPlayerColorProps", "M_UnitPlayerColorWeapons")
BAD, GOOD = "SVPosition", "Parameters.SvPosition"


def code_problem(code, where):
    """None when the dither code reads Parameters.SvPosition and never SVPosition (MaterialTemplate.ush rejects it)."""
    if BAD in code:
        return "%s: the dither code reads %s (no such member of FMaterialPixelParameters, shader compile error)" % (where, BAD)
    if GOOD not in code:
        return "%s: the dither code does not read %s" % (where, GOOD)
    return None


def dither_constant_problem():
    """The DITHER_CODE of stealth_dither.py, read without importing it (it imports unreal)."""
    with open(os.path.join(EDITOR, "stealth_dither.py"), encoding="utf-8") as source:
        tree = ast.parse(source.read())
    for node in tree.body:
        if isinstance(node, ast.Assign) and any(getattr(t, "id", "") == "DITHER_CODE" for t in node.targets):
            return code_problem(ast.literal_eval(node.value), "stealth_dither.py DITHER_CODE")
    return "stealth_dither.py: no DITHER_CODE"


def uasset_problems():
    """The code really stored in the three packages (the Custom node's FString, ANSI or UTF-16 in the .uasset)."""
    problems = []
    for name in NAMES:
        path = os.path.join(PROJECT, "Content", "Units", "Materials", name + ".uasset")
        with open(path, "rb") as package:
            data = package.read()

        def has(text):
            return text.encode("ascii") in data or text.encode("utf-16-le") in data

        if has(BAD):
            problems.append("%s.uasset: stores a Custom code reading %s (shader compile error, 53-95 s freeze)" % (name, BAD))
        if not has("StealthDither") or not has(GOOD):
            problems.append("%s.uasset: no StealthDither node reading %s" % (name, GOOD))
    return problems


def regen_problems():
    """make_stealth_unit_materials.py on the assets of main: one dither per material, reading SvPosition."""
    problems = []
    store = prefilled_store()
    run_script("make_stealth_unit_materials.py", store, False)
    for name in NAMES:
        material = store[FOLDER + name]
        dithers = [e for e in material.expressions
                   if e.kind == "MaterialExpressionCustom" and e.props.get("description") == "StealthDither"]
        if len(dithers) != 1:
            problems.append("make_stealth_unit_materials.py: %s has %d StealthDither nodes, expected 1 (the stale one stays "
                            "in the package)" % (name, len(dithers)))
        for dither in dithers:
            problem = code_problem(dither.props.get("code") or "", "make_stealth_unit_materials.py " + name)
            if problem:
                problems.append(problem)
        problem = stealth_problem(material)
        if problem:
            problems.append("make_stealth_unit_materials.py: %s %s" % (name, problem))
    return problems


def main():
    problems = []
    problem = dither_constant_problem()
    if problem:
        problems.append(problem)
    problems += uasset_problems()
    problems += regen_problems()
    cases = [
        ("make_skinned_mannequin.py", False, ["M_UnitPlayerColor"]),
        ("make_peasant_mesh.py", True, ["M_UnitPlayerColorProps", "M_UnitPlayerColorWeapons"]),
    ]
    for script, soldiers, names in cases:
        for state in ("existing", "new"):
            store = prefilled_store() if state == "existing" else {}
            run_script(script, store, soldiers)
            for name in names:
                material = store.get(FOLDER + name)
                if material is None:
                    problems.append("%s (%s asset): %s was not built" % (script, state, name))
                    continue
                problem = stealth_problem(material)
                if problem:
                    problems.append("%s (%s asset): %s %s" % (script, state, name, problem))
    for problem in problems:
        print("FAIL " + problem)
    print("stealth_materials_regen_test : %s (%d problems)" % ("PASS" if not problems else "FAIL", len(problems)))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
