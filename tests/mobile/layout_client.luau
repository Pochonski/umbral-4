-- Run in Play Client on an already selected phone. VirtualInput, never a human test.
local P=game.Players.LocalPlayer
local g=P.PlayerGui
local U=game:GetService("UserInputService")
local G=game:GetService("GuiService")
local D=game:GetService("StudioDeviceSimulatorService")
local V=assert(U:CreateVirtualInput())
local checks={}
local function pass(name) table.insert(checks,name) end
local function click(b)
    local viewport=workspace.CurrentCamera.ViewportSize
    local resolution=D:GetResolutionAsync()
    -- Studio's virtual pointer includes the horizontal device cutouts, whereas
    -- the live GUI positions omit them. Calibrated against fired InputActions.
    local inset=G:GetGuiInset()+Vector2.new(math.max(0,(resolution.X-viewport.X)/2),0)
    local point=b.AbsolutePosition+b.AbsoluteSize/2+inset
    V:SendMousePosition(point);V:SendMouseButton(point,Enum.UserInputType.MouseButton1,true,0)
    task.wait(.04);V:SendMouseButton(point,Enum.UserInputType.MouseButton1,false,0);task.wait(.14)
end
local function text(root,fragment)
    for _,i in root:GetDescendants() do if i:IsA("TextLabel") and i.Text:find(fragment,1,true) then return i end end
end
local function back()
    for _,i in g.Umbral4.Panel:GetDescendants() do if i:IsA("TextButton") and i.Text=="Volver" then click(i);return end end
    error("Missing Back")
end
local function auditButtons(root)
    local count=0
    for _,b in root:GetDescendants() do
        if not b:IsA("TextButton") then continue end
        local visible=true;local a=b
        while a and a~=root do if a:IsA("GuiObject") and not a.Visible then visible=false end;a=a.Parent end
        if visible then
            assert(b.AbsoluteSize.X>=43.9 and b.AbsoluteSize.Y>=43.9,"Small target: "..b:GetFullName().." "..tostring(b.AbsoluteSize))
            local screen=b:FindFirstAncestorWhichIsA("ScreenGui")
            local p,size=b.AbsolutePosition,b.AbsoluteSize
            assert(p.X>=-1 and p.Y>=-1 and p.X+size.X<=screen.AbsoluteSize.X+1 and p.Y+size.Y<=screen.AbsoluteSize.Y+1,
                "Outside safe area: "..b:GetFullName().." "..tostring(p).." "..tostring(size))
            count+=1
        end
    end
    return count
end
local old=g:FindFirstChild("UmbralMobileLayoutQA");if old then old:Destroy() end
if g.Umbral4.Panel.Visible then back() end
assert(U.PreferredInput==Enum.PreferredInput.Touch,"Not using Touch preferred input")
local terminal=g.UmbralTerminal.ZonaSegura.Terminal
assert(terminal.Jugar.Active and terminal.Jugar.Text=="Jugar")
auditButtons(terminal);pass("touch menu has active Play and 44px targets")
click(terminal.ComoJugar)
assert(g.Umbral4.Panel.Visible and g.UmbralTouch.Enabled)
assert(auditButtons(g.UmbralTouch.Teclado)==12)
local function key(name) click(g.UmbralTouch.Teclado[name]) end
key("Limpiar");key("Digito0");key("Digito3");key("Borrar")
assert(text(g.Umbral4.Panel,"0 · · ·"),"Erase lost leading zero")
for _,n in {"9","1","7"} do key("Digito"..n) end
assert(text(g.Umbral4.Panel,"Código correcto"),"On-screen bindings did not complete practice")
key("Limpiar");for _=1,4 do key("Digito1") end
assert(text(g.Umbral4.Panel,"Inténtalo otra vez"),"Wrong practice code did not report")
assert(U:GetFocusedTextBox()==nil,"Numeric pad opened a text keyboard")
pass("12 pad buttons, erase, clear, leading zero, correct and wrong code through InputBindings")
back();click(terminal.Ajustes)
assert(g.Umbral4.Panel.Visible);assert(not g.UmbralTouch.Enabled)
auditButtons(g.Umbral4.Panel);pass("touch settings and Back remain tappable; combat pad hidden")
back();click(terminal.Jugar);task.wait(1)
assert(terminal.Jugar.Text=="Salir de la cola","Touch ready failed")
click(terminal.Jugar);task.wait(1)
assert(terminal.Jugar.Text=="Jugar","Touch unready failed")
pass("production ready/unready through menu buttons")
-- UI fixture only: server state and combat remain unchanged.
local folder=Instance.new("Folder");folder.Name="UmbralMobileLayoutQA";folder.Parent=g
local module=P.PlayerScripts.UmbralClient.MapSelection
local vote=require(module).create(folder,function()return true end)
vote.resize(workspace.CurrentCamera.ViewportSize,true,g.Umbral4.AbsoluteSize)
vote.state({phase="voting",ready=true,vote={id=1,options={"puerto","invernadero"},counts={},selected=nil}})
task.wait(.2)
auditButtons(folder);pass("compact vote has two 44px vote buttons and reachable leave")
return {human=false,device=D:GetDeviceAsync(),preferred=tostring(U.PreferredInput),viewport=tostring(workspace.CurrentCamera.ViewportSize),
    safeSize=tostring(g.Umbral4.AbsoluteSize),checks=checks,virtualPointer=true,physicalMultitouch=false}
