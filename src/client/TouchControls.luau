local Modes=require(game:GetService("ReplicatedStorage").UmbralShared.Modes)
-- Number controls and layout adapter; joystick and jump remain Roblox controls.
local Layout = require(script.Parent.TouchLayout)
local Editor = require(script.Parent.TouchEditor)
local TouchControls = {}

function TouchControls.create(playerGui)
    local function make(className, parent, props)
        local item = Instance.new(className)
        for key, value in props do item[key] = value end
        item.Parent = parent
        return item
    end
    local gui = make("ScreenGui", playerGui, {
        Name = "UmbralTouch", ResetOnSpawn = false, DisplayOrder = 12,
        ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
        SafeAreaCompatibility = Enum.SafeAreaCompatibility.None,
        ClipToDeviceSafeArea = true, Enabled = false,
    })
    local pad = make("Frame", gui, {
        Name = "Teclado", Position = UDim2.fromScale(0, 0),
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2,
    })
    local digits = {}
    local function key(name, text, column, row)
        local b = make("TextButton", pad, {
            Name = name, Text = text, Position = UDim2.fromOffset(column * 55, row * 48),
            Size = UDim2.fromOffset(56, 46), Font = Enum.Font.GothamBold, TextSize = 28, ZIndex = 3,
            BackgroundColor3 = Color3.fromRGB(25, 43, 56), BackgroundTransparency = .8,
            TextColor3 = Color3.fromRGB(245, 239, 217), TextStrokeTransparency = .45, TextStrokeColor3 = Color3.new(0,0,0), BorderSizePixel = 0,
            AutoButtonColor = true, Active = true,
        })
        make("UICorner", b, {CornerRadius = UDim.new(0, 6)})
        make("UIStroke", b, {Color = Color3.fromRGB(157, 187, 201), Transparency = .56})
        return b
    end
    for digit = 1, 9 do
        digits[tostring(digit)] = key("Digito" .. digit, tostring(digit), (digit-1)%3, math.floor((digit-1)/3))
    end
    local erase = key("Borrar", "BOR", 0, 3)
    erase.TextSize = 13
    digits["0"] = key("Digito0", "0", 1, 3)
    local clear = key("Limpiar", "×", 2, 3)
    local settings = make("TextButton", gui, {
        Name = "Ajustes", Text = "MENÚ", AnchorPoint = Vector2.new(0, 0),
        Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(48, 44),
        Font = Enum.Font.GothamBold, TextSize = 11, BorderSizePixel = 0,
        BackgroundColor3 = Color3.fromRGB(17, 31, 43), BackgroundTransparency = .8, ZIndex = 3, TextColor3 = Color3.fromRGB(255, 193, 83),
    })
    make("UICorner", settings, {CornerRadius = UDim.new(0, 6)})
    local lookZone = make("Frame", gui, {Name="Mirar", Size=UDim2.fromScale(1,1), BackgroundTransparency=1,
        Active=false, Visible=false, ZIndex=1})
    local view = {gui = gui, pad = pad, digits = digits, erase = erase, clear = clear, settings = settings, lookZone=lookZone}
    local profile, practiceMode, nativeVisible = nil, false, false
    local previousWidth, previousHeight
    local modeId="numbers"
    local profiles={}
    local controls={erase=erase,clear=clear,menu=settings}
    for id, b in digits do controls[id]=b end
    local function safeGui() return playerGui:FindFirstChild("Umbral4") or gui end
    local function dimensions() local size=safeGui().AbsoluteSize;return size.X,size.Y end
    local function nativeButton(id)
        local native=playerGui:FindFirstChild("TouchGui")
        local frame=native and native:FindFirstChild("TouchControlFrame")
        return frame and frame:FindFirstChild(if id=="joystick"then"ThumbstickFrame"else"JumpButton"),native,frame
    end
    local function arrange()
        local w,h=dimensions();if w<100 or h<100 then return end
        if not profile then
            if not gui.Enabled then return end
            profile=Layout.defaults(w,h,modeId=="symbols")
        end
        if previousWidth and (w~=previousWidth or h~=previousHeight) and Layout.overlap(profile,w,h,Modes.controlIds(modeId)) then
            local opacity=profile.opacity
            profile=Layout.defaults(w,h,modeId=="symbols");profile.opacity=opacity
        end
        previousWidth,previousHeight=w,h
        local active=profile
        if practiceMode then
            active=Layout.defaults(w,h,modeId=="symbols")
            for index,id in {"1","2","3","4","5","6","7","8","9","erase","0","clear"}do
                Layout.place(active,id,w-184+(index-1)%3*61,math.max(8,h-(if modeId=="symbols"then 155 else 206))+math.floor((index-1)/3)*51,w,h)
            end
        end
        for id,b in controls do
            local x,y,bw,bh=Layout.rect(active,id,w,h)
            b.Position=UDim2.fromOffset(x,y);b.Size=UDim2.fromOffset(bw,bh)
            if #id==1 then
                local token=Modes.keyToken(modeId,id)
                b.Visible=token~=nil
                b.Text=if token then Modes.displayToken(modeId,token)else""
            end
            b.BackgroundTransparency=profile.opacity
            if #id==1 then b.TextSize=math.clamp(28*active.controls[id].scale,24,44) end
        end
        for _,id in {"joystick","jump"}do
            local b,native,frame=nativeButton(id)
            if b then
                native.DisplayOrder=gui.DisplayOrder+1
                frame.Visible=nativeVisible and not view.editor.isOpen()
                local x,y,bw=Layout.rect(profile,id,w,h)
                local scale=b:FindFirstChild("UmbralScale")or make("UIScale",b,{Name="UmbralScale"})
                scale.Scale=bw/70
                local desired=safeGui().AbsolutePosition+Vector2.new(x,y)-b.Parent.AbsolutePosition
                b.Position=UDim2.fromOffset(desired.X,desired.Y)
                if b:IsA("ImageButton") then b.ImageTransparency=profile.opacity end
                for _,image in b:GetDescendants()do
                    if image:IsA("ImageLabel")or image:IsA("ImageButton")then image.ImageTransparency=profile.opacity end
                end
            end
        end
    end
    view.editor=Editor.create(playerGui,function(nextProfile)profile=nextProfile;arrange()end,function()
        if view.onEditClosed then view.onEditClosed()end
    end)
    function view.mode(id)
        local nextId=Modes.get(id).id
        if nextId~=modeId then
            if profile then profiles[modeId]=profile end
            modeId=nextId;profile=profiles[modeId];previousWidth,previousHeight=-1,-1
        end
        view.editor.setMode(modeId)
        for key,b in digits do
            local token=Modes.keyToken(modeId,key)
            b.Visible=token~=nil;b.Text=if token then Modes.displayToken(modeId,token)else""
        end
        arrange()
    end
    function view.openEditor()
        if not profile then local w,h=dimensions();profile=Layout.defaults(w,h,modeId=="symbols")end
        view.editor.open(profile);arrange()
    end
    function view.getProfile() return profile and Layout.copy(profile)end
    function view.setProfile(nextProfile)profile=Layout.copy(nextProfile);arrange()end
    function view.state(touch, alive, practice, blocked)
        gui.Enabled=touch and (alive or practice)
        pad.Visible=alive or practice
        settings.Visible=alive and not practice
        nativeVisible=touch and alive and not practice
        if practiceMode~=practice then practiceMode=practice;arrange()end
        for _,child in pad:GetChildren()do
            if child:IsA("TextButton")then
                child.Active=not blocked;child.Interactable=not blocked
                child.TextTransparency=if blocked then .55 else 0
            end
        end
        -- Native controls can be recreated when a player respawns or switches input mode.
        arrange()
    end
    function view.resize(practice)practiceMode=practice;arrange()end
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrange)
    playerGui.DescendantAdded:Connect(function(item)
        if item.Name=="ThumbstickFrame"or item.Name=="JumpButton"then task.defer(arrange)end
    end)
    return view
end
return TouchControls
