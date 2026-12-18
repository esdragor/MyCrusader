"""Les Gues (prio:209, Terrain.md D810 / D1014): every ford of the map must be painted as a Ford zone (kind 4), without the editor (stand-in `unreal`,
maps_stub.py). F5 (a unit standing on a ford takes 120 % of the damage) reads the map's terrain zones; the rule is wired in the combat, but the
Fords map laid none, so no unit ever stood on a ford.
For every size of Tools/Data/MapSizes.csv: the zones of the Fords recipe (module.zones(recipe), what common.make_map gives to common.spawn_zones) must
cover the whole crossing of every ford (the band's width, a file of units wide, sampled along the ford's axis and a little to each side of it),
and must cover neither a bridge nor the water between two gaps (a unit on the bridge takes the plain hit, a unit in the water is not on a ford).
  python Tools/Tests/fords_zones_test.py [Size ...]     prints one line per size and PASS / FAIL; exit code 0 / 1
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maps_stub  # noqa: E402

maps_stub.install()
from maps import common, fords  # noqa: E402

FORD_KIND = 4  # HOLTerrain::Ford (D810)
SAMPLE_STEP = 100.0  # cm along the crossing
SIDES = (0.0, -0.25, 0.25)  # across the ford, in fractions of its width (the middle of the file, a quarter each side)


def inside(zones, kind, point):
    return any(k == kind and math.dist((x, y), point) <= radius for k, x, y, radius in zones)


def crossing(gap):
    """The points of a gap's crossing: along the yaw across the water, over the water band, and across it a quarter of the width each side."""
    _, x, y, yaw, width = gap
    ux, uy = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    count = int(fords.WATER_WIDTH / SAMPLE_STEP)
    out = []
    for step in range(count + 1):
        along = -fords.WATER_WIDTH / 2.0 + fords.WATER_WIDTH * step / count
        for side in SIDES:
            across = side * width
            out.append((x + ux * along - uy * across, y + uy * along + ux * across))
    return out


def check(size, places, side):
    recipe = common.sized_recipe("Fords", size, places, side)
    zones = list(fords.zones(recipe)) if hasattr(fords, "zones") else []
    _, gaps = fords.plan(recipe)
    problems = []
    fords_found = 0
    for number, gap in enumerate(gaps):
        points = crossing(gap)
        if gap[0]:
            on = sum(1 for point in points if inside(zones, FORD_KIND, point))
            if on:
                problems.append("bridge %d: %d/%d crossing points are on a ford zone" % (number, on, len(points)))
        else:
            fords_found += 1
            off = [point for point in points if not inside(zones, FORD_KIND, point)]
            if off:
                problems.append("ford %d at (%.0f, %.0f): %d/%d crossing points are on no ford zone, first (%.0f, %.0f)" % (
                    number, gap[1], gap[2], len(off), len(points), off[0][0], off[0][1]))
    # The water between two gaps is not a ford: a point halfway between a ford and the next gap, in the band's axis, is on no ford zone.
    runs, _ = fords.plan(recipe)
    for number, run in enumerate(runs):
        middle = run[len(run) // 2]
        if inside(zones, FORD_KIND, middle):
            problems.append("water run %d: its middle (%.0f, %.0f) is on a ford zone" % (number, middle[0], middle[1]))
    stray = [kind for kind, _, _, _ in zones if kind != FORD_KIND]
    if stray:
        problems.append("%d zones are not of the Ford kind (%d)" % (len(stray), FORD_KIND))
    if fords_found == 0:
        problems.append("the plan has no ford")
    print("%s: %d places, %d fords, %d ford zones%s" % (size, places, fords_found, len(zones), "" if not problems else "  <-- FAIL"))
    for problem in problems:
        print("    " + problem)
    return 0 if not problems else 1


def main(keys):
    sizes = common.read_sizes()
    failed = 0
    for key in keys or list(sizes):
        places, side = sizes[key]
        failed += check(key, places, side)
    print("fords_zones_test : %s" % ("PASS" if not failed else "FAIL (%d)" % failed))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
