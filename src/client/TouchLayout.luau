-- Pure layout math. Positions are normalized to the safe area's available travel.
local Layout = {}
Layout.ids = {"1", "2", "3", "4", "5", "6", "7", "8", "9", "erase", "0", "clear", "menu", "joystick", "jump"}
function Layout.base(id)
    if id == "joystick" or id == "jump" then return 70, 70 end
    if id == "menu" then return 52, 44 end
    return 56, 46
end
function Layout.copy(profile)
    local result = {opacity = profile.opacity, controls = {}}
    for id, spec in profile.controls do result.controls[id] = {x = spec.x, y = spec.y, scale = spec.scale} end
    return result
end
function Layout.rect(profile, id, width, height)
    local spec = profile.controls[id]
    local bw, bh = Layout.base(id)
    local w = math.clamp(bw * spec.scale, 44, math.max(44, width - 16))
    local h = math.clamp(bh * spec.scale, 44, math.max(44, height - 16))
    return 8 + spec.x * math.max(0, width - w - 16), 8 + spec.y * math.max(0, height - h - 16), w, h
end
function Layout.place(profile, id, x, y, width, height)
    local _, _, w, h = Layout.rect(profile, id, width, height)
    local spec = profile.controls[id]
    spec.x = math.clamp((x - 8) / math.max(1, width - w - 16), 0, 1)
    spec.y = math.clamp((y - 8) / math.max(1, height - h - 16), 0, 1)
end
function Layout.defaults(width, height, compact)
    local profile = {opacity = .8, controls = {}}
    for _, id in Layout.ids do profile.controls[id] = {x = 0, y = 0, scale = 1} end
    local left = width - 178 - (if height < 306 then 94 else 12)
    local top = math.max(8, height - 198 - (if height < 306 then 8 else 92))
    for index, id in {"1", "2", "3", "4", "5", "6", "7", "8", "9", "erase", "0", "clear"} do
        Layout.place(profile, id, left + (index - 1) % 3 * 61, top + math.floor((index - 1) / 3) * 51, width, height)
    end
    if compact then
        local y=math.max(8,height-147-(if height<306 then 8 else 92))
        for index,id in {"1","2","3","4","5"}do Layout.place(profile,id,left+(index-1)%3*61,y+math.floor((index-1)/3)*51,width,height)end
        Layout.place(profile,"erase",left,y+102,width,height);Layout.place(profile,"clear",left+122,y+102,width,height)
    end
    Layout.place(profile, "menu", 12, 8, width, height)
    Layout.place(profile, "joystick", 25, height - 70 - 50, width, height)
    Layout.place(profile, "jump", width - 82, height - 78, width, height)
    return profile
end
function Layout.overlap(profile, width, height, activeIds)
    local ids=activeIds or Layout.ids
    for i, a in ids do
        local ax, ay, aw, ah = Layout.rect(profile, a, width, height)
        for j = i + 1, #ids do
            local b = ids[j]
            local bx, by, bw, bh = Layout.rect(profile, b, width, height)
            if ax < bx + bw - 1 and ax + aw > bx + 1 and ay < by + bh - 1 and ay + ah > by + 1 then return a, b end
        end
    end
    return nil
end
function Layout.rotate(yaw, pitch, dx, dy, shortSide, sensitivity)
    local factor = math.pi * math.clamp(sensitivity, .25, 2) / math.max(1, shortSide)
    return yaw - dx * factor, math.clamp(pitch - dy * factor, -math.rad(80), math.rad(80))
end
return Layout
