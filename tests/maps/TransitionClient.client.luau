-- QA only: observe production state/rendering, never override combat decisions.
local P=game.Players.LocalPlayer
local R=game.ReplicatedStorage
local Run=game:GetService("RunService")
local network=R:WaitForChild("UmbralNetwork")
local bridge=R:WaitForChild("UmbralQA"):WaitForChild("MapBridge")
local state
local aliveAt=math.huge
local report={human=false,rounds={},errors={},echoMs={},frames=0,enabledPlateFrames=0,transitionFrameMs={},results={},voteClicks={},attackFeedbackMs={}}
local tagged=setmetatable({},{__mode="k"})
local lastCharacter
local echoes={}
local savedPreviews,partialPreviews,attackStarted
local virtual=assert(game:GetService("UserInputService"):CreateVirtualInput())
local mobile=workspace:GetAttribute("UmbralMobileQA")==true
local mobileKeys=0
local function clickMobile(button)
    assert(game:GetService("UserInputService").PreferredInput==Enum.PreferredInput.Touch,"Select iPhone 7 device emulator in EACH test client before running mobile QA")
    local inset=game:GetService("GuiService"):GetGuiInset()
    -- This integration preset is iPhone 7, whose viewport has no camera cutout.
    local p=button.AbsolutePosition+button.AbsoluteSize/2+inset
    virtual:SendMousePosition(p);virtual:SendMouseButton(p,Enum.UserInputType.MouseButton1,true,0)
    task.wait(.05);virtual:SendMouseButton(p,Enum.UserInputType.MouseButton1,false,0);task.wait(.08)
end
local function previewMode(mode)
    if partialPreviews then partialPreviews:Destroy();partialPreviews=nil end
    if savedPreviews then savedPreviews.Parent=R;savedPreviews=nil end
    if mode~="complete" then
        savedPreviews=R.UmbralMapPreviews;savedPreviews.Parent=nil
        if mode=="partial" then
            partialPreviews=Instance.new("Folder");partialPreviews.Name="UmbralMapPreviews"
            for _,model in savedPreviews:GetChildren() do
                local partial=Instance.new("Model");partial.Name=model.Name
                model.PreviewPartCount:Clone().Parent=partial;partial.Parent=partialPreviews
            end
            partialPreviews.Parent=R
        end
    end
    bridge:FireServer("previewReady",mode)
end
local function fault(value)
    if #report.errors<12 and not table.find(report.errors,value) then table.insert(report.errors,value) end
end
network.Update.OnClientEvent:Connect(function(kind,...)
    if kind=="state" then
        local nextState=...
        if nextState.status=="alive" and (not state or state.status~="alive" or state.lifeId~=nextState.lifeId) then
            aliveAt=workspace:GetServerTimeNow()
        end
        state=nextState
        if state.phase=="results" then
            local mapId=state.mapId
            task.defer(function()
                local expected
                for _,entry in require(R.UmbralShared.Maps) do if entry.id==mapId then expected=string.upper(entry.name) end end
                local label=P.PlayerGui.Umbral4.Resultados.Tabla:FindFirstChild("NombreMapa")
                if not label or label.Text~=expected then fault("results heading differs from catalog for "..mapId)
                else report.results[mapId]=label.Text end
            end)
        end
        if state.phase=="playing" and state.status=="alive" and not report.rounds[tostring(state.roundId)] then
            report.rounds[tostring(state.roundId)]={mapId=state.mapId,revision=state.mapRevision,stateAt=workspace:GetServerTimeNow(),
                previousCharacter=lastCharacter}
        end
        bridge:FireServer("state",state)
    elseif kind=="plates" then
        local round,life,updates,reset=...
        -- The observer must not treat intentionally injected stale packets as grants.
        if state and state.roundId==round and state.lifeId==life and state.phase=="playing" and state.status=="alive" then
            bridge:FireServer("plates",updates,reset)
        end
    elseif kind=="feedback" then
        local result=...
        if result=="hit" and attackStarted then table.insert(report.attackFeedbackMs,(os.clock()-attackStarted)*1000);attackStarted=nil end
        bridge:FireServer("feedback",...)
    end
end)
Run.PreRender:Connect(function(dt)
    if not state then return end
    report.frames+=1
    local active=workspace.UmbralWorld:FindFirstChild("ActiveArena")
    local consistent=active and active:GetAttribute("Revision")==state.mapRevision and #active:GetChildren()==1
    local now=workspace:GetServerTimeNow()
    local row=report.rounds[tostring(state.roundId)]
    if (state.phase=="voting" or state.phase=="countdown" or (row and now-row.stateAt<2)) and #report.transitionFrameMs<6000 then
        table.insert(report.transitionFrameMs,dt*1000)
    end
    local plates=workspace:FindFirstChild("UmbralLocalPlates")
    local enabled=0
    if plates then
        for _,part in plates:GetChildren() do
            tagged[part]=tagged[part] or {round=state.roundId,revision=state.mapRevision}
            local gui=part:FindFirstChildOfClass("BillboardGui")
            local label=gui and gui:FindFirstChildOfClass("TextLabel")
            if label and label.Text=="QA-OLD" then fault("old round packet created a plate") end
            if gui and gui.Enabled then
                enabled+=1
                if state.phase~="playing" or state.status~="alive" or not consistent then fault("plate enabled outside consistent live state") end
                if tagged[part].round~=state.roundId or tagged[part].revision~=state.mapRevision then fault("previous generation plate enabled") end
            end
        end
    end
    if enabled>0 then report.enabledPlateFrames+=1 end
    if row and state.phase=="playing" and state.status=="alive" and consistent then
        local model=active:FindFirstChildWhichIsA("Model")
        local bounds=model and model:FindFirstChild("PlayableBounds")
        local spawns=model and model:FindFirstChild("Spawns")
        local character=P.Character;local root=character and character:FindFirstChild("HumanoidRootPart")
        local inside=false
        if bounds and root then
            local pos=bounds.CFrame:PointToObjectSpace(root.Position);local half=bounds.Size*.5
            inside=math.abs(pos.X)<=half.X and math.abs(pos.Y)<=half.Y and math.abs(pos.Z)<=half.Z
        end
        if bounds and spawns and #spawns:GetChildren()==12 and inside and character~=row.previousCharacter
            and (not row.previousCharacter or row.previousCharacter.Parent==nil) then
            if not row.convergedAfterMs then
                row.convergedAfterMs=(now-row.stateAt)*1000
                row.activeModels=#active:GetChildren();row.spawnCount=#spawns:GetChildren()
                row.viewport=tostring(workspace.CurrentCamera.ViewportSize)
                row.previousCharacterRemoved=not row.previousCharacter or row.previousCharacter.Parent==nil
                lastCharacter=character
            end
        elseif now-aliveAt>2 then
            fault("round "..state.roundId.." not converged after two seconds")
        end
        if row.convergedAfterMs and row.previousCharacter and row.previousCharacter.Parent and now-row.stateAt>2 then
            fault("old avatar still exists in round "..state.roundId)
        end
    end
end)
bridge.OnClientEvent:Connect(function(action,value)
    if action=="ready" then
        if mobile then
            clickMobile(P.PlayerGui.UmbralTerminal.ZonaSegura.Terminal.Jugar)
        else network.Request:FireServer("ready",true) end
    elseif action=="vote" then network.Request:FireServer("vote",state.vote.id,value)
    elseif action=="previewMode" then previewMode(value)
    elseif action=="voteButton" then
        local index=assert(table.find(state.vote.options,value.id))
        local card=P.PlayerGui.UmbralMapVote.ZonaSegura.Votacion["Opcion"..index]
        local loading=false
        for _,x in card:GetChildren() do if x:IsA("TextLabel") and x.Text=="Preparando vista…" and x.Visible then loading=true end end
        assert(card.Votar.Active and (not value.expectLoading or loading),"Expected an active loading vote card")
        local position=card.Votar.AbsolutePosition+card.Votar.AbsoluteSize/2+game:GetService("GuiService"):GetGuiInset()
        virtual:SendMousePosition(position);virtual:SendMouseButton(position,Enum.UserInputType.MouseButton1,true,0)
        task.wait(.05);virtual:SendMouseButton(position,Enum.UserInputType.MouseButton1,false,0)
        table.insert(report.voteClicks,{mapId=value.id,loading=loading,round=state.roundId})
    elseif action=="aim" then
        local opponent=game.Players:GetPlayerByUserId(value)
        local camera=workspace.CurrentCamera;camera.CameraType=Enum.CameraType.Scriptable
        camera.CFrame=CFrame.lookAt(P.Character.Head.Position,opponent.Character.Head.Position)
    elseif action=="staleAttack" then network.SubmitCode:FireServer(value.round,value.life,value.code)
    elseif action=="attack" then
        attackStarted=os.clock()
        if mobile then
            local touch=P.PlayerGui.UmbralTouch
            assert(touch.Enabled and touch.Teclado.Visible,"Live numeric pad missing")
            for i=1,#value do
                local key=touch.Teclado["Digito"..value:sub(i,i)]
                assert(key.Active and key.Interactable,"Live digit disabled")
                clickMobile(key);mobileKeys+=1
            end
        else network.SubmitCode:FireServer(state.roundId,state.lifeId,value) end
    elseif action=="echo" then
        if echoes[value] then table.insert(report.echoMs,(os.clock()-echoes[value])*1000);echoes[value]=nil end
    elseif action=="measureEcho" then
        task.spawn(function()
            for i=1,8 do
                local seq=tostring(os.clock())..":"..i;echoes[seq]=os.clock();bridge:FireServer("echo",seq);task.wait(.3)
            end
        end)
    elseif action=="report" then
        local result={human=false,mobile=mobile,mobileKeys=mobileKeys,preferred=tostring(game:GetService("UserInputService").PreferredInput),errors=report.errors,frames=report.frames,enabledPlateFrames=report.enabledPlateFrames,echoMs=report.echoMs,rounds={},results=report.results,voteClicks=report.voteClicks,attackFeedbackMs=report.attackFeedbackMs}
        for key,row in report.rounds do
            local clean=table.clone(row);clean.previousCharacter=nil;result.rounds[key]=clean
        end
        table.sort(report.transitionFrameMs)
        result.transitionFrames=#report.transitionFrameMs
        result.transitionFrameP95Ms=report.transitionFrameMs[math.ceil(#report.transitionFrameMs*.95)]
        bridge:FireServer("report",result)
    end
end)
network.Request:FireServer("sync")
if mobile then
    -- Multiplayer windows do not inherit the host's device preset. Let the
    -- operator/MCP select iPhone 7 in EACH child window before starting rounds.
    task.spawn(function()
        local deadline=os.clock()+60
        repeat
            if game:GetService("UserInputService").PreferredInput==Enum.PreferredInput.Touch then
                bridge:FireServer("initialized");return
            end
            task.wait(.1)
        until os.clock()>deadline
        fault("Mobile QA was not configured: select iPhone 7 in each client within 60 seconds")
    end)
else bridge:FireServer("initialized") end
