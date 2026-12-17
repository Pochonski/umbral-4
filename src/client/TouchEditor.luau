local Modes=require(game:GetService("ReplicatedStorage").UmbralShared.Modes)
local Layout = require(script.Parent.TouchLayout)
local Editor = {}
function Editor.create(playerGui, onSave, onClose)
    local function make(className, parent, props)
        local item = Instance.new(className)
        for key, value in props do item[key] = value end
        item.Parent = parent; return item
    end
    local gui = make("ScreenGui", playerGui, {Name="UmbralControlEditor", ResetOnSpawn=false, DisplayOrder=40,
        ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets, ClipToDeviceSafeArea=true, Enabled=false})
    local area = make("Frame", gui, {Name="ZonaSegura", Size=UDim2.fromScale(1,1), BackgroundTransparency=.65,
        BackgroundColor3=Color3.fromRGB(11,23,33), Active=true})
    local panel = make("Frame", area, {Name="Herramientas", Position=UDim2.fromOffset(8,8),
        Size=UDim2.fromOffset(422,104), BackgroundColor3=Color3.fromRGB(20,36,47), BorderSizePixel=0, ZIndex=10})
    make("UICorner", panel, {CornerRadius=UDim.new(0,8)})
    local status = make("TextLabel", area, {Name="Ayuda", AnchorPoint=Vector2.new(.5,1), Position=UDim2.new(.5,0,1,-4),
        Size=UDim2.new(1,-16,0,22), BackgroundTransparency=1, Text="Toca un control y arrástralo. Ajustes de esta sesión.",
        TextColor3=Color3.new(1,1,1), TextSize=12, Font=Enum.Font.Gotham, ZIndex=10})
    local selectedText = make("TextLabel", panel, {Name="Seleccionado", Position=UDim2.fromOffset(8,54),
        Size=UDim2.fromOffset(128,44), BackgroundTransparency=1, TextColor3=Color3.new(1,1,1), TextSize=12, TextWrapped=true, ZIndex=11})
    local function button(name, text, x, y, w)
        local b=make("TextButton",panel,{Name=name,Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,44),
            Font=Enum.Font.GothamBold,TextSize=12,BackgroundColor3=Color3.fromRGB(44,65,78),TextColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=11})
        make("UICorner",b,{CornerRadius=UDim.new(0,5)}); return b
    end
    local save=button("Guardar","Guardar",8,6,86);save.BackgroundColor3=Color3.fromRGB(222,162,67)
    local cancel=button("Cancelar","Cancelar",100,6,86)
    local reset=button("Restablecer","Restablecer",192,6,108)
    local collapse=button("Panel","Ocultar panel",306,6,108)
    local smaller=button("Menor","− tamaño",142,54,64)
    local larger=button("Mayor","+ tamaño",212,54,64)
    local faint=button("Transparente","+ transp.",282,54,64)
    local solid=button("Opaco","− transp.",352,54,64)
    local reopen=make("TextButton",area,{Name="MostrarPanel",Text="Mostrar panel",AnchorPoint=Vector2.new(.5,0),
        Position=UDim2.new(.5,0,0,8),Size=UDim2.fromOffset(140,44),Visible=false,ZIndex=12,
        TextSize=13,Font=Enum.Font.GothamBold,BackgroundColor3=Color3.fromRGB(44,65,78),TextColor3=Color3.new(1,1,1)})
    local view={gui=gui, ghosts={}, controls={save=save,cancel=cancel,reset=reset,smaller=smaller,larger=larger,faint=faint,solid=solid}}
    local draft, selected, opened = nil, "1", false
    local modeId="numbers"
    local function dimensions() return area.AbsoluteSize.X, area.AbsoluteSize.Y end
    local function title(id)
        if #id==1 then local token=Modes.keyToken(modeId,id);return if token then Modes.displayToken(modeId,token)else id end
        return if id=="erase" then "BOR" elseif id=="clear" then "×" elseif id=="menu" then "MENÚ" elseif id=="joystick" then "JOYSTICK" elseif id=="jump" then "SALTO" else id end
    local function draw()
        if not draft then return end
        local w,h=dimensions()
        for id, b in view.ghosts do
            local x,y,bw,bh=Layout.rect(draft,id,w,h)
            b.Position=UDim2.fromOffset(x,y);b.Size=UDim2.fromOffset(bw,bh)
            b.Visible=#id~=1 or Modes.keyToken(modeId,id)~=nil
            b.Text=title(id)
            b.BackgroundTransparency=draft.opacity
            b.UIStroke.Color=if selected==id then Color3.fromRGB(255,194,86) else Color3.fromRGB(135,195,208)
            b.UIStroke.Thickness=if selected==id then 3 else 1
        end
        selectedText.Text=title(selected).." · "..math.round(draft.controls[selected].scale*100).." %\nTransp. "..math.round(draft.opacity*100).." %"
    end
    for _, id in Layout.ids do
        local b=make("TextButton",area,{Name="Control_"..id,Text=title(id),TextSize=if #id==1 then 28 else 11,
            Font=Enum.Font.GothamBold,BackgroundColor3=Color3.fromRGB(25,43,56),TextColor3=Color3.fromRGB(255,239,201),
            BorderSizePixel=0,ZIndex=3,AutoButtonColor=false})
        make("UICorner",b,{CornerRadius=UDim.new(0,if id=="joystick"or id=="jump"then 100 else 6)})
        make("UIStroke",b,{Color=Color3.fromRGB(135,195,208),Thickness=1})
        local drag=make("UIDragDetector",b,{BoundingUI=area})
        b.Activated:Connect(function() selected=id;draw() end)
        drag.DragStart:Connect(function() selected=id;draw() end)
        drag.DragEnd:Connect(function()
            if not draft then return end
            local w,h=dimensions();local p=b.AbsolutePosition-area.AbsolutePosition
            Layout.place(draft,id,p.X,p.Y,w,h);draw()
        end)
        view.ghosts[id]=b
    end
    local function close() opened=false;gui.Enabled=false;onClose() end
    function view.setMode(id)
        local nextId=Modes.get(id).id
        if modeId~=nextId then selected="1" end
        modeId=nextId
    end
    function view.open(profile) draft=Layout.copy(profile);opened=true;gui.Enabled=true;panel.Visible=true;reopen.Visible=false;draw() end
    function view.isOpen() return opened end
    function view.closeSilently() opened=false;gui.Enabled=false end
    smaller.Activated:Connect(function() draft.controls[selected].scale=math.max(.8,draft.controls[selected].scale-.1);draw() end)
    larger.Activated:Connect(function() draft.controls[selected].scale=math.min(1.8,draft.controls[selected].scale+.1);draw() end)
    faint.Activated:Connect(function() draft.opacity=math.min(.95,draft.opacity+.05);draw() end)
    solid.Activated:Connect(function() draft.opacity=math.max(.3,draft.opacity-.05);draw() end)
    reset.Activated:Connect(function() local w,h=dimensions();draft=Layout.defaults(w,h,modeId=="symbols");draw();status.Text="Diseño original restaurado. Pulsa Guardar para aplicarlo." end)
    save.Activated:Connect(function()
        local w,h=dimensions();local a,b=Layout.overlap(draft,w,h,Modes.controlIds(modeId))
        if a then status.Text="Separa "..title(a).." y "..title(b).." antes de guardar.";return end
        onSave(Layout.copy(draft));close()
    end)
    cancel.Activated:Connect(close)
    collapse.Activated:Connect(function()
        panel.Visible=false;reopen.Visible=true
    end)
    reopen.Activated:Connect(function()panel.Visible=true;reopen.Visible=false end)
    area:GetPropertyChangedSignal("AbsoluteSize"):Connect(draw)
    return view
end
return Editor
