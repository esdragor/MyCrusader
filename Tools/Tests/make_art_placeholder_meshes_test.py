"""make_art_placeholder_meshes.py gives the empty DA_Art of the types without a mesh a provisional engine shape (ARWEN-1330).

D1052 option B: a type whose DA_Art has no Mesh logs "Unit type 'X' has no mesh" and, in Mass, "StaticMeshInstanceDesc has no
Meshes" (the pre-flights of forum_garrison / secondary_garrison fail on it). The script writes the mesh THROUGH
art_visual_io.set_art_field (the real chain: load the DA_Art, load the shape, set the property, save) and records the field
in the manifest Tools/Data/ArtVisuals.csv. Runs WITHOUT the editor: a fake `unreal` module stands in for the asset library.
  - Abomination, SpectreAssassin, TempleKnight and StandardBearer (the 4 units of the 10): their DA_Art gets the engine Cylinder as Mesh, manifest Fields = Mesh.
  - The 6 buildings keep their block-and-tower shape by default (BUILDING_MESH = None): AHOLBuilding::BuildFinalMesh does not
    scale a DA_Art mesh to the footprint, so an engine cube (100 cm) would replace a 800-1600 cm building by a small box.
    The setting is one line of the script (Retours/Q-art-mesh-batiments-1330.md).
  python -I Tools/Tests/make_art_placeholder_meshes_test.py      (exit 0 = PASS)
"""
import csv
import os
import runpy
import sys
import tempfile
import types

EDITOR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Editor")
SCRIPT = os.path.join(EDITOR, "make_art_placeholder_meshes.py")
HEADER = ["Type", "Faction", "Family", "Asset", "Fields", "Status"]
BUILDINGS = ["BloodAltar", "Citadel", "CursedCemetery", "DamnedPit", "FieldChapel", "Necropolis"]
CYLINDER = "/Engine/BasicShapes/Cylinder.Cylinder"


class FakeArt:
    """A DA_Art: only the properties the script sets are kept; an unset Mesh is None."""

    def __init__(self):
        self.props = {"mesh": None, "type_name": None}
        self.saved = 0

    def get_editor_property(self, name):
        return self.props[name]

    def set_editor_property(self, name, value):
        self.props[name] = value


class FakeMesh:
    def __init__(self, path):
        self.path = path


def fake_unreal(project_dir, assets):
    unreal = types.ModuleType("unreal")
    unreal.HOLArtVisual = FakeArt
    unreal.HOLArtStatus = types.SimpleNamespace(PLACEHOLDER="Placeholder", FINAL="Final")
    unreal.Paths = types.SimpleNamespace(project_dir=lambda: project_dir)
    unreal.Name = lambda value: value
    unreal.load_asset = lambda path: assets.get(path) or FakeMesh(path)

    def save(asset, only_dirty):
        asset.saved += 1
        return True

    unreal.EditorAssetLibrary = types.SimpleNamespace(
        does_asset_exist=lambda path: path in assets, load_asset=lambda path: assets.get(path), save_loaded_asset=save)
    unreal.SystemLibrary = types.SimpleNamespace(quit_editor=lambda: None)
    unreal.log = lambda text: None
    return unreal


def write_manifest(path, rows):
    with open(path, "w", encoding="utf-8", newline="") as csv_file:
        csv.writer(csv_file, lineterminator="\n").writerows([HEADER] + rows)


def main():
    problems = []
    with tempfile.TemporaryDirectory() as project_dir:
        data = os.path.join(project_dir, "Tools", "Data")
        os.makedirs(data)
        manifest = os.path.join(data, "ArtVisuals.csv")
        abomination = "/Game/Art/Units/Abomination/DA_Art_Abomination"
        spectre = "/Game/Art/Units/SpectreAssassin/DA_Art_SpectreAssassin"
        rows = [["Abomination", "", "Units", abomination, "", "Provisoire"], ["SpectreAssassin", "", "Units", spectre, "", "Provisoire"]]
        damned_lord = "/Game/Art/Units/DamnedLord/DA_Art_DamnedLord"  # the Legions' hero (UNITS of the script since GALADRIEL-2006)
        rows.append(["DamnedLord", "", "Units", damned_lord, "", "Provisoire"])
        assets = {abomination: FakeArt(), spectre: FakeArt(), damned_lord: FakeArt()}
        for core in ("TempleKnight", "StandardBearer"):
            core_path = "/Game/Art/Units/%s/DA_Art_%s" % (core, core)
            rows.append([core, "", "Units", core_path, "", "Provisoire"])
            assets[core_path] = FakeArt()
        for name in BUILDINGS:
            path = "/Game/Art/Buildings/%s/DA_Art_%s" % (name, name)
            rows.append([name, "", "Buildings", path, "", "Provisoire"])
            assets[path] = FakeArt()
        write_manifest(manifest, rows)
        sys.path.insert(0, EDITOR)
        sys.modules["unreal"] = fake_unreal(project_dir, assets)
        sys.modules.pop("art_visual_io", None)
        runpy.run_path(SCRIPT, run_name="make_art_placeholder_meshes")
        mesh = assets[abomination].props["mesh"]
        if mesh is None or getattr(mesh, "path", None) != CYLINDER:
            problems.append("Abomination: its DA_Art Mesh is %r, expected the engine Cylinder %s"
                            % (getattr(mesh, "path", mesh), CYLINDER))
        if assets[abomination].saved < 1:
            problems.append("Abomination: its DA_Art was not saved")
        spectre_mesh = assets[spectre].props["mesh"]
        if spectre_mesh is None or getattr(spectre_mesh, "path", None) != CYLINDER:
            problems.append("SpectreAssassin: its DA_Art Mesh is %r, expected the engine Cylinder %s"
                            % (getattr(spectre_mesh, "path", spectre_mesh), CYLINDER))
        if assets[spectre].saved < 1:
            problems.append("SpectreAssassin: its DA_Art was not saved")
        damned_mesh = assets[damned_lord].props["mesh"]
        if damned_mesh is None or getattr(damned_mesh, "path", None) != CYLINDER:
            problems.append("DamnedLord: its DA_Art Mesh is %r, expected the engine Cylinder %s"
                            % (getattr(damned_mesh, "path", damned_mesh), CYLINDER))
        if assets[damned_lord].saved < 1:
            problems.append("DamnedLord: its DA_Art was not saved")
        for core in ("TempleKnight", "StandardBearer"):
            core_asset = assets["/Game/Art/Units/%s/DA_Art_%s" % (core, core)]
            core_mesh = core_asset.props["mesh"]
            if core_mesh is None or getattr(core_mesh, "path", None) != CYLINDER:
                problems.append("%s: its DA_Art Mesh is %r, expected the engine Cylinder %s" % (core, getattr(core_mesh, "path", core_mesh), CYLINDER))
            if core_asset.saved < 1:
                problems.append("%s: its DA_Art was not saved" % core)
        for name in BUILDINGS:
            path = "/Game/Art/Buildings/%s/DA_Art_%s" % (name, name)
            if assets[path].props["mesh"] is not None:
                problems.append("%s: got a Mesh although BUILDING_MESH is None (the block-and-tower shape is the default)" % name)
        with open(manifest, "r", encoding="utf-8", newline="") as csv_file:
            by_type = {row["Type"]: row for row in csv.DictReader(csv_file)}
        if by_type.get("Abomination", {}).get("Fields") != "Mesh":
            problems.append("Abomination: manifest Fields %r, expected Mesh" % by_type.get("Abomination", {}).get("Fields"))
        if by_type.get("SpectreAssassin", {}).get("Fields") != "Mesh":
            problems.append("SpectreAssassin: manifest Fields %r, expected Mesh" % by_type.get("SpectreAssassin", {}).get("Fields"))
        if by_type.get("DamnedLord", {}).get("Fields") != "Mesh":
            problems.append("DamnedLord: manifest Fields %r, expected Mesh" % by_type.get("DamnedLord", {}).get("Fields"))
        for core in ("TempleKnight", "StandardBearer"):
            if by_type.get(core, {}).get("Fields") != "Mesh":
                problems.append("%s: manifest Fields %r, expected Mesh" % (core, by_type.get(core, {}).get("Fields")))
        for name in BUILDINGS:
            if by_type.get(name, {}).get("Fields") != "":
                problems.append("%s: manifest Fields %r, expected empty (no mesh set)" % (name, by_type.get(name, {}).get("Fields")))
        if len(by_type) != 11:
            problems.append("manifest has %d lines, expected 11 (none lost)" % len(by_type))
    for problem in problems:
        print("FAIL " + problem)
    print("make_art_placeholder_meshes_test : %s (%d problems)" % ("PASS" if not problems else "FAIL", len(problems)))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
