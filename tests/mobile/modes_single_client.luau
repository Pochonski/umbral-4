-- Actual one-client rounds, remotes and respawn. Config is QA-shortened to 14 seconds.
local P=game.Players.LocalPlayer
local g=P.PlayerGui
local net=game.ReplicatedStorage.UmbralNetwork
local U=game:GetService("UserInputService")
local G=game:GetService("GuiService")
local D=game:GetService("StudioDeviceSimulatorService")
local V=assert(U:CreateVirtualInput())
local latest,feedback
local report={human=false,actualClients=1,qaRoundSeconds=14,checks={},states={}}
_G.UmbralModesClientQA=report
local connection=net.Update.OnClientEvent:Connect(function(kind,state)
    if kind=="state"then latest=state;table.insert(report.states,{phase=state.phase,mode=state.modeId,life=state.lifeId,round=state.roundId})
    elseif kind=="feedback"then feedback=state end
end)
local function waitFor(name,fn,seconds)
    local finish=os.clock()+(seconds or 15)
    repeat local value=fn();if value then return value end;task.wait(.03)until os.clock()>finish
    error("Timeout "..name)
end
local function click(b)
    local pos=b.AbsolutePosition+b.AbsoluteSize/2+G:GetGuiInset()+Vector2.new(math.max(0,(D:GetResolutionAsync().X-workspace.CurrentCamera.ViewportSize.X)/2),0)
    V:SendMousePosition(pos);V:SendMouseButton(pos,Enum.UserInputType.MouseButton1,true,0);task.wait(.03)
    V:SendMouseButton(pos,Enum.UserInputType.MouseButton1,false,0);task.wait(.12)
end
local function pass(name)table.insert(report.checks,name)end
task.spawn(function()
    local ok,err=pcall(function()
        net.Request:FireServer("sync");waitFor("initial state",function()return latest end)
        local terminal=g.UmbralTerminal.ZonaSegura.Terminal
        click(terminal.Modo.symbols);waitFor("symbol preference",function()return latest.selectedMode=="symbols"end)
        click(terminal.Jugar)
        waitFor("live symbols",function()return latest.phase=="playing"and latest.status=="alive"and latest.modeId=="symbols"end,25)
        local firstLife=latest.lifeId
        waitFor("symbol UI ready",function()return g.UmbralTouch.Teclado.Digito1.Text=="!"and not g.UmbralTouch.Teclado.Digito9.Visible end)
        pass("real round begins in the voted symbol mode")
        waitFor("protection end",function()return workspace:GetServerTimeNow()>latest.protectedUntil+.1 end)
        click(g.UmbralTouch.Teclado.Digito1);click(g.UmbralTouch.Teclado.Digito2);click(g.UmbralTouch.Teclado.Digito3)
        waitFor("server code feedback",function()return feedback=="miss"end)
        pass("third on-screen symbol reaches real server and receives feedback")
        waitFor("real controlled death",function()return latest.status=="dead"end)
        waitFor("real respawn",function()return latest.status=="alive"and latest.lifeId>firstLife end)
        waitFor("renewed code marker",function()return (P.Character:GetAttribute("UmbralCodeRevision")or 0)>=2 end)
        pass("death and respawn renew life/code revision in the actual symbol round")
        waitFor("voting",function()return latest.phase=="voting"end,20)
        click(g.UmbralMapVote.ZonaSegura.Votacion.Modo.numbers)
        waitFor("number preference",function()return latest.selectedMode=="numbers"end)
        waitFor("next numeric round",function()return latest.phase=="playing"and latest.status=="alive"and latest.modeId=="numbers"end,20)
        waitFor("number UI ready",function()return g.UmbralTouch.Teclado.Digito9.Visible and g.UmbralTouch.Teclado.Digito1.Text=="1"end)
        assert(#workspace.UmbralWorld.ActiveArena:GetChildren()==1)
        pass("map vote accepts a new mode and next real round restores numeric controls")
        report.finalMode=latest.modeId;report.finalMap=latest.mapId;report.finalRound=latest.roundId
    end)
    report.ok=ok;report.error=if ok then nil else tostring(err);report.done=true;connection:Disconnect()
end)
return "One-client live mode-cycle test started asynchronously"
