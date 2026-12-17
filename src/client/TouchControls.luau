-- Native movement and camera remain Roblox's; only number entry is added here.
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
        Name = "Teclado", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -100),
        Size = UDim2.fromOffset(160, 188), BackgroundTransparency = 1,
    })
    local digits = {}
    local function key(name, text, column, row)
        local b = make("TextButton", pad, {
            Name = name, Text = text, Position = UDim2.fromOffset(column * 55, row * 48),
            Size = UDim2.fromOffset(50, 44), Font = Enum.Font.GothamBold, TextSize = 23,
            BackgroundColor3 = Color3.fromRGB(25, 43, 56), BackgroundTransparency = .08,
            TextColor3 = Color3.fromRGB(245, 239, 217), BorderSizePixel = 0,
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
        BackgroundColor3 = Color3.fromRGB(17, 31, 43), TextColor3 = Color3.fromRGB(255, 193, 83),
    })
    make("UICorner", settings, {CornerRadius = UDim.new(0, 6)})
    local view = {gui = gui, pad = pad, digits = digits, erase = erase, clear = clear, settings = settings}
    function view.state(touch, alive, practice, blocked)
        gui.Enabled = touch and (alive or practice)
        pad.Visible = alive or practice
        settings.Visible = alive and not practice
        for _, child in pad:GetChildren() do
            if child:IsA("TextButton") then
                child.Active = not blocked
                child.Interactable = not blocked
                child.TextTransparency = if blocked then .55 else 0
            end
        end
    end
    function view.resize(practice)
        -- Reserve the lower right for Roblox's jump button; the left stays free for its joystick.
        pad.Position = UDim2.new(1, -12, 1, if practice then -12 else -100)
    end
    return view
end

return TouchControls
