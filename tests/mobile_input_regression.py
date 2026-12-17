"""Run the production shared keyboard/touch callback under adverse UI/life states.

This checks the callback and buffer, not physical input or Roblox rendering.
"""
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
source = (root / "src/client/Main.client.luau").read_text(encoding="utf-8")
callback = source[source.index("local function enterValue(digit)"):source.index("local combatContext = CombatBindings.create(view.touch")]
prefix = '''
local InputBuffer=require("../src/client/InputBuffer")
local Modes=require("../src/shared/Modes")
local Config={InputTimeout=2}
local inputBuffer=InputBuffer.new(2)
local state={phase="playing",participating=true,status="alive",protectedUntil=0,roundId=12,lifeId=9}
local focused=false
local GuiService={MenuIsOpen=false}
local UserInputService={GetFocusedTextBox=function() return if focused then {} else nil end}
local workspace={GetServerTimeNow=function() return 100 end}
local view={modal=nil,digits=function() end,practice=function() end}
local receiptUntil=0
local confirmed,miss={},{},{}
local playSound=function() end
local sent={}
local network={SubmitCode={FireServer=function(_,round,life,code)
    table.insert(sent,{round=round,life=life,code=code})
end}}
'''
suffix = '''
local count=0
local function test(name,fn) InputBuffer.clear(inputBuffer);table.clear(sent);fn();count+=1;print("PASS "..name) end
local function code(value) for i=1,#value do enterValue(value:sub(i,i)) end end
test("shared callback preserves zero and submits exactly once",function()
    code("0917");assert(#sent==1 and sent[1].code=="0917" and sent[1].round==12 and sent[1].life==9)
end)
test("erase corrects a pending touch/keyboard code",function()
    code("03");enterValue(nil);code("917");assert(#sent==1 and sent[1].code=="0917")
end)
test("practice never sends attacks",function()
    view.modal="how";code("0917");assert(#sent==0);view.modal=nil
end)
for _,mode in {"menu","focused","settings","controls","waiting","dead","spectator","protection"} do
    test(mode.." blocks code submission",function()
        GuiService.MenuIsOpen=mode=="menu";focused=mode=="focused"
        view.modal=if mode=="settings" or mode=="controls" then mode else nil
        state.phase=if mode=="waiting" then "waiting" else "playing"
        state.status=if mode=="dead" then "dead" else "alive"
        state.participating=mode~="spectator";state.protectedUntil=if mode=="protection" then 101 else 0
        code("0917");assert(#sent==0 and inputBuffer.value=="")
        GuiService.MenuIsOpen=false;focused=false;view.modal=nil
        state.phase="playing";state.status="alive";state.participating=true;state.protectedUntil=0
    end)
end
test("symbol mode submits exactly three mapped keys",function()
    state.modeId="symbols";code("123");assert(#sent==1 and sent[1].code=="ABC")
    state.modeId="numbers"
end)
test("unavailable symbol keys do not erase a prefix",function()
    state.modeId="symbols";enterValue("1");enterValue("9");assert(inputBuffer.value=="A")
    state.modeId="numbers"
end)
print("PASS "..count.." shared mobile/keyboard regressions; physical input not simulated")
'''
if len(sys.argv) != 2:
    raise SystemExit("Usage: python tests/mobile_input_regression.py path_to_luau")
with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", suffix=".luau", prefix="mobile-regression-", dir=root / "tests", delete=False) as f:
    fixture = Path(f.name)
    f.write(prefix + callback + suffix)
try:
    subprocess.run([sys.argv[1], str(fixture)], cwd=root, check=True)
finally:
    fixture.unlink()
