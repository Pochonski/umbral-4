-- Play Client, PC waiting lobby. Tests real keyboard bindings with VirtualInput.
local p=game.Players.LocalPlayer
local g=p.PlayerGui
local input=game:GetService("UserInputService")
local G=game:GetService("GuiService")
local v=assert(input:CreateVirtualInput())
local function click(b)
    local point=b.AbsolutePosition+b.AbsoluteSize/2+G:GetGuiInset()
    v:SendMousePosition(point);v:SendMouseButton(point,Enum.UserInputType.MouseButton1,true,0);task.wait(.03)
    v:SendMouseButton(point,Enum.UserInputType.MouseButton1,false,0);task.wait(.15)
end
local function text(fragment)
    for _,x in g.Umbral4.Panel:GetDescendants()do if x:IsA("TextLabel")and x.Text:find(fragment,1,true)then return true end end
end
local blocked={}
local function tap(key)
    local ok,reason=pcall(function()v:SendKey(true,key,false)end)
    if not ok then
        assert(tostring(reason):find("CoreGUI",1,true),tostring(reason))
        table.insert(blocked,key.Name);key=Enum.KeyCode["Keypad"..key.Name];v:SendKey(true,key,false)
    end
    task.wait(.03);v:SendKey(false,key,false);task.wait(.06)
end
if g.Umbral4.Panel.Visible then
    for _,x in g.Umbral4.Panel:GetDescendants()do if x:IsA("TextButton")and x.Text=="Volver"then click(x);break end end
end
local terminal=g.UmbralTerminal.ZonaSegura.Terminal
click(terminal.Modo.symbols);task.wait(1)
assert(terminal.Modo.symbols.BackgroundColor3.R>.9)
click(terminal.ComoJugar)
tap(Enum.KeyCode.One);tap(Enum.KeyCode.Three);tap(Enum.KeyCode.Backspace)
assert(text("! · ·"),"Physical key mapping or symbol backspace failed")
tap(Enum.KeyCode.Two);tap(Enum.KeyCode.Three)
assert(text("Código correcto")and text("! @ #"),"Three physical keys did not complete symbol code")
assert(input:GetFocusedTextBox()==nil)
return {human=false,virtualKeyboard=true,mainRowBlockedByVirtualInput=blocked,
    checks={"mode preference acknowledged","numeric keypad maps symbols without Shift",
    "Backspace removes a symbol","third symbol completes practice","no text focus or OS keyboard"},viewport=tostring(workspace.CurrentCamera.ViewportSize)}
