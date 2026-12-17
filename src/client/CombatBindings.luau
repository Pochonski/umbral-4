local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatBindings = {}

function CombatBindings.create(touch, enter, erase, clear, settings)
    -- Client-owned context. No client input becomes authoritative on the server.
    local context = Instance.new("InputContext")
    context.Name = "UmbralCombatInput"
    context.Priority = 2000
    context.Sink = true
    context.Parent = ReplicatedStorage
    local function action(name, button, keys, callback)
        local input = Instance.new("InputAction")
        input.Name = name
        input.Type = Enum.InputActionType.Bool
        input.Parent = context
        for _, key in keys do
            local binding = Instance.new("InputBinding")
            binding.KeyCode = key
            binding.Parent = input
        end
        if button then
            local binding = Instance.new("InputBinding")
            binding.Name = "Touch"
            binding.UIButton = button
            binding.Parent = input
        end
        input.Pressed:Connect(callback)
    end
    for index, name in {"Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine"} do
        local digit = tostring(index - 1)
        action("Digit" .. digit, touch.digits[digit], {Enum.KeyCode[name], Enum.KeyCode["Keypad" .. name]}, function() enter(digit) end)
    end
    action("Erase", touch.erase, {Enum.KeyCode.Backspace}, erase)
    action("Clear", touch.clear, {}, clear)
    action("Settings", touch.settings, {Enum.KeyCode.M}, settings)
    context.Enabled = true
    return context
end

return CombatBindings
