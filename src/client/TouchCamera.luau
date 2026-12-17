-- First-person touch look uses a GUI gesture surface. Native movement/jump stay native.
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Layout = require(script.Parent.TouchLayout)
local TouchLook = require(script.Parent.TouchLook)
local TouchCamera = {}
function TouchCamera.create(player, zone)
    local view = {enabled = false, sensitivity = 1}
    local yaw, pitch = 0, 0
    local character, humanoid, previousAutoRotate
    local partConnection
    local hidden = {}
    local playerGui = player:WaitForChild("PlayerGui")
    local gesture = TouchLook.create(Input, function(pointer, processed)
        if processed or GuiService.MenuIsOpen or Input:GetFocusedTextBox() then return false end
        local point=pointer.Position
        -- Hit-test the start, not the whole drag. This also catches custom positions
        -- and native joystick/jump frames when Roblox reports processed=false.
        for _, item in playerGui:GetGuiObjectsAtPosition(point.X,point.Y) do
            if item:IsA("GuiButton") or item:IsA("TextBox") or (item.Active and item~=zone) then return false end
        end
        return true
    end, function(dx,dy)
        local camera=workspace.CurrentCamera
        if camera then yaw,pitch=Layout.rotate(yaw,pitch,dx,dy,
            math.min(camera.ViewportSize.X,camera.ViewportSize.Y),view.sensitivity) end
    end, {mouseButton=Enum.UserInputType.MouseButton1,mouseMovement=Enum.UserInputType.MouseMovement})
    local function restore()
        if partConnection then partConnection:Disconnect();partConnection=nil end
        if humanoid and humanoid.Parent then humanoid.AutoRotate = previousAutoRotate end
        for part, amount in hidden do if part.Parent then part.LocalTransparencyModifier = amount end end
        table.clear(hidden); character, humanoid = nil, nil
    end
    function view.setEnabled(enabled)
        if enabled == view.enabled then return end
        view.enabled = enabled; gesture.setEnabled(enabled)
        zone.Visible = enabled
        if not enabled then restore() end
    end
    function view.setSensitivity(value) view.sensitivity = math.clamp(value, .25, 2) end
    RunService:BindToRenderStep("UmbralTouchCamera", Enum.RenderPriority.Camera.Value + 1, function()
        if not view.enabled then return end
        local camera, model = workspace.CurrentCamera, player.Character
        local root = model and model:FindFirstChild("HumanoidRootPart")
        local head = model and model:FindFirstChild("Head")
        if not camera or not root or not head then return end
        if model ~= character then
            local nextHumanoid = model:FindFirstChildOfClass("Humanoid")
            if not nextHumanoid then return end
            restore(); character = model; humanoid = nextHumanoid
            previousAutoRotate = humanoid.AutoRotate; humanoid.AutoRotate = false
            local look = root.CFrame.LookVector
            yaw, pitch = math.atan2(-look.X, -look.Z), 0
            for _, part in model:GetDescendants() do
                if part:IsA("BasePart") then hidden[part] = part.LocalTransparencyModifier; part.LocalTransparencyModifier = 1 end
            end
            partConnection=model.DescendantAdded:Connect(function(part)
                if part:IsA("BasePart")then hidden[part]=part.LocalTransparencyModifier;part.LocalTransparencyModifier=1 end
            end)
        end
        camera.CameraType = Enum.CameraType.Scriptable
        root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
        camera.CFrame = CFrame.new(head.Position) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
        camera.Focus = camera.CFrame * CFrame.new(0, 0, -12)
    end)
    return view
end
return TouchCamera
