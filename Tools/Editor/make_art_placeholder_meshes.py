"""Gives the empty DA_Art of the types without a mesh a provisional engine shape (ARWEN-1330, D1052 option B).

A type whose DA_Art has no Mesh logs "Unit type 'X' has no mesh" and, in Mass, "StaticMeshInstanceDesc has no Meshes": the
pre-flights of forum_garrison / secondary_garrison fail on it. The mesh goes into the DA_Art through
art_visual_io.set_art_field (the shared writer: load the asset, set the field, save, log) and the field is recorded in
Tools/Data/ArtVisuals.csv (the Fields column). An asset that already has a Mesh is never rewritten (the artists' work stays).
Run hidden (the editor quits when done), build queue empty, after Tools\\build.ps1 (a stale binary refuses the asset load):
  UnrealEditor-Cmd.exe <project> -ExecutePythonScript=<this file> -unattended -nullrhi -nosplash -Multiprocess
Test (no editor): Tools/Tests/make_art_placeholder_meshes_test.py.
"""
import csv
import os
import sys

import unreal

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # -run=pythonscript does not put the script's folder on the path
import art_visual_io

DATA_DIR = os.path.join(unreal.Paths.project_dir(), "Tools", "Data")
MANIFEST_PATH = os.path.join(DATA_DIR, "ArtVisuals.csv")
UNIT_MESH = "/Engine/BasicShapes/Cylinder.Cylinder"  # the 5 units (Abomination, SpectreAssassin, DamnedLord, TempleKnight, StandardBearer): a mannequin-height column
UNITS = ["Abomination", "SpectreAssassin", "DamnedLord", "TempleKnight", "StandardBearer"]  # DamnedLord: the Legions' hero (Factions.csv Legions_Hero); TempleKnight, StandardBearer: the Templars core
# The 6 buildings (BloodAltar, Citadel, CursedCemetery, DamnedPit, FieldChapel, Necropolis) keep the block-and-tower shape of
# their BuildingTypes row while BUILDING_MESH is None: AHOLBuilding::BuildFinalMesh does not scale a DA_Art mesh to the
# footprint, so an engine cube (100 cm) would replace a 800-1600 cm building by a small box. One line to change once decided
# (Retours/Q-art-mesh-batiments-1330.md): "/Engine/BasicShapes/Cube.Cube" gives every one of them that cube.
BUILDING_MESH = None
BUILDINGS = ["BloodAltar", "Citadel", "CursedCemetery", "DamnedPit", "FieldChapel", "Necropolis"]


def targets():
    """(family, type, mesh path) of every DA_Art that gets a provisional mesh."""
    out = [("Units", name, UNIT_MESH) for name in UNITS]
    if BUILDING_MESH:
        out += [("Buildings", name, BUILDING_MESH) for name in BUILDINGS]
    return out


def has_mesh(family, type_name):
    asset = unreal.EditorAssetLibrary.load_asset(art_visual_io.art_path(family, type_name))
    return asset is not None and asset.get_editor_property("mesh") is not None


def record_fields(done):
    """Adds Mesh to the Fields of the manifest lines of the types set (their other fields stay)."""
    with open(MANIFEST_PATH, "r", encoding="utf-8", newline="") as csv_file:
        rows = list(csv.reader(csv_file))
    for row in rows[1:]:
        if len(row) >= 6 and (row[2], row[0]) in done:
            fields = [field for field in row[4].split(";") if field]
            if "Mesh" not in fields:
                row[4] = ";".join(fields + ["Mesh"])
    with open(MANIFEST_PATH, "w", encoding="utf-8", newline="") as csv_file:
        csv.writer(csv_file, lineterminator="\n").writerows(rows)


def main():
    done = set()
    for family, type_name, mesh_path in targets():
        if has_mesh(family, type_name):
            unreal.log("make_art_placeholder_meshes: %s/%s already has a Mesh (left as it is)" % (family, type_name))
        else:
            art_visual_io.set_art_field(family, type_name, "Mesh", mesh_path)
        done.add((family, type_name))
    record_fields(done)
    unreal.log("make_art_placeholder_meshes: %d DA_Art with a provisional mesh" % len(done))


try:
    main()
finally:
    unreal.SystemLibrary.quit_editor()
