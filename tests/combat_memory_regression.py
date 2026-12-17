"""Run production sighting, sync, submit and death callbacks with simulated transport.
Not a multiplayer/physical-input test. Actual raycasts are covered in Studio separately.
"""
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
source = (root / "src/server/Main.server.luau").read_text(encoding="utf-8")
def section(start, end):
    return source[source.index(start):source.index(end, source.index(start))]
callbacks = "\n".join((
    section("local function revoke(", "local function finish("),
    section("local function die(", "local function placeCharacter("),
    section("local function begin(", "local function reset("),
    section("local function hasGrant(", "local function addPlayer("),
    section("request.OnServerEvent:Connect(", "local nextSample = 0"),
))
prefix = (root / "tests/combat_memory_fixture.luau").read_text(encoding="utf-8")
suffix = (root / "tests/combat_memory_cases.luau").read_text(encoding="utf-8")
with tempfile.NamedTemporaryFile(mode="w", suffix=".luau", prefix="combat-regression-", dir=root / "tests", delete=False, encoding="utf-8") as f:
    fixture = Path(f.name)
    f.write(prefix + "\n" + callbacks + "\n" + suffix)
try:
    subprocess.run([sys.argv[1], str(fixture)], cwd=root, check=True)
finally:
    fixture.unlink()
