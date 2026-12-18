"""The Templars' fixed core (Templiers.md, D92, D334, D1076 A; FARAMIR-1940): the Temple Knight and the Standard-bearer, PROVISIONAL data rows only.

The Templars' two always-available units (no commandery needed): the Temple Knight (Chevalier du Temple, heavy shock cavalry, made by the Stable)
and the Standard-bearer (Porte-gonfanon, support, made by the CHAPEL, D1076 option A; the Barracks keeps its 7 types and its cell 7 stays
"Sortir tous"). Only the table rows exist here; the charge, "on ne recule pas", the Beausseant and the Disarray are other lines. Read the way the
game reads the tables: Tools/Data/UnitTypes.csv (the rows, their Faction and MinTier keys), Tools/Data/BuildingTypes.csv (a building's Produces
list; a faction's grid is the Produces entries whose Faction key allows it, HOLFactionRules::Allows; the cell of a unit is its index in that list,
HOLCommandGridRules::GetCommand) and the provisional list (Tools/Data/placeholders_map.csv -> Placeholders.txt, check_placeholders.ps1).
The values asserted are READ from the reference rows (the Light cavalry), never typed here; the common cell is READ from HOLCommandGridRules.as.

  python -I Tools/Tests/templars_core_test.py         PASS / FAIL, exit code 0 / 1
"""
import csv
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(HERE, "..", "Data")
PLACEHOLDERS = os.path.join(HERE, "..", "..", "Placeholders.txt")
GRID_RULES = os.path.join(HERE, "..", "..", "Script", "Player", "HOLCommandGridRules.as")


def read(name):
    with open(os.path.join(DATA, name), encoding="utf-8-sig", newline="") as handle:
        return list(csv.DictReader(handle))


def produces(text):
    return [part.strip().strip('"') for part in text.strip().strip("()").replace('""', '"').split(",") if part.strip()]


def allows(faction_key, faction):
    keys = [key.strip() for key in (faction_key or "").split(";")]
    return "" in keys or "Common" in keys or faction in keys


def cost_total(text):
    return sum(float(value) for value in re.findall(r"=([-\d.]+)", text))


def grid(buildings, units, house, faction):
    """The units a faction sees in a building's grid, in cell order: its Produces entries whose own Faction key allows the faction."""
    return [name for name in produces(buildings[house]["Produces"]) if name in units and allows(units[name]["Faction"], faction)]


def common_cell():
    """The 'Sortir tous' cell shared by every garrison (D1076), READ from the grid rules (const int UngarrisonAllCell)."""
    with open(GRID_RULES, encoding="utf-8-sig") as handle:
        found = re.search(r"const int UngarrisonAllCell\s*=\s*(\d+)\s*;", handle.read())
    return int(found.group(1)) if found else None


def main():
    problems = []
    checks = [0]

    def check(condition, message):
        checks[0] += 1
        if not condition:
            problems.append(message)
            print("FAIL " + message)

    units = {row["Name"]: row for row in read("UnitTypes.csv")}
    buildings = {row["Name"]: row for row in read("BuildingTypes.csv")}
    placeholder_map = {row["Type"]: row for row in read("placeholders_map.csv") if row["Table"] == "UnitTypes"}
    with open(PLACEHOLDERS, encoding="utf-8-sig") as handle:
        placeholder_lines = [line for line in handle.read().splitlines() if line.startswith("- ")]

    check("Stable" in buildings and "Barracks" in buildings and "Chapel" in buildings, "the Stable, the Barracks and the Chapel are in BuildingTypes.csv")
    reference = units.get("LightCavalry")
    check(reference is not None, "the Light cavalry row (the reference of the knight's body) is there")
    cell = common_cell()
    check(cell is not None, "HOLCommandGridRules.as names the common Sortir tous cell (UngarrisonAllCell)")

    # 1. The Temple Knight: a Templars' row, available from the start, heavier and dearer than the Light cavalry, made by the Stable.
    knight = units.get("TempleKnight")
    check(knight is not None, "UnitTypes.csv has a TempleKnight row (Chevalier du Temple)")
    if knight is not None and reference is not None:
        check(knight["DisplayName"] == "Chevalier du Temple", "the knight's name is Chevalier du Temple, got %s" % knight["DisplayName"])
        check(allows(knight["Faction"], "Templars") and not allows(knight["Faction"], "Dawn") and not allows(knight["Faction"], "Legions"),
              "the knight is the Templars' alone, got %s" % knight["Faction"])
        check(knight["MinTier"] == "0", "the knight is a fixed-core unit, open from tier 0, got %s" % knight["MinTier"])
        check("Cavalry" in knight["ArmorCategories"], "the knight is cavalry, got %s" % knight["ArmorCategories"])
        check(float(knight["MaxHealth"]) > float(reference["MaxHealth"]), "heavy cavalry: more health than the Light cavalry (%s vs %s)" % (knight["MaxHealth"], reference["MaxHealth"]))
        check(float(knight["Attack"]) > float(reference["Attack"]), "shock cavalry: hits harder than the Light cavalry (%s vs %s)" % (knight["Attack"], reference["Attack"]))
        check(float(knight["Speed"]) <= float(reference["Speed"]), "heavy cavalry: not faster than the Light cavalry (%s vs %s)" % (knight["Speed"], reference["Speed"]))
        check(cost_total(knight["Cost"]) > cost_total(reference["Cost"]), "heavy cavalry: dearer than the Light cavalry (%s vs %s)" % (knight["Cost"], reference["Cost"]))
        check(knight["Radius"] == reference["Radius"], "a horse's body: same radius as the Light cavalry (%s vs %s)" % (knight["Radius"], reference["Radius"]))
        check(float(knight["BuildTime"]) > 0 and float(knight["Population"]) >= 1, "the knight takes time to make and counts for population")
        check(float(knight["HealRate"] or 0) == 0, "the knight heals nobody")
    if knight is not None and "Stable" in buildings:
        check("TempleKnight" in grid(buildings, units, "Stable", "Templars"), "the Stable's grid for the Templars holds the TempleKnight, got %s" % grid(buildings, units, "Stable", "Templars"))

    # 2. The Standard-bearer: a Templars' support row, from the start, no heal, no redirect, made by the CHAPEL (D1076 A), never by the Barracks.
    bearer = units.get("StandardBearer")
    check(bearer is not None, "UnitTypes.csv has a StandardBearer row (Porte-gonfanon)")
    if bearer is not None:
        check(bearer["DisplayName"] == "Porte-gonfanon", "the bearer's name is Porte-gonfanon, got %s" % bearer["DisplayName"])
        check(allows(bearer["Faction"], "Templars") and not allows(bearer["Faction"], "Dawn") and not allows(bearer["Faction"], "Legions"),
              "the bearer is the Templars' alone, got %s" % bearer["Faction"])
        check(bearer["MinTier"] == "0", "the bearer is a fixed-core unit, open from tier 0, got %s" % bearer["MinTier"])
        check(float(bearer["MaxHealth"]) > 0 and cost_total(bearer["Cost"]) > 0, "the bearer has health and a price")
        check(float(bearer["BuildTime"]) > 0 and float(bearer["Population"]) >= 1, "the bearer takes time to make and counts for population")
        check(float(bearer["HealRate"] or 0) == 0 and float(bearer["DamageRedirectPercent"] or 0) == 0, "the bearer neither heals nor redirects damage (a banner, not a Monk)")
    chapel_grid = grid(buildings, units, "Chapel", "Templars")
    check("StandardBearer" in chapel_grid, "the Chapel's grid for the Templars holds the StandardBearer (D1076 A), got %s" % chapel_grid)
    check("StandardBearer" not in produces(buildings["Barracks"]["Produces"]), "the Barracks does not produce the StandardBearer (D1076 A)")
    barracks = produces(buildings["Barracks"]["Produces"])
    check(len(barracks) == 7, "the Barracks keeps its 7 types, got %d" % len(barracks))

    # 3. Grid cells (D1076): the cell of the bearer in the Chapel grid is free, and no building's grid reaches the common Sortir tous cell
    # (a Produce cell is the unit's index in the list; the garrison cell only shows when no Produce cell holds it).
    if cell is not None and "StandardBearer" in chapel_grid:
        at = chapel_grid.index("StandardBearer")
        check(at != cell, "the bearer's cell (%d) is not the common Sortir tous cell (%d)" % (at, cell))
        check(at < cell, "the bearer's cell (%d) comes before the common cell (%d)" % (at, cell))
    if cell is not None:
        for house in buildings:
            for faction in ("Dawn", "Legions", "Templars"):
                size = len(grid(buildings, units, house, faction))
                check(size <= cell, "%s's grid for the %s has %d Produce cells, none may take the common cell %d" % (house, faction, size, cell))

    # 4. Nobody else sees them: no grid of the Dawn or the Legions holds either unit.
    for house in buildings:
        for faction in ("Dawn", "Legions"):
            seen = [name for name in grid(buildings, units, house, faction) if name in ("TempleKnight", "StandardBearer")]
            check(seen == [], "%s's grid for the %s holds no Templars' core unit, got %s" % (house, faction, seen))

    # 5. Provisional: each row has its map entry and its line of Placeholders.txt (check_placeholders.ps1 does the same on every quick_check).
    for name, label in (("TempleKnight", "Chevalier du Temple"), ("StandardBearer", "Porte-gonfanon")):
        entry = placeholder_map.get(name)
        check(entry is not None, "placeholders_map.csv has a UnitTypes entry for %s" % name)
        if entry is not None:
            matching = [line for line in placeholder_lines if re.search(entry["Pattern"], line, re.IGNORECASE)]
            check(len(matching) >= 1, "Placeholders.txt has a line matching /%s/ for %s" % (entry["Pattern"], name))
            check(all(label in line for line in matching) and matching != [], "the %s line names %s" % (name, label))

    print("%d checks, %d problem(s)" % (checks[0], len(problems)))
    print("PASS" if not problems else "FAIL")
    return 0 if not problems else 1


if __name__ == "__main__":
    sys.exit(main())
