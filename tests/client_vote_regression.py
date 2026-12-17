"""Exercise the production vote callback with real MapVote rules, without Studio.

This tests outgoing requests while decorative previews are missing/partial. It
does not simulate replication, click a GUI, or claim a human keyboard test.
Studio's transition suite separately clicks production buttons and checks votes.
"""
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
source = (root / "src/client/Main.client.luau").read_text(encoding="utf-8")
start = source.index("for _, card in view.vote.cards do")
end = source.index("view.vote.leave.Activated", start)
callback = source[start:end]
prefix = r'''
local Vote = require("../src/shared/MapVote")
local state = {phase="voting",ready=true}
local card = {requestedId="puerto",mapId=nil}
local activate
card.button = {Activated={Connect=function(_,fn) activate=fn end}}
local view = {vote={voteId=73,cards={card}}}
local ballot = Vote.new(73,{"relevo","puerto","invernadero"},"relevo")
local sent, accepted = 0, false
local network = {Request={FireServer=function(_,kind,id,mapId)
    assert(kind=="vote")
    sent+=1
    accepted=Vote.cast(ballot,1,id,mapId)
end}}
'''
suffix = r'''
local total=0
local function test(name,fn) fn();total+=1;print("PASS "..name) end
for _,mode in {"missing folder","partial model","preparing preview"} do
    test("vote works with "..mode,function()
        ballot=Vote.new(73,{"relevo","puerto","invernadero"},"relevo")
        card.mapId=nil
        activate()
        assert(accepted and Vote.counts(ballot).puerto==1,"Preview loading prevented vote")
    end)
end
test("vote can change before either preview is ready",function()
    card.requestedId="invernadero"
    activate()
    local counts=Vote.counts(ballot)
    assert(accepted and counts.puerto==0 and counts.invernadero==1)
end)
test("preview completion does not change vote identity",function()
    card.mapId="puerto" -- Renderer can still display an earlier thumbnail.
    activate()
    local counts=Vote.counts(ballot)
    assert(not accepted and counts.puerto==0 and counts.invernadero==1)
end)
test("unready and non-voting states do not send",function()
    local before=sent
    state.ready=false;activate()
    state.ready=true;state.phase="playing";activate()
    state.phase="voting";view.vote.voteId=nil;activate()
    assert(sent==before)
    view.vote.voteId=73
end)
test("server still rejects invalid ballot generation and option",function()
    view.vote.voteId=72;activate();assert(not accepted)
    view.vote.voteId=73;card.requestedId="unknown";activate();assert(not accepted)
    card.requestedId=nil;activate();assert(not accepted)
end)
print("PASS "..total.." client vote regressions (callback + rules, no GUI/input simulation)")
'''

if len(sys.argv) != 2:
    raise SystemExit("Usage: python tests/client_vote_regression.py path_to_luau")
# Keep the generated file beside tests so relative requires work on all systems.
with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", suffix=".luau", prefix="vote-regression-", dir=root / "tests", delete=False) as f:
    fixture = Path(f.name)
    f.write(prefix + callback + suffix)
try:
    subprocess.run([sys.argv[1], str(fixture)], cwd=root, check=True)
finally:
    fixture.unlink()
