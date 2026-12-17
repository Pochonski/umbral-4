-- Edit-mode engine regression. Uses production constructor/render code, real
-- SurfaceGui, models, camera projection and raycasts. Players/transport are fixtures.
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
local constructor = source:sub(assert(source:find("local function clearPlates(", 1, true)),
    assert(source:find("local function onState(", 1, true)) - 1)
local render = source:sub(assert(source:find("local function renderPlates(", 1, true)),
    assert(source:find("local nextUpdate = 0", 1, true)) - 1)
local module = Instance.new("ModuleScript"); module.Name = "UmbralQAPlateRender"; module.Parent = storage
module.Source = [[
local fixture = workspace.UmbralQAReadHide
local Config = require(fixture.Shared.Config)
local Modes = require(fixture.Shared.Modes)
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
    plates[22] = {part = part, gui = gui, lifeId = 3, codeRevision=0}
    assert(gui:IsA("SurfaceGui") and gui.Face == Enum.NormalId.Front and not gui.AlwaysOnTop)
    assert(math.abs(part.Size.Z - Config.PlateThickness) < .0001 and not part.CanCollide and not part.CanQuery)
    assert(gui:FindFirstChildOfClass("TextLabel").TextScaled)
    local camera = workspace.CurrentCamera
    local oldFrame, oldType = camera.CFrame, camera.CameraType
    local checks = {}
    local function check(name, fn)
        local ok, failure = pcall(fn)
        assert(ok, name .. ": " .. tostring(failure))
        table.insert(checks, name)
    end
    local ok, failure = pcall(function()
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = CFrame.lookAt(fixture.Observer.Head.Position, fixture.Target.Head.Position)
        for _, item in {{180, true}, {140, true}, {220, true}, {115, false}, {245, false}, {90, false}, {270, false}, {0, false}} do
            local yaw, expected = item[1], item[2]
            check("forehead angle " .. yaw .. " readable=" .. tostring(expected), function()
                fixture.Target.Head.CFrame = CFrame.new(fixture.Target.Head.Position) * CFrame.Angles(0, math.rad(yaw), 0)
                renderPlates(camera)
                assert(gui.Enabled == expected, "Incorrect frontal readability")
                assert(part.Transparency == 0, "Solid board must remain visible without showing side/rear digits")
                local wanted = fixture.Target.Head.CFrame * CFrame.new(0,
                    fixture.Target.Head.Size.Y * Config.PlateForeheadHeight,
                    -(fixture.Target.Head.Size.Z * .5 + Config.PlateThickness * .5 + Config.PlateSurfaceGap))
                assert((part.Position - wanted.Position).Magnitude < .001)
                assert(part.CFrame.LookVector:Dot(wanted.LookVector) > .999)
            end)
        end
        fixture.Target.Head.CFrame = CFrame.new(fixture.Target.Head.Position) * CFrame.Angles(0, math.pi, 0)
        check("symbols are decoded on the real forehead surface",function()
            local p,g=addPlate("ABC","symbols")
            assert(g["Código"].Text=="!@#")
            p:Destroy()
        end)
        local wall = Instance.new("Part"); wall.Name = "QA Cover"; wall.Anchored = true
        wall.Size = Vector3.new(6, 8, 1); wall.Position = Vector3.new(-12, 50, -25); wall.Parent = map.Arena
        check("opaque cover hides remembered forehead board", function() renderPlates(camera); assert(not gui.Enabled and part.Transparency == 1) end)
        wall.Parent = nil
        check("returning to view restores the same code", function() renderPlates(camera); assert(gui.Enabled) end)
        check("target character replacement never shows old code", function()
            fixture.Target:SetAttribute("UmbralLifeId", 4); renderPlates(camera); assert(not gui.Enabled)
            fixture.Target:SetAttribute("UmbralLifeId", 3)
        end)
        check("a new code revision hides an old code without changing life",function()
            fixture.Target:SetAttribute("UmbralCodeRevision",1);renderPlates(camera);assert(not gui.Enabled)
            fixture.Target:SetAttribute("UmbralCodeRevision",0)
        end)
        check("round/map transition hides old plate", function()
            state.mapRevision = 2; renderPlates(camera); assert(not gui.Enabled); state.mapRevision = 1
        end)
        check("out of range does not render", function()
            local c = fixture.Target:GetPivot(); fixture.Target:PivotTo(c + Vector3.new(0, 0, -60))
            renderPlates(camera); assert(not gui.Enabled); fixture.Target:PivotTo(c)
        end)
        check("server discovers only front-facing, unobstructed forehead codes", function()
            local a = Geometry.pose(fixture.Observer.HumanoidRootPart, fixture.Observer.Head)
            for _, item in {{0, false}, {90, false}, {180, true}, {270, false}} do
                fixture.Target.Head.CFrame = CFrame.new(fixture.Target.Head.Position) * CFrame.Angles(0, math.rad(item[1]), 0)
                local b = Geometry.withPlate(Geometry.pose(fixture.Target.HumanoidRootPart, fixture.Target.Head), 1, 1)
                assert(Geometry.eligible(a, b, cover) == item[2])
                wall.Parent = map.Arena; assert(not Geometry.eligible(a, b, cover)); wall.Parent = nil
                local back = {eye = a.eye, facing = -a.facing}
                assert(not Geometry.eligible(back, b, cover))
            end
        end)
        wall:Destroy()
        check("stale add/remove packets cannot replace a renewed code",function()
            applyPlates({{userId=22,lifeId=3,codeRevision=1,code="1234"}},false)
            local current=plates[22]
            applyPlates({{userId=22,lifeId=3,codeRevision=0}},false)
            assert(plates[22]==current)
            applyPlates({{userId=22,lifeId=3,codeRevision=0,code="0917"}},false)
            assert(plates[22]==current)
        end)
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
