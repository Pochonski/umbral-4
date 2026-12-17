-- Edit-mode engine regression. Uses production constructor/render code, real
-- BillboardGui, models, camera projection and raycasts. Players/transport are fixtures.
local storage = game:GetService("ServerStorage")
assert(not workspace:FindFirstChild("UmbralQAReadHide"), "Previous fixture needs cleanup")
local fixture = Instance.new("Folder")
fixture.Name = "UmbralQAReadHide"
fixture.Parent = workspace
local shared = game.ReplicatedStorage.UmbralShared:Clone()
shared.Name = "Shared"
shared.Parent = fixture
local map = Instance.new("Folder")
map.Name = "Map"; map:SetAttribute("Revision", 1); map.Parent = fixture
local arena = Instance.new("Folder"); arena.Name = "Arena"; arena.Parent = map
local plates = Instance.new("Folder"); plates.Name = "Plates"; plates.Parent = fixture
local function avatar(name, position)
    local model = Instance.new("Model"); model.Name = name
    for _, spec in {{"Head", Vector3.new(2, 1, 1), Vector3.zero},
        {"HumanoidRootPart", Vector3.new(2, 2, 1), Vector3.new(0, -1.5, 0)}} do
        local p = Instance.new("Part"); p.Name = spec[1]; p.Size = spec[2]
        p.Anchored = true; p.CFrame = CFrame.new(position + spec[3]); p.Parent = model
        p.Color = Color3.fromRGB(60, 105, 126)
    end
    model:SetAttribute("UmbralLifeId", 3); model.Parent = fixture
end
avatar("Observer", Vector3.new(-12, 50, -20))
avatar("Target", Vector3.new(-12, 50, -30))
local source = game.StarterPlayer.StarterPlayerScripts.UmbralClient.Main.Source
local constructor = source:sub(assert(source:find("local function addPlate(", 1, true)),
    assert(source:find("local function applyPlates(", 1, true)) - 1)
local render = source:sub(assert(source:find("local function renderPlates(", 1, true)),
    assert(source:find("local nextUpdate = 0", 1, true)) - 1)
local module = Instance.new("ModuleScript"); module.Name = "UmbralQAPlateRender"; module.Parent = storage
module.Source = [[
local fixture = workspace.UmbralQAReadHide
local Config = require(fixture.Shared.Config)
local Geometry = require(fixture.Shared.Geometry)
local plateFolder, map = fixture.Plates, fixture.Map
local cover = Geometry.coverParams(map)
local state = {mapRevision = 1, phase = "playing", status = "alive"}
local player = {Character = fixture.Observer}
local Players = {GetPlayerByUserId = function(_, id) return if id == 22 then {Character = fixture.Target} else nil end}
local GuiService = {MenuIsOpen = false}
local view, plates = {}, {}
]] .. constructor .. render .. [[
return function()
    local part, gui = addPlate("0917")
    plates[22] = {part = part, gui = gui, lifeId = 3}
    assert(gui:IsA("BillboardGui") and not gui.AlwaysOnTop)
    assert(gui:FindFirstChildOfClass("TextLabel").TextScaled)
    local camera = workspace.CurrentCamera
    local oldFrame, oldType = camera.CFrame, camera.CameraType
    local checks = {}
    local function check(name, fn) fn(); table.insert(checks, name) end
    local ok, failure = pcall(function()
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = CFrame.lookAt(fixture.Observer.Head.Position, fixture.Target.Head.Position)
        for _, yaw in {0, 90, 180, 270} do
            check("plate readable at target yaw " .. yaw, function()
                fixture.Target.HumanoidRootPart.CFrame = CFrame.new(fixture.Target.HumanoidRootPart.Position)
                    * CFrame.Angles(0, math.rad(yaw), 0)
                renderPlates(camera)
                assert(gui.Enabled, "Plate disappeared on target rotation")
                assert((part.Position - (fixture.Target.Head.Position
                    + Vector3.yAxis * (fixture.Target.Head.Size.Y * .5 + Config.PlateVerticalOffset))).Magnitude < .001)
            end)
        end
        local wall = Instance.new("Part"); wall.Name = "QA Cover"; wall.Anchored = true
        wall.Size = Vector3.new(6, 8, 1); wall.Position = Vector3.new(-12, 50, -25); wall.Parent = map.Arena
        check("opaque cover hides learned billboard", function() renderPlates(camera); assert(not gui.Enabled) end)
        wall.Parent = nil
        check("returning to view restores the same code", function() renderPlates(camera); assert(gui.Enabled) end)
        check("target character replacement never shows old code", function()
            fixture.Target:SetAttribute("UmbralLifeId", 4); renderPlates(camera); assert(not gui.Enabled)
            fixture.Target:SetAttribute("UmbralLifeId", 3)
        end)
        check("round/map transition hides old plate", function()
            state.mapRevision = 2; renderPlates(camera); assert(not gui.Enabled); state.mapRevision = 1
        end)
        check("out of range does not render", function()
            local c = fixture.Target:GetPivot(); fixture.Target:PivotTo(c + Vector3.new(0, 0, -60))
            renderPlates(camera); assert(not gui.Enabled); fixture.Target:PivotTo(c)
        end)
        check("server discovery ignores target rotation but requires sight", function()
            local a = Geometry.pose(fixture.Observer.HumanoidRootPart, fixture.Observer.Head)
            for _, yaw in {0, 90, 180, 270} do
                fixture.Target.HumanoidRootPart.CFrame = CFrame.new(fixture.Target.HumanoidRootPart.Position)
                    * CFrame.Angles(0, math.rad(yaw), 0)
                local b = Geometry.withPlate(Geometry.pose(fixture.Target.HumanoidRootPart, fixture.Target.Head), 1)
                assert(Geometry.eligible(a, b, cover))
                wall.Parent = map.Arena; assert(not Geometry.eligible(a, b, cover)); wall.Parent = nil
                local back = {eye = a.eye, facing = -a.facing}
                assert(not Geometry.eligible(back, b, cover))
            end
        end)
        wall:Destroy()
    end)
    camera.CFrame, camera.CameraType = oldFrame, oldType
    assert(ok, tostring(failure))
    return {checks = checks, productionConstructorAndRender = true, realRaycasts = true,
        simulatedPlayers = true, human = false, viewport = tostring(camera.ViewportSize)}
end
]]
local ok, result = pcall(function() return require(module)() end)
module:Destroy(); fixture:Destroy()
assert(ok, tostring(result))
return result
