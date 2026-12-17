-- Execute from a fresh waiting lobby. GUI/VirtualInput, not physical touch.
local P=game.Players.LocalPlayer
local g=P.PlayerGui
local U=game:GetService("UserInputService")
local G=game:GetService("GuiService")
local D=game:GetService("StudioDeviceSimulatorService")
local V=assert(U:CreateVirtualInput())
local checks={}
local function pass(name)table.insert(checks,name)end
local function click(b)
    local viewport=workspace.CurrentCamera.ViewportSize
    local resolution=D:GetResolutionAsync()
    local p=b.AbsolutePosition+b.AbsoluteSize/2+G:GetGuiInset()+Vector2.new(math.max(0,(resolution.X-viewport.X)/2),0)
    V:SendMousePosition(p);V:SendMouseButton(p,Enum.UserInputType.MouseButton1,true,0);task.wait(.03)
    V:SendMouseButton(p,Enum.UserInputType.MouseButton1,false,0);task.wait(.15)
end
local function find(root,text)
    for _,v in root:GetDescendants()do if v:IsA("TextButton")and v.Text==text then return v end end
    error("Missing "..text)
end
local function text(root,fragment)
    for _,v in root:GetDescendants()do if v:IsA("TextLabel")and v.Text:find(fragment,1,true)then return v end end
end
local terminal=g.UmbralTerminal.ZonaSegura.Terminal
for _,b in {terminal.Modo.numbers,terminal.Modo.symbols}do
    assert(b.AbsoluteSize.Y>=43.9 and b.AbsoluteSize.X>=43.9,"Small mode target")
end
click(terminal.Modo.symbols);task.wait(1)
assert(terminal.Modo.symbols.BackgroundColor3.R>.9,"Server mode choice did not return to UI")
pass("symbol preference reaches server and updates selector")
click(terminal.ComoJugar)
local pad=g.UmbralTouch.Teclado
assert(pad.Digito1.Text=="!"and pad.Digito2.Text=="@"and pad.Digito3.Text=="#"and pad.Digito4.Text=="$"and pad.Digito5.Text=="%")
for _,d in {"0","6","7","8","9"}do assert(not pad["Digito"..d].Visible)end
click(pad.Digito1);click(pad.Digito3);click(pad.Borrar)
assert(text(g.Umbral4.Panel,"! · ·"),"Symbol erase failed")
click(pad.Digito2);click(pad.Digito3)
assert(text(g.Umbral4.Panel,"Código correcto"),"Three symbol buttons did not complete practice")
assert(U:GetFocusedTextBox()==nil)
pass("five symbols, three-token practice, erase and no OS keyboard")
click(find(g.Umbral4.Panel,"Volver"));click(terminal.Ajustes);click(find(g.Umbral4.Panel,"Editar controles"))
local area=g.UmbralControlEditor.ZonaSegura
assert(not area.Control_0.Visible and not area.Control_9.Visible and area.Control_1.Text=="!","Editor did not use selected symbol mode")
click(area.Herramientas.Cancelar);click(find(g.Umbral4.Panel,"Volver"))
pass("editor follows the selected lobby mode")
click(terminal.Modo.numbers);task.wait(1);click(terminal.ComoJugar)
assert(pad.Digito0.Visible and pad.Digito9.Visible and pad.Digito1.Text=="1")
click(pad.Limpiar)
for _,d in {"0","9","1","7"}do click(pad["Digito"..d])end
assert(text(g.Umbral4.Panel,"Código correcto"))
click(find(g.Umbral4.Panel,"Volver"))
pass("return to numbers restores four-digit entry and all buttons")
return {checks=checks,human=false,virtualPointer=true,physicalMultitouch=false,
    viewport=tostring(workspace.CurrentCamera.ViewportSize),safe=tostring(g.Umbral4.AbsoluteSize),device=D:GetDeviceAsync()}
