"""D949 / D957 (GALADRIEL-1415, LegionsInProgress.md): the Legions' Necropolis in the tables, without the editor and without a build.

The Necropolis is the Legions' building that makes the Necromancer (D949), with the values the user answered (D957 Q1 A): 1200 x 1200
footprint, 1500 HP, 150 wood + 100 gold, built in 30 s, age I, a Military building on grid slot 11 of the builders' page I (the Dawn's Field
Chapel has the same slot, there is no clash because a seat's grid only lists its own faction's types, HOLFactionRules::Allows). The Necromancers'
Tower is researched there (D957 Q2 A): Technologies.csv row NecroTower, building Necropolis, from tier 1, 200 food + 200 gold, 45 s.

  python Tools/Tests/necropolis_table_test.py        prints one line per check and PASS / FAIL; exit code 0 / 1

The checks read the real CSV rows (the same files the game imports), nothing is typed twice: a value is compared with the row, and the
Necromancer's row is read from UnitTypes.csv to prove the Produces list names a real, Legions-owned unit.
"""
import csv
import os
import re
import sys

DATA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Data")
RESOURCES = ["Food", "Wood", "Stone", "Gold"]


def read(name):
    with open(os.path.join(DATA, name), encoding="utf-8-sig", newline="") as handle:
        return list(csv.DictReader(handle))


def parse_cost(text):
    found = {key: float(value) for key, value in re.findall(r"(\w+)=([-\d.]+)", text)}
    return {key: found.get(key, 0.0) for key in RESOURCES}


def produces(text):
    return re.findall(r'"?([A-Za-z]\w*)"?', text.replace('""', '"'))


def allows(faction_cell, faction):
    cell = (faction_cell or "").strip()
    return cell == "" or cell == "Common" or faction in [part.strip() for part in cell.split(";")]


def main():
    buildings = {row["Name"]: row for row in read("BuildingTypes.csv")}
    units = {row["Name"]: row for row in read("UnitTypes.csv")}
    techs = {row["Name"]: row for row in read("Technologies.csv")}
    problems = []
    checks = [0]

    def check(ok, text):
        checks[0] += 1
        if not ok:
            problems.append(text)
            print("FAIL " + text)

    row = buildings.get("Necropolis")
    check(row is not None, "Necropolis is a row of BuildingTypes.csv")
    if row is not None:
        foot = {key: float(value) for key, value in re.findall(r"([XY])=([-\d.]+)", row["Footprint"])}
        check(foot == {"X": 1200.0, "Y": 1200.0}, "Necropolis footprint is 1200 x 1200, got %s" % foot)
        check(float(row["MaxHealth"]) == 1500.0, "Necropolis has 1500 HP, got %s" % row["MaxHealth"])
        cost = parse_cost(row["Cost"])
        check(cost == {"Food": 0.0, "Wood": 150.0, "Stone": 0.0, "Gold": 100.0}, "Necropolis costs 150 wood + 100 gold, got %s" % cost)
        check(float(row["BuildTime"]) == 30.0, "Necropolis is built in 30 s, got %s" % row["BuildTime"])
        check(row["Age"] == "0", "Necropolis is age I (Age 0), got %s" % row["Age"])
        check(row["BuildGridSlot"] == "11", "Necropolis is on builders' cell 11, got %s" % row["BuildGridSlot"])
        check(row["Category"] == "Military", "Necropolis is a Military building, got %s" % row["Category"])
        check(allows(row["Faction"], "Legions") and not allows(row["Faction"], "Dawn") and not allows(row["Faction"], "Templars"),
              "Necropolis is the Legions' alone, got Faction %s" % row["Faction"])
        grid = produces(row["Produces"])
        check(grid == ["Necromancer", "Abomination"], "Necropolis produces the Necromancer and the Abomination (GALADRIEL-1543), got %s" % grid)
        check(all(name in units and allows(units[name]["Faction"], "Legions") for name in grid), "every unit the Necropolis produces is a Legions unit")
        check(int(row["MaxQueue"]) >= 1, "Necropolis has a production queue")
    # No other building of the Legions already sits on the same cell of the same page (only the Dawn's Field Chapel shares cell 11).
    for name, other in buildings.items():
        if name != "Necropolis" and other["BuildGridSlot"] == "11" and other["Age"] == "0" and other["Category"] == "Military":
            check(not (allows(other["Faction"], "Legions") and other["Faction"] not in ("", "Dawn")), "%s clashes with the Necropolis on cell 11" % name)
    # The Barracks no longer holds the Necromancer's Tower; the Necropolis does (D957 Q2 A, from tier 1).
    tower = techs.get("NecroTower")
    check(tower is not None, "NecroTower is a row of Technologies.csv")
    if tower is not None:
        check(tower["Building"] == "Necropolis", "NecroTower is researched at the Necropolis, got %s" % tower["Building"])
        check(tower["MinTier"] == "1", "NecroTower opens from tier 1 (D957 Q2 A), got %s" % tower["MinTier"])
        cost = parse_cost(tower["Cost"])
        check(cost == {"Food": 200.0, "Wood": 0.0, "Stone": 0.0, "Gold": 200.0}, "NecroTower costs 200 food + 200 gold, got %s" % cost)
        check(float(tower["ResearchTime"]) == 45.0, "NecroTower takes 45 s, got %s" % tower["ResearchTime"])
        check(tower["Building"] in buildings, "the NecroTower building exists in BuildingTypes.csv")

    print("%d checks, %d problem(s)" % (checks[0], len(problems)))
    print("PASS" if not problems else "FAIL")
    return 0 if not problems else 1


if __name__ == "__main__":
    sys.exit(main())
