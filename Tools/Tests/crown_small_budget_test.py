"""SAURON-1541: Crown Small must come out of the generator. Without the editor (stand-in `unreal`), on the REAL chain (Tools/Tests/glade_budget.simulate: the lines of
common.make_map that draw the trees): every territory keeps the tree budget (steppe.floor_of) once the relays' zones have taken theirs; on 2026-12-10 every relay variant
was refused ("a territory holds 1175 trees outside the relays' zones, the budget is 1200", Saved/Logs/make_maps_Crown.log) so Crown_Small.umap could not be regenerated.
  python Tools/Tests/crown_small_budget_test.py     PASS / FAIL, exit code 0 / 1
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import glade_budget  # noqa: E402


def main():
    row = glade_budget.simulate("Crown", "Small")
    print("Crown Small: %s" % row)
    failed = []
    if row["status"] != "ok":
        failed.append("Crown Small is refused by the generator: %s" % row["message"])
    elif row["trees"] <= 0:
        failed.append("Crown Small came out with no tree")
    print("crown_small_budget_test : %s" % ("PASS" if not failed else "FAIL (%s)" % "; ".join(failed)))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
