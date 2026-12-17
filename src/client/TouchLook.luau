-- Per-finger gesture ownership. Services/signals are injected for deterministic tests.
local TouchLook = {}
function TouchLook.create(input, canStart, rotate, types)
    local enabled, owner, x, y, mouse = false, nil, 0, 0, false
    local function release() owner=nil;mouse=false end
    local function start(pointer, processed, isMouse)
        if not enabled or owner or not canStart(pointer, processed) then return end
        owner=pointer;x=pointer.Position.X;y=pointer.Position.Y;mouse=isMouse
    end
    local function move(pointer)
        local nx,ny=pointer.Position.X,pointer.Position.Y
        rotate(nx-x,ny-y);x,y=nx,ny
    end
    input.TouchStarted:Connect(function(pointer, processed) start(pointer,processed,false) end)
    input.TouchMoved:Connect(function(pointer)
        -- Once a finger owns look, crossing another GUI must not break the drag.
        if enabled and owner==pointer and not mouse then move(pointer) end
    end)
    input.TouchEnded:Connect(function(pointer) if owner==pointer then release() end end)
    -- Mouse fallback is for Studio/hybrid devices. It never receives touch movement.
    input.InputBegan:Connect(function(pointer,processed)
        if pointer.UserInputType==types.mouseButton then start(pointer,processed,true) end
    end)
    input.InputChanged:Connect(function(pointer)
        if enabled and owner and mouse and pointer.UserInputType==types.mouseMovement then move(pointer) end
    end)
    input.InputEnded:Connect(function(pointer) if owner==pointer then release() end end)
    input.WindowFocusReleased:Connect(release)
    local view={}
    function view.setEnabled(value) enabled=value;if not value then release() end end
    function view.isTracking(pointer) return owner==pointer end
    return view
end
return TouchLook
