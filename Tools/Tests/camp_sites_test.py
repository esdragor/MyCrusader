"""N2 (CampsNeutres.md, D32, D613; prio:257): the map recipes post a few Brigands camps (Tools/Data/Camps.csv), without the editor (stand-in `unreal`,
maps_stub.py). Until now a neutral camp only existed through the test command hol.Camp.Add; no recipe posted one.
For every size of Tools/Data/MapSizes.csv and every recipe of Tools/Data/Maps.csv, common.camp_sites(recipe, avoid) (what make_map hands to the camps' layout)
must give: one camp per gap between two neighbouring places; every camp of a type Camps.csv knows (camp_table_test.parse); the same camps by a turn of one place
(a layout symmetric by rotation); every player at the same sorted distances from the camps (the equity gap of HOLCampLayout.as, computed here); every camp
outside every base's reach, every relay's zone, every site and the bounds; the camps apart from each other; and no source painted on a camp (reserved_discs).
  python Tools/Tests/camp_sites_test.py [Size ...]     prints one line per map and size and PASS / FAIL; exit code 0 / 1
"""
import importlib
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maps_stub  # noqa: E402

maps_stub.install()
import camp_table_test  # noqa: E402
from maps import common  # noqa: E402

TOLERANCE = 100.0  # cm, the volcano's and the relays' symmetry tolerance
EQUITY_TOLERANCE = 100.0  # cm


def camp_names():
    with open(os.path.join(camp_table_test.DATA, "Camps.csv"), encoding="utf-8-sig") as file:
        camps, _ = camp_table_test.parse(file.read())
    return {name for name, _, _ in camps}


def sorted_distances(start, posts):
    return sorted(math.dist(start, post) for post in posts)


def check(map_name, module_name, size, places, side, names):
    recipe = common.sized_recipe(map_name, size, places, side)
    module = importlib.import_module("maps." + module_name)
    relays = list(module.relays(recipe)) if hasattr(module, "relays") else []
    sites = list(module.sites(recipe)) if hasattr(module, "sites") else []
    avoid = [(r[0], r[1], r[2] if len(r) > 2 else common.RELAY_RADIUS) for r in relays]
    avoid += [(s[0], s[1], s[2] if len(s) > 2 else common.RELAY_RADIUS) for s in sites]
    # GLORFINDEL-1101: the zones make_map really hands to camp_sites (common.camp_avoid), the water of Les Gues included
    avoid = common.camp_avoid(recipe, relays, module)
    camps = common.camp_sites(recipe, avoid)
    posts = [(camp["x"], camp["y"]) for camp in camps]
    slots = [recipe.slot(index)[0] for index in range(places)]
    problems = []
    expected = places
    if len(camps) != expected:
        problems.append("%d camps, %d expected (one between every two neighbouring places)" % (len(camps), expected))
    for camp in camps:
        if camp["type"] not in names:
            problems.append("camp type %s is not in Camps.csv" % camp["type"])
    turn = math.radians(360.0 / places)
    cos, sin = math.cos(turn), math.sin(turn)
    for x, y in posts:
        if not any(math.dist((ox, oy), (x * cos - y * sin, x * sin + y * cos)) <= TOLERANCE for ox, oy in posts):
            problems.append("camp (%.0f, %.0f) has no twin after a turn of one place" % (x, y))
        if abs(x) > recipe.bounds_half - 800.0 or abs(y) > recipe.bounds_half - 800.0:
            problems.append("camp (%.0f, %.0f) is too near the bounds" % (x, y))
        if hasattr(module, "distance_to_water") and module.distance_to_water(recipe, (x, y)) < module.WATER_WIDTH / 2.0 + module.WATER_CLEAR:
            # Les Gues Petite, 2026-12-23: the camps stood at (0, +-18150) ON the river (x = 0): 8 units born off the navmesh
            problems.append("camp (%.0f, %.0f) stands in the water (%.0f cm from its axis)" % (x, y, module.distance_to_water(recipe, (x, y))))
        near_base = [math.dist((x, y), slot) for slot in slots if math.dist((x, y), slot) < common.BASE_REACH + common.CAMP_BASE_CLEAR]
        if near_base:
            problems.append("camp (%.0f, %.0f) is %.0f cm from a base" % (x, y, min(near_base)))
        for ax, ay, radius in avoid:
            if math.dist((x, y), (ax, ay)) < radius + common.CAMP_ZONE_CLEAR:
                problems.append("camp (%.0f, %.0f) is on a relay or a site zone at (%.0f, %.0f)" % (x, y, ax, ay))
                break
    for number, post in enumerate(posts):
        if any(math.dist(post, other) < common.CAMP_APART for other in posts[number + 1:]):
            problems.append("camp (%.0f, %.0f) is too near another camp" % post)
    if posts and places > 1:
        first = sorted_distances(slots[0], posts)
        gap = max(abs(a - b) for slot in slots[1:] for a, b in zip(sorted_distances(slot, posts), first))
        if gap > EQUITY_TOLERANCE:
            problems.append("equity gap %.0f cm between two players' distances to the camps" % gap)
    discs = common.reserved_discs(recipe, relays, module)
    for x, y in posts:
        if not any(math.dist((x, y), (dx, dy)) <= 1.0 and radius >= common.CAMP_ZONE_CLEAR for dx, dy, radius in discs):
            problems.append("no source-free disc on the camp (%.0f, %.0f)" % (x, y))
    print("%s_%s: %d places, %d camps%s" % (map_name, size, places, len(camps), "" if not problems else "  <-- FAIL"))
    for problem in problems[:6]:
        print("    " + problem)
    return 0 if not problems else 1


def main(keys):
    sizes = common.read_sizes()
    maps = common.read_maps()
    names = camp_names()
    failed = 0
    for map_name, module_name in maps.items():
        for key in keys or list(sizes):
            places, side = sizes[key]
            failed += check(map_name, module_name, key, places, side, names)
    print("camp_sites_test : %s" % ("PASS" if not failed else "FAIL (%d)" % failed))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
