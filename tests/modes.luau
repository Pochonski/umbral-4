local Modes=require("../src/shared/Modes")
local Rules=require("../src/shared/Rules")
local Buffer=require("../src/client/InputBuffer")
local Layout=require("../src/client/TouchLayout")
local total=0
local function test(name,fn)fn();total+=1;print("PASS "..name)end
test("two modes have distinct code lengths and closed alphabets",function()
    assert(Modes.get("numbers").length==4 and Modes.capacity("numbers")==10000)
    assert(Modes.get("symbols").length==3 and Modes.capacity("symbols")==125)
    assert(Modes.validCode("0917","numbers")and not Modes.validCode("ABC","numbers"))
    assert(Modes.validCode("ABC","symbols")and Modes.validCode("EEE","symbols"))
    for _,v in {"AB","ABCD","AB1","abc","!@#","АBC",123,false,{}}do assert(not Modes.validCode(v,"symbols"))end
end)
test("five symbols display and keyboard mappings are deterministic",function()
    assert(Modes.displayCode("symbols","ABCDE")=="!@#$%")
    for i,token in {"A","B","C","D","E"}do assert(Modes.keyToken("symbols",tostring(i))==token)end
    for _,key in {"0","6","7","8","9","A","12"}do assert(Modes.keyToken("symbols",key)==nil)end
end)
test("all 125 symbol combinations are generated including repeats",function()
    local used={}
    for i=0,124 do local c=Modes.code("symbols",i);assert(#c==3 and not used[c]);used[c]=true end
    assert(used.AAA and used.EEE and used.ABC)
end)
test("symbol pool recycles only retired strings after exhausting catalog",function()
    local p=Rules.newCodePool(125,function(n)return Modes.code("symbols",n)end)
    local values={}
    for _=1,125 do table.insert(values,assert(Rules.drawCode(p,function()return 0 end)))end
    assert(Rules.drawCode(p,function()return 0 end)==nil)
    Rules.releaseCode(p,values[10])
    assert(Rules.drawCode(p,function()return 0 end)==values[10])
end)
test("eight live symbol codes remain distinct across 1000 rotations",function()
    local p=Rules.newCodePool(125,function(n)return Modes.code("symbols",n)end)
    local active={}
    for i=1,8 do active[i]=assert(Rules.drawCode(p,function()return 0 end))end
    for step=1,1000 do
        local index=(step-1)%8+1;local old=active[index]
        local fresh=assert(Rules.drawCode(p,function()return 0 end));assert(fresh~=old)
        for _,value in active do assert(value~=fresh)end
        Rules.releaseCode(p,old);active[index]=fresh
    end
end)
test("code revision invalidates knowledge without changing either life",function()
    local g=Rules.observeCode(nil,7,2,3,true,1,10)
    assert(Rules.knowsCode(g,7,2,3,10)and not Rules.knowsCode(g,7,2,3,11))
    assert(Rules.observeCode(g,7,2,3,false,1,11)==nil)
end)
test("symbol entry submits on the third token and mode changes clear prefixes",function()
    local b=Buffer.new(2);Buffer.push(b,"0",0);Buffer.configure(b,3);assert(b.value=="")
    assert(select(2,Buffer.push(b,"A",1))==nil);Buffer.push(b,"B",1.1)
    assert(select(2,Buffer.push(b,"C",1.2))=="ABC"and b.value=="")
    Buffer.push(b,"A",2);Buffer.configure(b,4);assert(b.value==""and b.length==4)
end)
test("ready-player majority picks a single mode; ties use only catalog choices",function()
    assert(Modes.choose({"symbols","symbols","numbers"},function()error("No tie")end)=="symbols")
    assert(Modes.choose({"symbols","numbers"},function()return 1 end)=="numbers")
    assert(Modes.choose({"symbols","numbers"},function()return 2 end)=="symbols")
    assert(not Modes.valid("unknown")and not Modes.valid({}))
end)
test("compact symbol controls fit without invisible-key overlap",function()
    for _,size in {{667,317},{705,280},{750,324}}do
        local p=Layout.defaults(size[1],size[2],true)
        assert(not Layout.overlap(p,size[1],size[2],Modes.controlIds("symbols")))
    end
end)
print(("PASS %d mode regressions"):format(total))
