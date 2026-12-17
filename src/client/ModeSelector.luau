local Modes=require(game:GetService("ReplicatedStorage").UmbralShared.Modes)
local Selector={}
function Selector.create(parent)
    local frame=Instance.new("Frame");frame.Name="Modo";frame.BackgroundTransparency=1;frame.Parent=parent
    local buttons={}
    for index,id in Modes.order do
        local b=Instance.new("TextButton");b.Name=id;b.Font=Enum.Font.GothamBold;b.TextSize=14
        b.TextColor3=Color3.fromRGB(235,242,243);b.BorderSizePixel=0;b.AutoButtonColor=true;b.Parent=frame
        local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,5);c.Parent=b
        buttons[id]=b
    end
    local view={frame=frame,buttons=buttons}
    function view.resize(x,y,width,height)
        frame.Position=UDim2.fromOffset(x,y);frame.Size=UDim2.fromOffset(width,height)
        local w=(width-12)/2
        for index,id in Modes.order do buttons[id].Position=UDim2.fromOffset((index-1)*(w+12),0);buttons[id].Size=UDim2.fromOffset(w,height)end
    end
    function view.state(state)
        for _,id in Modes.order do
            local chosen=(state.selectedMode or "numbers")==id
            local count=if state.modeCounts then state.modeCounts[id] or 0 else 0
            local mode=Modes.get(id)
            buttons[id].Text=(if id=="numbers"then"1234 · "else Modes.displayCode(id,mode.example).." · ")..mode.name.."\n"..count..(if count==1 then" voto"else" votos")
            buttons[id].BackgroundColor3=if chosen then Color3.fromRGB(255,193,83)else Color3.fromRGB(29,45,57)
            buttons[id].TextColor3=if chosen then Color3.fromRGB(9,17,25)else Color3.fromRGB(235,242,243)
            buttons[id].Active=not state.participating
        end
    end
    return view
end
return Selector
