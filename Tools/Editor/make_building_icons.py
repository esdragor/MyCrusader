r"""ARWEN-1440i (RECETTE-1300 bug prio:4 point 3; the user's decision of 2026-12-23): the building icons as generated 2D images, PROVISIONAL until the real art
(Placeholders.txt). The icon booth shots (hol.Art.Icon) of the engine shapes all looked alike (same blue base, same block).

Sources: ArtSource/Icons/Buildings/<Name>.png (Git LFS, D926), the generated images the user validated (1024 px squares, plain slate background).
  python -I Tools/Editor/make_building_icons.py crop [<PIL site-packages>]
      crops each source tight around the building (found against the plain background read on the image's border, a small margin kept),
      keeps a square (padded with the background colour) and scales it to 256 px, the size of the booth's T_Building_*:
      Tools/Editor/Data/Icons/Buildings/T_Building_<Name>.png. Plain Python with PIL (the editor's Python has none: crop first).
  UnrealEditor-Cmd.exe <project> -run=pythonscript -script=<this file> -unattended -nullrhi -nosplash -nosound -Multiprocess
      imports each T_Building_<Name>.png over /Game/UI/Icons/Buildings/T_Building_<Name> (same paths: the DA_Art icons and
      UHOLGameScreen::GetGridCommandIconPath are unchanged), with the interface settings of import_art_icons.py (no mips, UserInterface2D, sRGB, group UI).
      The DA_Art are not touched. Build queue empty (D920 rule 13).
Only the names in NAMES are made: LumberCamp and TowerWood are to be redone and keep their booth shot. Test: Tools/Tests/building_icons_test.ps1.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
FOLDER = os.path.join(HERE, "Data", "Icons", "Buildings")
# The 1024 px sources, in LFS with the other art sources (ArtSource/**, Docs/ARTISTES.md section 11).
SOURCES = os.path.join(HERE, "..", "..", "ArtSource", "Icons", "Buildings")
ICON_ROOT = "/Game/UI/Icons/Buildings"
SIZE = 256
# Share of the cropped square left around the building, on each side.
MARGIN = 0.06
# A pixel belongs to the building when its colour is farther than this from the background (sum of the channel differences).
THRESHOLD = 60
NAMES = ("ArcheryRange", "Barracks", "Chapel", "Farm", "Forge", "House", "MainCentre", "Market", "Mill", "MiningCamp", "Palisade", "PalisadeGate",
         "Sanctuary", "SecondaryCentre", "SiegeWorkshop", "Stable", "StoneWall")


def background(image):
    """The median colour of the image's border (the plain background)."""
    width, height = image.size
    pixels = image.load()
    border = [pixels[x, y] for x in range(width) for y in (0, 1, height - 2, height - 1)]
    border += [pixels[x, y] for y in range(height) for x in (0, 1, width - 2, width - 1)]
    return tuple(sorted(channel)[len(channel) // 2] for channel in zip(*border))


def building_box(image, back):
    """The bounding box of the pixels far from the background, rows and columns with too few of them ignored (noise, soft shadow)."""
    width, height = image.size
    pixels = image.load()
    rows = [0] * height
    cols = [0] * width
    for y in range(height):
        for x in range(width):
            r, g, b = pixels[x, y][:3]
            if abs(r - back[0]) + abs(g - back[1]) + abs(b - back[2]) > THRESHOLD:
                rows[y] += 1
                cols[x] += 1
    least = max(2, min(width, height) // 200)
    ys = [y for y in range(height) if rows[y] >= least]
    xs = [x for x in range(width) if cols[x] >= least]
    if not xs or not ys:
        return 0, 0, width, height
    return xs[0], ys[0], xs[-1] + 1, ys[-1] + 1


def crop_one(Image, source, target):
    image = Image.open(source).convert("RGB")
    back = background(image)
    left, top, right, bottom = building_box(image, back)
    side = max(right - left, bottom - top)
    side = int(round(side / (1.0 - 2.0 * MARGIN)))
    centre_x, centre_y = (left + right) / 2.0, (top + bottom) / 2.0
    x0, y0 = int(round(centre_x - side / 2.0)), int(round(centre_y - side / 2.0))
    square = Image.new("RGB", (side, side), back)
    square.paste(image.crop((max(0, x0), max(0, y0), min(image.width, x0 + side), min(image.height, y0 + side))), (max(0, -x0), max(0, -y0)))
    square.resize((SIZE, SIZE), Image.LANCZOS).save(target)
    fill = max(right - left, bottom - top) / float(max(image.size))
    return "%s: building %dx%d of %dx%d (%.0f %% of the frame), square %d px -> %s" % (
        os.path.basename(source), right - left, bottom - top, image.width, image.height, 100 * fill, side, os.path.basename(target))


def crop_all(site_packages):
    if site_packages:
        sys.path.append(site_packages)
    from PIL import Image
    for name in NAMES:
        source = os.path.join(SOURCES, name + ".png")
        if not os.path.isfile(source):
            raise RuntimeError("missing source " + source)
        print(crop_one(Image, source, os.path.join(FOLDER, "T_Building_%s.png" % name)))


def import_all(unreal):
    tools = unreal.AssetToolsHelpers.get_asset_tools()
    count = 0
    for name in NAMES:
        stem = "T_Building_" + name
        png = os.path.join(FOLDER, stem + ".png")
        asset_path = "%s/%s" % (ICON_ROOT, stem)
        before = unreal.load_asset(asset_path)
        if isinstance(before, unreal.Texture2D):
            unreal.log("Building icons: %s before: %dx%d" % (asset_path, before.blueprint_get_size_x(), before.blueprint_get_size_y()))
        task = unreal.AssetImportTask()
        task.set_editor_property("filename", png)
        task.set_editor_property("destination_path", ICON_ROOT)
        task.set_editor_property("destination_name", stem)
        task.set_editor_property("automated", True)
        task.set_editor_property("replace_existing", True)
        task.set_editor_property("save", False)
        tools.import_asset_tasks([task])
        texture = unreal.load_asset(asset_path)
        if not isinstance(texture, unreal.Texture2D):
            raise RuntimeError("Could not import %s as a texture (got %s)" % (png, texture))
        texture.set_editor_property("mip_gen_settings", unreal.TextureMipGenSettings.TMGS_NO_MIPMAPS)
        texture.set_editor_property("compression_settings", unreal.TextureCompressionSettings.TC_EDITOR_ICON)  # UserInterface2D
        texture.set_editor_property("srgb", True)
        texture.set_editor_property("lod_group", unreal.TextureGroup.TEXTUREGROUP_UI)
        if not unreal.EditorAssetLibrary.save_loaded_asset(texture, False):
            raise RuntimeError("Could not save " + asset_path)
        count += 1
        unreal.log("Building icons: %s -> %s (%dx%d)" % (png, asset_path, texture.blueprint_get_size_x(), texture.blueprint_get_size_y()))
    unreal.log("Building icons: done %d/%d" % (count, len(NAMES)))


if __name__ == "__main__":
    try:
        import unreal
    except ImportError:
        if len(sys.argv) < 2 or sys.argv[1] != "crop":
            print(__doc__)
            sys.exit(1)
        crop_all(sys.argv[2] if len(sys.argv) > 2 else "")
    else:
        import_all(unreal)
