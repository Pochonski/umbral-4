-- Actual UI events through VirtualInput. No physical touch or multiplayer claim.
local P=game.Players.LocalPlayer
local g=P.PlayerGui
local D=game:GetService("StudioDeviceSimulatorService")
local G=game:GetService("GuiService")
local U=game:GetService("UserInputService")
local V=assert(U:CreateVirtualInput())
local checks={}
local function pass(name)table.insert(checks,name)end
local function point(b)
    local inset=G:GetGuiInset()+Vector2.new(math.max(0,(D:GetResolutionAsync().X-workspace.CurrentCamera.ViewportSize.X)/2),0)
    return b.AbsolutePosition+b.AbsoluteSize/2+inset
end
local function click(b)
    local p=point(b);V:SendMousePosition(p);V:SendMouseButton(p,Enum.UserInputType.MouseButton1,true,0)
    task.wait(.03);V:SendMouseButton(p,Enum.UserInputType.MouseButton1,false,0);task.wait(.15)
end
local function find(root,text)
    for _,v in root:GetDescendants()do if v:IsA("TextButton")and v.Text==text then return v end end
    error("Missing button "..text)
end
local terminal=g.UmbralTerminal.ZonaSegura.Terminal
click(terminal.Ajustes)
local settings=g.Umbral4.Panel.ZonaSegura.Contenido.Ajustes
local plus
for _,v in settings:GetChildren()do if v:IsA("TextButton")and v.Text=="+"and v.Position.Y.Offset==65 then plus=v end end
assert(plus and plus.Visible)
click(plus)
local found=false
for _,v in settings:GetChildren()do if v:IsA("TextLabel")and v.Text:find("115",1,true)then found=true end end
assert(found,"Touch sensitivity did not change")
pass("touch sensitivity setting changes to 115 percent")
click(find(settings,"Editar controles"))
local editor=g.UmbralControlEditor
assert(editor.Enabled)
local area=editor.ZonaSegura;local panel=area.Herramientas
local first=area.Control_1
local before=first.AbsolutePosition
local start=point(first)
V:SendMousePosition(start);V:SendMouseButton(start,Enum.UserInputType.MouseButton1,true,0)
for step=1,8 do V:SendMousePosition(start+Vector2.new(-8*step,2*step));task.wait(.025)end
V:SendMouseButton(start+Vector2.new(-64,16),Enum.UserInputType.MouseButton1,false,0);task.wait(.2)
assert((first.AbsolutePosition-before).Magnitude>40,"UIDragDetector did not move control")
local moved=first.AbsolutePosition
click(panel.Mayor)
assert(first.AbsoluteSize.X>56,"Selected control did not resize")
click(panel.Transparente)
assert(first.BackgroundTransparency>.8)
click(panel.Guardar)
assert(not editor.Enabled,"Non-overlapping edited layout did not save")
pass("individual control drags, resizes and saves with increased transparency")
click(find(settings,"Editar controles"));task.wait(.1)
assert((area.Control_1.AbsolutePosition-moved).Magnitude<5,"Saved control position was lost")
click(panel.Restablecer);click(panel.Cancelar)
click(find(settings,"Editar controles"));task.wait(.1)
assert((area.Control_1.AbsolutePosition-moved).Magnitude<5,"Cancel applied the reset")
pass("cancel discards draft changes without losing the saved layout")
click(panel.Restablecer);click(panel.Guardar)
assert(not editor.Enabled)
pass("restore defaults and save remain available")
click(find(settings,"Editar controles"))
local joystick=area.Control_joystick
click(joystick);click(panel.Mayor);click(panel.Guardar)
assert(not editor.Enabled)
local native=g.TouchGui.TouchControlFrame.ThumbstickFrame
assert(math.abs(native.AbsoluteSize.X-77)<1,"Native joystick size did not follow layout")
click(find(settings,"Editar controles"))
click(area.Control_jump);click(panel.Mayor);click(panel.Guardar)
assert(not editor.Enabled)
assert(math.abs(g.TouchGui.TouchControlFrame.JumpButton.AbsoluteSize.X-77)<1,"Native jump size did not follow layout")
pass("native joystick and jump sizes follow their saved editor controls")
click(find(settings,"Editar controles"));click(panel.Restablecer);click(panel.Guardar)
click(find(g.Umbral4.Panel,"Volver"))
return {checks=checks,device=D:GetDeviceAsync(),human=false,virtualPointer=true,physicalMultitouch=false}
