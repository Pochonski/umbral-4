local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local StarterGui = game:GetService("StarterGui")

local shared = ReplicatedStorage:WaitForChild("UmbralShared")
local Config = require(shared.Config)
local Modes = require(shared.Modes)
local Geometry = require(shared.Geometry)
local Interface = require(script.Parent.Interface)
local Maps = require(shared.Maps)
local InputBuffer = require(script.Parent.InputBuffer)
local CombatBindings = require(script.Parent.CombatBindings)
local TouchCamera = require(script.Parent.TouchCamera)
local player = Players.LocalPlayer
local view = Interface.create(player:WaitForChild("PlayerGui"))
local touchCamera = TouchCamera.create(player, view.touch.lookZone)
local network = ReplicatedStorage:WaitForChild("UmbralNetwork")
local map = workspace:WaitForChild("UmbralWorld"):WaitForChild("ActiveArena")
local cover = Geometry.coverParams(map)

local state = {
    phase = "waiting", roundId = 0, lifeId = 0, deadline = 0, goal = 0,
    status = "lobby", participating = false, readyCount = 0,
    respawnAt = 0, protectedUntil = 0, killerName = "", scores = {}, winners = {},
}
local receivedState = false
local plates = {}
local inputBuffer = InputBuffer.new(Config.InputTimeout)
local receiptUntil = 0
local sensitivity, volume, reduced = 1, .65, false
local lastPlayClick = -math.huge
local lastViewport
local vistaTarget = Vector3.new(-6, 5, -11)
local vista = CFrame.lookAt(Vector3.new(37, 13, 39), vistaTarget)
local configuredMinZoom = player.CameraMinZoomDistance
local overlayZoom = 7

local plateFolder = Instance.new("Folder")
plateFolder.Name = "UmbralLocalPlates"
plateFolder.Parent = workspace

local function tone(name, speed)
    local sound = Instance.new("Sound")
    sound.Name = name
    sound.SoundId = "rbxasset://sounds/volume_slider.ogg"
    sound.PlaybackSpeed = speed
    sound.Volume = 0
    sound.Parent = SoundService
    return sound
end

local confirmed = tone("Confirmación", 1.34)
local miss = tone("Intento", .73)

local function playSound(sound, level)
    if volume == 0 then return end
    sound.Volume = volume * level
    sound.TimePosition = 0
    sound:Play()
end

local function supported()
    return UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad
end

local function isTouch()
    return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function clearInput()
    InputBuffer.clear(inputBuffer)
    receiptUntil = 0
    view.digits("")
    view.practice("")
end

local function refreshCamera()
    local camera = workspace.CurrentCamera
    local overview = state.phase ~= "playing" or not state.participating
    local aim = state.phase == "playing" and state.participating and state.status == "alive"
        and view.modal == nil and not GuiService.MenuIsOpen
    touchCamera.setEnabled(aim and isTouch())
    -- Keep the cursor free while the in-round overlay is open, then restore the configured minimum.
    local minZoom = if not overview and not aim then math.min(
        player.CameraMaxZoomDistance, math.max(configuredMinZoom, overlayZoom)
    ) else configuredMinZoom
    if player.CameraMinZoomDistance ~= minZoom then player.CameraMinZoomDistance = minZoom end
    local mode = if aim then Enum.CameraMode.LockFirstPerson else Enum.CameraMode.Classic
    if player.CameraMode ~= mode then
        player.CameraMode = mode
        if not aim then
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        end
    end
    if camera and overview then
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = vista
        camera.Focus = CFrame.new(vistaTarget)
    elseif camera and not overview and not (aim and isTouch()) and camera.CameraType == Enum.CameraType.Scriptable then
        camera.CameraType = Enum.CameraType.Custom
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then camera.CameraSubject = humanoid end
    end
end

local function openModal(name)
    if view.touch.editor.isOpen() then view.touch.editor.closeSilently() end
    view.editing(false)
    clearInput()
    view.showModal(name)
    view.mode(if name=="how" or state.phase~="playing" or not state.participating then state.selectedMode or state.modeId else state.modeId)
    refreshCamera()
end

local function clearPlates()
    for _, plate in plates do plate.part:Destroy() end
    table.clear(plates)
end

local function addPlate(code, modeId)
    local plate = Instance.new("Part")
    plate.Name = "Placa"
    plate.Size = Vector3.new(Config.PlateWidth, Config.PlateHeight, Config.PlateThickness)
    plate.Anchored = true
    plate.CanCollide, plate.CanQuery, plate.CanTouch = false, false, false
    plate.Transparency = 1
    plate.Material = Enum.Material.SmoothPlastic
    plate.Color = Color3.fromRGB(38, 52, 62)
    plate.CastShadow = false
    plate.Parent = plateFolder

    local gui = Instance.new("SurfaceGui")
    gui.Face = Enum.NormalId.Front
    gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
    gui.CanvasSize = Vector2.new(252, 84)
    gui.AlwaysOnTop = false
    gui.Enabled = false
    gui.LightInfluence = 0
    gui.Brightness = 1
    gui.Parent = plate

    local label = Instance.new("TextLabel")
    label.Text = Modes.displayCode(modeId,code)
    label.Name = "Código"
    label.Size = UDim2.fromScale(.88, .74)
    label.Position = UDim2.fromScale(.06, .13)
    label.BackgroundColor3 = Color3.fromRGB(255, 236, 183)
    label.TextColor3 = Color3.fromRGB(22, 35, 43)
    label.TextSize = 69
    label.TextScaled = true
    label.Font = Enum.Font.RobotoMono
    label.BorderSizePixel = 0
    label.Parent = gui
    local edges = Instance.new("UICorner")
    edges.CornerRadius = UDim.new(0, 4)
    edges.Parent = label
    for _, position in {Vector2.new(.025, .15), Vector2.new(.975, .15), Vector2.new(.025, .85), Vector2.new(.975, .85)} do
        local fastener = Instance.new("Frame")
        fastener.Name = "Remache"
        fastener.AnchorPoint = Vector2.new(.5, .5)
        fastener.Position = UDim2.fromScale(position.X, position.Y)
        fastener.Size = UDim2.fromOffset(3, 3)
        fastener.BackgroundColor3 = Color3.fromRGB(171, 188, 190)
        fastener.BorderSizePixel = 0
        fastener.Parent = gui
    end

    return plate, gui
end

local function applyPlates(updates, reset)
    if reset then clearPlates() end
    for _, update in updates do
        local existing = plates[update.userId]
        if update.code then
            if existing and (update.lifeId<existing.lifeId or (update.lifeId==existing.lifeId
                and (update.codeRevision or 0)<existing.codeRevision)) then continue end
            if existing then existing.part:Destroy() end
            local part, gui = addPlate(update.code,state.modeId)
            plates[update.userId] = {part = part, gui = gui, lifeId = update.lifeId, codeRevision=update.codeRevision or 0}
        elseif existing and existing.lifeId == update.lifeId and existing.codeRevision==(update.codeRevision or 0) then
            existing.part:Destroy()
            plates[update.userId] = nil
        end
    end
end

local function onState(nextState)
    receivedState = true
    for _, entry in Maps do
        if entry.id == nextState.mapId then
            local c = entry.camera
            vistaTarget = Vector3.new(c[4],c[5],c[6])
            vista = CFrame.lookAt(Vector3.new(c[1],c[2],c[3]),vistaTarget)
            break
        end
    end
    if state.modeId ~= nextState.modeId or state.mapRevision ~= nextState.mapRevision or state.roundId ~= nextState.roundId or state.lifeId ~= nextState.lifeId
        or state.phase ~= nextState.phase or state.status ~= nextState.status then
        clearInput()
        clearPlates()
        view.notify("", false)
        if view.modal == "how" then view.showModal(nil) end
    end
    state = nextState
    view.state(state, player.UserId, supported())
    refreshCamera()
end

local function onFeedback(kind, rival, roundId, lifeId)
    if state.roundId ~= roundId or state.lifeId ~= lifeId then return end
    if kind == "hit" then
        view.notify("✓  BAJA  ·  " .. rival, true)
        playSound(confirmed, .82)
    elseif kind == "limited" then
        view.notify("ESPERA ANTES DE REINTENTAR", false)
    else
        view.notify("INTENTO FALLIDO", false)
        playSound(miss, .25)
    end
end

network.Update.OnClientEvent:Connect(function(kind, ...)
    if kind == "state" then
        onState(...)
    elseif kind == "plates" then
        local roundId, lifeId, updates, reset = ...
        if state.roundId == roundId and state.lifeId == lifeId and state.phase == "playing" and state.status == "alive" then
            applyPlates(updates, reset)
        end
    elseif kind == "feedback" then
        onFeedback(...)
    end
end)

view.play.Activated:Connect(function()
    local now = os.clock()
    if not receivedState or not supported() or view.modal or now - lastPlayClick < .3 then return end
    lastPlayClick = now
    network.Request:FireServer("ready", not state.ready)
end)
view.how.Activated:Connect(function() openModal("how") end)
view.settings.Activated:Connect(function() openModal("settings") end)
view.close.Activated:Connect(function() openModal(nil) end)
for _, card in view.vote.cards do
    card.button.Activated:Connect(function()
        if state.phase == "voting" and state.ready and view.vote.voteId then
            -- The ballot option is usable before its decorative preview replicates.
            network.Request:FireServer("vote", view.vote.voteId, card.requestedId)
        end
    end)
end
view.vote.leave.Activated:Connect(function() network.Request:FireServer("ready", false) end)

for _,selector in {view.modeSelector,view.vote.modeSelector} do
    for id,button in selector.buttons do
        button.Activated:Connect(function()
            if not state.participating then network.Request:FireServer("mode",id)end
        end)
    end
end

local function applyOptions()
    UserInputService.MouseDeltaSensitivity = sensitivity
    view.options(if isTouch() then touchCamera.sensitivity else sensitivity, volume, reduced)
end

view.controls.sensitivityDown.Activated:Connect(function()
    if isTouch() then touchCamera.setSensitivity(touchCamera.sensitivity - .15)
    else sensitivity = math.max(.25, sensitivity - .15) end
    applyOptions()
end)
view.controls.sensitivityUp.Activated:Connect(function()
    if isTouch() then touchCamera.setSensitivity(touchCamera.sensitivity + .15)
    else sensitivity = math.min(2, sensitivity + .15) end
    applyOptions()
end)
view.controls.volumeDown.Activated:Connect(function()
    volume = math.max(0, volume - .15)
    applyOptions()
    playSound(confirmed, .48)
end)
view.controls.volumeUp.Activated:Connect(function()
    volume = math.min(1, volume + .15)
    applyOptions()
    playSound(confirmed, .48)
end)
view.controls.motion.Activated:Connect(function()
    reduced = not reduced
    applyOptions()
end)

view.controls.layout.Activated:Connect(function()
    clearInput()
    view.showModal(nil)
    view.modal = "controls"
    view.editing(true)
    view.touch.openEditor()
    refreshCamera()
end)
view.touch.onEditClosed = function() openModal("settings") end

-- All physical and touch bindings enter this same guarded buffer.
local function enterValue(digit)
    if GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() then return end
    local practice = view.modal == "how"
    if not practice and (view.modal or state.phase ~= "playing" or not state.participating
        or state.status ~= "alive" or workspace:GetServerTimeNow() < state.protectedUntil) then return end
    local inputMode=if practice then state.selectedMode or state.modeId else state.modeId
    InputBuffer.configure(inputBuffer,Modes.get(inputMode).length)
    local token=if digit then Modes.keyToken(inputMode,digit)else nil
    if digit and not token then return end
    local now = os.clock()
    local display, completed
    if digit then
        display, completed = InputBuffer.push(inputBuffer, token, now)
    else
        display = InputBuffer.erase(inputBuffer, now)
    end
    receiptUntil = if completed then now + (if practice then Config.InputTimeout else .12) else 0
    view.digits(display)
    if practice then
        local message
        if completed then
            local correct = completed == Modes.get(inputMode).example
            message = if correct then "✓  Código correcto. Ya puedes jugar." else "Inténtalo otra vez."
            playSound(if correct then confirmed else miss, .53)
        end
        view.practice(display, message)
    elseif completed then
        network.SubmitCode:FireServer(state.roundId, state.lifeId, completed)
    end
end

local combatContext = CombatBindings.create(view.touch, enterValue, function() enterValue(nil) end, clearInput, function()
    if GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() or view.modal == "how" then return end
    openModal(if view.modal then nil else "settings")
end)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
    clearInput()
    if not isTouch() and view.touch.editor.isOpen() then openModal("settings") end
    view.inputMode(isTouch())
    applyOptions()
    refreshCamera()
    lastViewport = nil
    view.state(state, player.UserId, supported())
end)
UserInputService.WindowFocusReleased:Connect(function()
    clearInput()
end)
UserInputService.TextBoxFocused:Connect(function()
    clearInput()
    combatContext.Enabled = false
end)
UserInputService.TextBoxFocusReleased:Connect(function()
    combatContext.Enabled = not GuiService.MenuIsOpen
end)
GuiService.MenuOpened:Connect(function()
    combatContext.Enabled = false
    clearInput()
    refreshCamera()
end)
GuiService.MenuClosed:Connect(function()
    combatContext.Enabled = UserInputService:GetFocusedTextBox() == nil
    refreshCamera()
end)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(refreshCamera)
GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function() lastViewport = nil end)
view.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() lastViewport = nil end)

local function renderPlates(camera)
    if not next(plates) then return end
    debug.profilebegin("Umbral.PlatesClient")
    local origin = camera.CFrame.Position
    local model = player.Character
    local root = model and model:FindFirstChild("HumanoidRootPart")
    local head = model and model:FindFirstChild("Head")
    local rendering = map:GetAttribute("Revision") == state.mapRevision and #map:GetChildren() == 1
        and state.phase == "playing" and state.status == "alive" and not view.modal and not GuiService.MenuIsOpen
    local observer = if rendering and root and head then Geometry.pose(root, head) else nil
    if observer then observer.eye = origin end
    for id, plate in plates do
        local visible = false
        local boardVisible = false
        if observer then
            local playerTarget = Players:GetPlayerByUserId(id)
            local character = playerTarget and playerTarget.Character
            local targetRoot = character and character:FindFirstChild("HumanoidRootPart")
            local targetHead = character and character:FindFirstChild("Head")
            if targetRoot and targetHead and character:GetAttribute("UmbralLifeId") == plate.lifeId
                and (character:GetAttribute("UmbralCodeRevision") or 0)==plate.codeRevision then
                local target = Geometry.withPlate(Geometry.pose(targetRoot, targetHead), targetHead.Size.Y, targetHead.Size.Z)
                local _, inFrame = camera:WorldToViewportPoint(target.plate.Position)
                boardVisible = inFrame and Geometry.inView(observer, target, cover)
                visible = boardVisible and Geometry.frontReadable(observer, target)
                plate.part.CFrame = target.plate
            end
        end
        if plate.gui.Enabled ~= visible then plate.gui.Enabled = visible end
        local transparency = if boardVisible then 0 else 1
        if plate.part.Transparency ~= transparency then plate.part.Transparency = transparency end
    end
    debug.profileend()
end

local nextUpdate = 0
RunService:BindToRenderStep("UmbralHUD", Enum.RenderPriority.Camera.Value + 2, function()
    local camera = workspace.CurrentCamera
    if not camera then return end
    if camera.ViewportSize ~= lastViewport then
        lastViewport = camera.ViewportSize
        view.resize(lastViewport)
    end
    renderPlates(camera)
    local now = os.clock()
    if now >= nextUpdate then
        nextUpdate = now + .1
        if InputBuffer.expire(inputBuffer, now) or (receiptUntil > 0 and now >= receiptUntil) then clearInput() end
        view.updateTime(state, workspace:GetServerTimeNow())
        view.touch.state(isTouch(), state.phase == "playing" and state.participating and state.status == "alive" and not view.modal,
            view.modal == "how", GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() ~= nil
                or (view.modal ~= "how" and workspace:GetServerTimeNow() < state.protectedUntil))
    end
end)

view.inputMode(isTouch())
view.state(state, player.UserId, supported())
view.digits("")
applyOptions()
refreshCamera()
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
network.Request:FireServer("sync")
task.spawn(function()
    for _ = 1, 5 do
        task.wait(1)
        if receivedState then break end
        network.Request:FireServer("sync")
    end
end)
