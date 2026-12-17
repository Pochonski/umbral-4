-- Requires the QA-only playing UI state. The real server is still waiting.
local P=game.Players.LocalPlayer
local g=P.PlayerGui
local U=game:GetService("UserInputService")
local G=game:GetService("GuiService")
local D=game:GetService("StudioDeviceSimulatorService")
local V=assert(U:CreateVirtualInput())
local function inset()
    return G:GetGuiInset()+Vector2.new(math.max(0,(D:GetResolutionAsync().X-workspace.CurrentCamera.ViewportSize.X)/2),0)
end
local function click(b)
    local p=b.AbsolutePosition+b.AbsoluteSize/2+inset()
    V:SendMousePosition(p);V:SendMouseButton(p,Enum.UserInputType.MouseButton1,true,0);task.wait(.03)
    V:SendMouseButton(p,Enum.UserInputType.MouseButton1,false,0);task.wait(.2)
end
local function drag(start,delta)
    task.wait(.25)
    local camera=workspace.CurrentCamera
    local before=camera.CFrame.LookVector
    start+=inset()
    V:SendMousePosition(start);V:SendMouseButton(start,Enum.UserInputType.MouseButton1,true,0)
    for i=1,8 do V:SendMousePosition(start+delta*i/8);task.wait(.025)end
    V:SendMouseButton(start+delta,Enum.UserInputType.MouseButton1,false,0);task.wait(.1)
    return math.deg(math.acos(math.clamp(before:Dot(camera.CFrame.LookVector),-1,1)))
end
assert(g.UmbralTouch.Mirar.Visible and g.TouchGui.TouchControlFrame.Visible)
local first=drag(Vector2.new(300,120),Vector2.new(40,0))
assert(first>10 and first<45,"Free-zone drag did not rotate predictably: "..first)
local before=workspace.CurrentCamera.CFrame.LookVector
click(g.UmbralTouch.Teclado.Digito1)
assert(before:Dot(workspace.CurrentCamera.CFrame.LookVector)>.99999,"Digit button also rotated camera")
local stick=g.TouchGui.TouchControlFrame.ThumbstickFrame
local angle=drag(stick.AbsolutePosition+stick.AbsoluteSize/2,Vector2.new(15,0))
assert(angle<.2,"Joystick region leaked into camera gesture")
local digit=g.UmbralTouch.Teclado.Digito1
local digitAngle=drag(digit.AbsolutePosition+digit.AbsoluteSize/2,Vector2.new(-30,0))
assert(digitAngle<.2,"A drag starting on a number claimed camera look")
local jump=g.TouchGui.TouchControlFrame.JumpButton
local jumpAngle=drag(jump.AbsolutePosition+jump.AbsoluteSize/2,Vector2.new(-15,0))
assert(jumpAngle<.2,"Jump region claimed camera look")
local crossingAngle=drag(digit.AbsolutePosition+Vector2.new(-24,20),Vector2.new(80,0))
assert(crossingAngle>25,"A look drag froze when crossing the number buttons")
click(g.UmbralTouch.Ajustes)
assert(g.Umbral4.Panel.Visible and P.Character.Humanoid.AutoRotate,"Opening settings did not restore native avatar state")
local settings=g.Umbral4.Panel.ZonaSegura.Contenido.Ajustes
local plus,back
for _,b in settings:GetChildren()do if b:IsA("TextButton")and b.Text=="+"and b.Position.Y.Offset==65 then plus=b end end
for _,b in g.Umbral4.Panel:GetDescendants()do if b:IsA("TextButton")and b.Text=="Volver"then back=b end end
click(assert(plus));click(assert(back))
local second=drag(Vector2.new(300,120),Vector2.new(40,0))
assert(second>first*1.05,"Increasing sensitivity did not increase actual camera rotation")
return {human=false,virtualPointer=true,physicalMultitouch=false,firstDegrees=first,increasedDegrees=second,
    joystickCameraLeakDegrees=angle,digitStartDegrees=digitAngle,jumpStartDegrees=jumpAngle,crossingDegrees=crossingAngle,
    checks={"free-zone camera gesture","digits do not rotate camera","native joystick region excludes look gestures",
    "number-button drag does not claim look","jump drag does not claim look","camera drag continues across controls",
    "settings restore AutoRotate","sensitivity increases actual rotation"}}
