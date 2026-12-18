"""Une famille de teinte de sol distincte par carte (chantier Cartes, D675, prio:258), sans l'editeur (stand-in `unreal`, maps_stub.py).
Chaine reelle : Tools/Data/Maps.csv -> module de la carte (maps.<recipe>) -> GROUND -> maps/ground.py GROUNDS -> ColorA (le sol principal,
en lineaire), converti en sRGB (ce que le joueur voit) puis en teinte (degres). Echoue si :
  - une carte n'a pas de GROUND, ou son GROUND n'est pas dans GROUNDS, ou deux cartes partagent le meme GROUND ;
  - deux cartes ont un ColorA a moins de MIN_HUE_GAP degres de teinte l'un de l'autre (on ne reconnait pas la carte a son sol) ;
  - le controle lui-meme n'attrape pas une table fautive (deux sols de meme teinte, un GROUND manquant).
  python Tools/Tests/ground_hues_test.py        PASS / FAIL, code de sortie 0 / 1
"""
import colorsys
import copy
import importlib
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maps_stub  # noqa: E402

maps_stub.install()
from maps import common, ground  # noqa: E402

MIN_HUE_GAP = 20.0  # degrees on the hue circle between the ColorA of any two maps


def srgb(channel):
    """Linear channel (0..1) -> sRGB channel (0..1)."""
    return 12.92 * channel if channel <= 0.0031308 else 1.055 * channel ** (1.0 / 2.4) - 0.055


def hue_of(color):
    """Hue in degrees (0..360) of a linear (r, g, b, a) colour, as seen on screen (sRGB)."""
    r, g, b = (srgb(channel) for channel in color[:3])
    return colorsys.rgb_to_hsv(r, g, b)[0] * 360.0


def hue_gap(a, b):
    """Shortest distance on the hue circle."""
    gap = abs(a - b) % 360.0
    return min(gap, 360.0 - gap)


def ground_names():
    """map name -> its module's GROUND (None when the module names none), read from the real map modules."""
    names = {}
    for name, recipe in common.read_maps().items():
        module = importlib.import_module("maps." + recipe)
        names[name] = getattr(module, "GROUND", None)
    return names


def problems_of(grounds_of_maps, table, min_gap=MIN_HUE_GAP):
    """Every way the maps' grounds break the rules: grounds_of_maps = map -> GROUND name, table = ground name -> parameter tuple."""
    found = []
    seen = {}
    hues = {}
    for name, ground_name in grounds_of_maps.items():
        if ground_name is None:
            found.append("%s: no GROUND" % name)
        elif ground_name not in table:
            found.append("%s: GROUND %s is not in GROUNDS" % (name, ground_name))
        elif ground_name in seen:
            found.append("%s and %s share the ground %s" % (seen[ground_name], name, ground_name))
        else:
            seen[ground_name] = name
            hues[name] = hue_of(table[ground_name][0])
    names = sorted(hues)
    for i, first in enumerate(names):
        for second in names[i + 1:]:
            gap = hue_gap(hues[first], hues[second])
            if gap < min_gap:
                found.append("%s (%.0f deg) and %s (%.0f deg): ground hues only %.0f deg apart (< %.0f)" % (first, hues[first], second, hues[second], gap, min_gap))
    return found


def main():
    failed = 0
    grounds_of_maps = ground_names()
    found = problems_of(grounds_of_maps, ground.GROUNDS)
    for line in found:
        print("  " + line)
    failed += len(found)
    print("%d maps: %s" % (len(grounds_of_maps), "all fine" if not found else "%d problem(s)" % len(found)))
    for name in sorted(grounds_of_maps):
        ground_name = grounds_of_maps[name]
        if ground_name in ground.GROUNDS:
            print("  %-11s %-20s hue %3.0f" % (name, ground_name, hue_of(ground.GROUNDS[ground_name][0])))
    # The check must catch each wrong variant (so that it cannot pass for nothing).
    names = list(grounds_of_maps)
    first, second = names[0], names[1]
    twin = copy.deepcopy(ground.GROUNDS)
    twin[grounds_of_maps[second]] = twin[grounds_of_maps[first]]
    nearly = copy.deepcopy(ground.GROUNDS)
    nearly[grounds_of_maps[second]] = tuple([ground.color(*(c * 1.1 for c in nearly[grounds_of_maps[first]][0][:3]))] + list(nearly[grounds_of_maps[second]][1:]))
    unnamed = dict(grounds_of_maps)
    unnamed[first] = None
    shared = dict(grounds_of_maps)
    shared[second] = grounds_of_maps[first]
    for label, maps_of, table in (("same colour", grounds_of_maps, twin), ("same hue, other brightness", grounds_of_maps, nearly),
                                  ("map without GROUND", unnamed, ground.GROUNDS), ("shared ground", shared, ground.GROUNDS)):
        if not problems_of(maps_of, table):
            print("  NOT CAUGHT: %s" % label)
            failed += 1
    print("ground_hues_test : %s" % ("PASS" if not failed else "FAIL (%d)" % failed))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
