-- Run via MCP in Play Server of the short QA configuration, never production.
local p=game.Players:GetPlayers()[1]or game.Players.PlayerAdded:Wait()
local network=game.ReplicatedStorage:WaitForChild("UmbralNetwork")
local rules=require(game.ReplicatedStorage.UmbralShared.Rules)
local config=require(game.ReplicatedStorage.UmbralShared.Config)
assert(config.MinPlayers==1 and config.RoundDuration==14,"Use the isolated short QA configuration")
local report={draws={},submits={},forcedDeath=false}
local probe=Instance.new("Folder");probe.Name="UmbralQAModeProbe";probe.Parent=game.ReplicatedStorage
local function publish()probe:SetAttribute("Report",game:GetService("HttpService"):JSONEncode(report))end
publish()
local draw=rules.drawCode
rules.drawCode=function(pool,pick)
    local code=draw(pool,pick)
    table.insert(report.draws,{length=code and #code,capacity=pool.capacity,code=code});publish()
    return code
end
network.SubmitCode.OnServerEvent:Connect(function(player,round,life,code)
    table.insert(report.submits,{length=type(code)=="string"and #code or 0,round=round,life=life});publish()
end)
task.spawn(function()
    local deadline=os.clock()+30
    repeat
        local c=p.Character
        if c and c:GetAttribute("UmbralLifeId")==1 and #report.draws>0 then
            task.wait(4)
            if p.Character==c then c.Humanoid.Health=0;report.forcedDeath=true;publish()end
            return
        end
        task.wait(.05)
    until os.clock()>deadline
end)
return "Single-client QA monitoring started; one controlled death scheduled"
