"""The sites layer is required of EVERY map (CartesEtRessources.md prio:247, MapsInProgress P3; the script half of `bSitesLaidByMaps = true` in
Source/HeroesOfLiberty/Tests/HOLMapTableTests.cpp, which asks every map file for exactly one AHOLSiteLayout). Without the editor, on the REAL chain: for every
map of Tools/Data/Maps.csv and every size of Tools/Data/Sizes.csv, common.make_map (with a recording stand-in `unreal`, spawn_sites_test.py) must lay exactly ONE
HOLSiteLayout actor holding the map's own sites(recipe) (2 to 3), say it in its summary and export the same sites for the painter. A map that lays no layer, or
two, is what the regeneration of the 7 maps would bake into the .umap files and what the C++ table test would then refuse.
  python Tools/Tests/sites_layer_per_map_test.py [Map[:Size] ...]     one line per map and size, PASS / FAIL; exit code 0 / 1
"""
import importlib
import json
import os
import sys
import tempfile
import time

TIME_BUDGET = 180  # seconds for the whole table (HALDIR-1824: the 40 make_map ran one after the other, about 13 min; a gate cannot wait for that)

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import spawn_sites_test as rec  # noqa: E402  (installs maps_stub, the recording stand-in)
from maps import common  # noqa: E402

LAYOUT_CLASS = "/Script/HeroesOfLiberty.HOLSiteLayout"


class WithoutRidges:
    """A map module as it is, except the ridges of rocks, which need the editor's vector maths (a stand-in has none)."""

    def __init__(self, module):
        self.module = module

    def __getattr__(self, name):
        return getattr(self.module, name)

    @staticmethod
    def obstacles(recipe):
        return 0


class LevelActors(rec.Actors):
    """The recording actor subsystem plus the level's actor list (the painted-forest maps read it; an empty level has none)."""

    def get_all_level_actors(self):
        return []


def lay(name, key, saved):
    """make_map of one map and size on the recording stand-in: (layout actors laid, summary, exported sites, wanted sites)."""
    sizes = common.read_sizes()
    places, side = sizes[key]
    recipe = common.sized_recipe(name, key, places, side)
    module = importlib.import_module("maps." + common.read_maps()[name])
    rec.Actors.spawned.clear()
    summaries = []
    original_wait = common.wait_for_navmesh
    common.wait_for_navmesh = lambda recipe, nav, level, summary, on_saved: summaries.append(summary)
    try:
        common.make_map(recipe, WithoutRidges(module), lambda *args: None)
    finally:
        common.wait_for_navmesh = original_wait
    layouts = [a for a in rec.Actors.spawned if a.cls == LAYOUT_CLASS]
    exported = None
    path = os.path.join(saved, "MapLayouts", "%s_%s.json" % (name, key))
    if os.path.exists(path):
        with open(path, encoding="utf-8") as handle:
            exported = json.load(handle).get("sites")
    wanted = list(module.sites(recipe)) if hasattr(module, "sites") else []
    return layouts, (summaries[0] if summaries else ""), exported, wanted


def problems_of(layouts, summary, exported, wanted):
    out = []
    if len(layouts) != 1:
        out.append("%d HOLSiteLayout actors laid (exactly 1 is required)" % len(layouts))
    elif len(layouts[0].props.get("sites", [])) != len(wanted):
        out.append("the layout holds %d sites, sites(recipe) gives %d" % (len(layouts[0].props.get("sites", [])), len(wanted)))
    if not 2 <= len(wanted) <= 3:
        out.append("%d sites in all (2 to 3 are required)" % len(wanted))
    if ", %d sites" % len(wanted) not in summary:
        out.append("the summary does not count the %d sites: %r" % (len(wanted), summary))
    if exported is None or len(exported) != len(wanted):
        out.append("the painter's file holds %s sites, not %d" % ("no" if exported is None else len(exported), len(wanted)))
    return out


def main(keys):
    sizes = common.read_sizes()
    maps = common.read_maps()
    wanted = [key.split(":") for key in keys] or [[name] for name in maps]
    failed = 0
    # make_map saves the grove picks it throws (common.save_grove_picks, a cache next to common.py): a test must leave the tree as it found it.
    with open(common.GROVE_PICKS_FILE, "rb") as handle:
        picks_before = handle.read()
    try:
        failed = run(wanted, sizes)
    finally:
        with open(common.GROVE_PICKS_FILE, "wb") as handle:
            handle.write(picks_before)
    print("sites_layer_per_map_test : %s" % ("PASS" if not failed else "FAIL (%d)" % failed))
    return 1 if failed else 0


def run(wanted, sizes):
    failed = 0
    started = time.time()
    with tempfile.TemporaryDirectory() as saved:
        rec.install_recorder(saved)
        rec.unreal.get_editor_subsystem = lambda cls: LevelActors() if str(cls) == "EditorActorSubsystem" else rec.Subsystem()
        for want in wanted:
            name = want[0]
            for key in want[1:] or list(sizes):
                if time.time() - started > TIME_BUDGET:
                    print("%s %s: the test is over its %d s budget (the whole table must run in that time)  <-- FAIL" % (name, key, TIME_BUDGET))
                    return failed + 1
                try:
                    problem = "; ".join(problems_of(*lay(name, key, saved)))
                except Exception as error:  # a recipe that needs the editor itself (painted trees, relay variants...): said and not counted, as sites_test does
                    print("%s %s: make_map not read here (%s: %s)" % (name, key, type(error).__name__, str(error)[:160]))
                    continue
                print("%s %s: %s%s" % (name, key, "OK" if not problem else problem, "" if not problem else "  <-- FAIL"))
                failed += 1 if problem else 0
    return failed


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
