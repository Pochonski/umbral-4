-- First-person touch look uses a GUI gesture surface. Native movement/jump stay native.
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Layout = require(script.Parent.TouchLayout)
local TouchCamera = {}
function TouchCamera.create(player, zone)
    local view = {enabled = false, sensitivity = 1}
    local tracked, previous, mouse
    local yaw, pitch = 0, 0
    local character, humanoid, previousAutoRotate
    local partConnection
    local hidden = {}
    local function release() tracked, previous, mouse = nil, nil, false end
    local function restore()
        if partConnection then partConnection:Disconnect();partConnection=nil end
        if humanoid and humanoid.Parent then humanoid.AutoRotate = previousAutoRotate end
        for part, amount in hidden do if part.Parent then part.LocalTransparencyModifier = amount end end
        table.clear(hidden); character, humanoid = nil, nil
    end
    function view.setEnabled(enabled)
        if enabled == view.enabled then return end
        view.enabled = enabled; release()
        zone.Visible = enabled
        if not enabled then restore() end
    end
    function view.setSensitivity(value) view.sensitivity = math.clamp(value, .25, 2) end
    zone.InputBegan:Connect(function(input)
        if not view.enabled or tracked then return end
        if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        tracked, previous = input, Vector2.new(input.Position.X, input.Position.Y)
        mouse = input.UserInputType == Enum.UserInputType.MouseButton1
    end)
    Input.InputChanged:Connect(function(input)
        if not view.enabled or not tracked then return end
        if input ~= tracked and not (mouse and input.UserInputType == Enum.UserInputType.MouseMovement) then return end
        local position = Vector2.new(input.Position.X, input.Position.Y)
        local delta = position - previous; previous = position
        local camera = workspace.CurrentCamera
        if camera then yaw, pitch = Layout.rotate(yaw, pitch, delta.X, delta.Y,
            math.min(camera.ViewportSize.X, camera.ViewportSize.Y), view.sensitivity) end
    end)
    Input.InputEnded:Connect(function(input) if input == tracked then release() end end)
    Input.WindowFocusReleased:Connect(release)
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
