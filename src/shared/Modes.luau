--!strict
local Modes = {}
local definitions = {
    numbers = {id="numbers", name="Números", length=4, alphabet="0123456789", example="0917"},
    symbols = {id="symbols", name="Símbolos", length=3, alphabet="ABCDE", example="ABC"},
}
local symbols = {A="!", B="@", C="#", D="$", E="%"}
Modes.order = {"numbers", "symbols"}
function Modes.valid(id: unknown): boolean return id=="numbers" or id=="symbols" end
function Modes.get(id: string?) return if id=="symbols" then definitions.symbols else definitions.numbers end
function Modes.capacity(id: string?): number local mode=Modes.get(id);return (#mode.alphabet) ^ mode.length end
function Modes.code(id: string?, ordinal: number): string
    local mode=Modes.get(id);local result="";local base=#mode.alphabet
    for _=1,mode.length do
        local digit=ordinal%base;result=mode.alphabet:sub(digit+1,digit+1)..result;ordinal=math.floor(ordinal/base)
    end
    return result
end
function Modes.validCode(value: unknown, id: string?): boolean
    local mode=Modes.get(id)
    if type(value)~="string" or #value~=mode.length then return false end
    for i=1,#value do if not mode.alphabet:find(value:sub(i,i),1,true) then return false end end
    return true
end
function Modes.keyToken(id: string?, key: string): string?
    if id~="symbols" then return if #key==1 and key:match("^[0-9]$") then key else nil end
    local index=tonumber(key)
    return if index and index>=1 and index<=5 and index%1==0 then ("ABCDE"):sub(index,index) else nil
end
function Modes.displayToken(id: string?, token: string): string
    return if id=="symbols" then (symbols[token] or "") else token
end
function Modes.displayCode(id: string?, code: string): string
    local result="";for i=1,#code do result..=Modes.displayToken(id,code:sub(i,i)) end;return result
end
function Modes.controlIds(id: string?): {string}
    return if id=="symbols" then {"1","2","3","4","5","erase","clear","menu","joystick","jump"}
        else {"1","2","3","4","5","6","7","8","9","erase","0","clear","menu","joystick","jump"}
end
function Modes.counts(choices: {string}): {[string]: number}
    local counts={numbers=0,symbols=0}
    for _,id in choices do if Modes.valid(id) then counts[id]+=1 end end
    return counts
end
function Modes.choose(choices: {string}, pick: (number,number)->number): string
    local counts=Modes.counts(choices)
    if counts.numbers>counts.symbols then return "numbers" end
    if counts.symbols>counts.numbers then return "symbols" end
    return Modes.order[pick(1,2)]
end
return Modes
