# Every translated key of Content/Localization/Game/{en,ja}/Game.po comes from the table TRANSLATIONS of Tools/Localization/fill_po.py.
# Why (OutilsEtProcessus.md prio:21, ELROND-1625j, user's decision 2026-12-23): fill_po.py only rewrites the msgstr of the keys it knows;
# a msgstr written by hand in Game.po for an unknown key is kept and re-imported by GatherText, so it can drift unseen
# (HOLFactionSlot,PowerRefusedCooldown kept a loan word against FARAMIR-1106). Red when:
#   - a key of Game.po en / ja has a non-empty msgstr but is not a key of TRANSLATIONS (written by hand);
#   - a key of TRANSLATIONS has a msgstr in Game.po en / ja that differs from the table (fill_po.py changed, GatherText not run again).
# Reads only, writes nothing (fill_po.py itself rewrites the .po files, so it is parsed with ast, never run).
# Usage: powershell -ExecutionPolicy Bypass -File Tools\Localization\po_keys_in_fill_po_test.ps1 [-Root <worktree>] ; exit 0 = green, 1 = red.
param([string]$Root = (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)))

if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
    Write-Host "po_keys_in_fill_po_test: RED (python not found, needed to read fill_po.py)"
    exit 1
}

$code = @'
import ast, io, os, sys
root = sys.argv[1]
src = io.open(os.path.join(root, "Tools", "Localization", "fill_po.py"), encoding="utf-8").read()
table = None
for node in ast.parse(src).body:
    if isinstance(node, ast.Assign) and getattr(node.targets[0], "id", "") == "TRANSLATIONS":
        table = ast.literal_eval(node.value)
if not table:
    print("  fill_po.py: table TRANSLATIONS not found")
    sys.exit(1)
def po_escape(text):
    return text.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n")
bad = []
for culture, column in (("en", 0), ("ja", 1)):
    path = os.path.join(root, "Content", "Localization", "Game", culture, "Game.po")
    context = None
    keys = 0
    for line in io.open(path, encoding="utf-8-sig").read().split("\n"):
        if line.startswith("msgctxt "):
            context = line[len("msgctxt \""):-1]
        elif line.startswith("msgstr ") and context is not None:
            keys += 1
            text = line[len("msgstr \""):-1]
            if context not in table:
                if text:
                    bad.append("%s Game.po %s : translated by hand, not in fill_po.py TRANSLATIONS" % (culture, context))
            elif text != po_escape(table[context][column]):
                bad.append("%s Game.po %s : differs from fill_po.py (run fill_po.py then GatherText)" % (culture, context))
            context = None
    if keys == 0:
        bad.append("%s Game.po : no key read" % culture)
for entry in bad:
    print("  " + entry)
print("COUNT %d" % len(bad))
sys.exit(1 if bad else 0)
'@

$out = @($code | & python -I - $Root)
$status = $LASTEXITCODE
$count = ($out | Where-Object { $_ -match '^COUNT ' } | Select-Object -Last 1) -replace '^COUNT ', ''
$lines = @($out | Where-Object { $_ -notmatch '^COUNT ' })
if ($status -ne 0) {
    Write-Host "po_keys_in_fill_po_test: RED ($count)"
    $lines | ForEach-Object { Write-Host $_ }
    exit 1
}
Write-Host "po_keys_in_fill_po_test: GREEN"
exit 0
