local Layout = require("../src/client/TouchLayout")
local total = 0
local function test(name, fn) fn(); total += 1; print("PASS " .. name) end
for _, size in {{667,317},{705,280},{750,324},{1280,662}} do
    test("safe non-overlapping defaults " .. size[1] .. "x" .. size[2], function()
        local w,h=size[1],size[2];local p=Layout.defaults(w,h)
        assert(p.opacity >= .75 and not Layout.overlap(p,w,h))
        for _,id in Layout.ids do
            local x,y,bw,bh=Layout.rect(p,id,w,h)
            assert(bw>=44 and bh>=44 and x>=7.99 and y>=7.99 and x+bw<=w-7.99 and y+bh<=h-7.99,id)
        end
        local _,y=Layout.rect(p,"joystick",w,h);assert(y<=h-115)
    end)
end
test("drag clamps controls to the safe area",function()
    local p=Layout.defaults(667,317);Layout.place(p,"1",-999,9999,667,317)
    local x,y,w,h=Layout.rect(p,"1",667,317);assert(x==8 and math.abs(y+h-309)<.001)
end)
test("small controls retain a 44 pixel target",function()
    local p=Layout.defaults(667,317);p.controls["1"].scale=.1
    local _,_,w,h=Layout.rect(p,"1",667,317);assert(w==44 and h==44)
end)
test("large controls remain within a compact phone",function()
    local p=Layout.defaults(667,317);p.controls["1"].scale=99
    local x,y,w,h=Layout.rect(p,"1",667,317);assert(x>=8 and y>=8 and x+w<=659 and y+h<=309)
end)
test("draft edits do not mutate the saved layout",function()
    local p=Layout.defaults(667,317);local copy=Layout.copy(p);copy.controls["1"].x=0;copy.opacity=.3
    assert(p.controls["1"].x~=0 and p.opacity==.8)
end)
test("overlapping controls are detected before save",function()
    local p=Layout.defaults(667,317);p.controls["2"]={x=p.controls["1"].x,y=p.controls["1"].y,scale=1}
    assert(Layout.overlap(p,667,317))
end)
test("touch sensitivity scales the same drag",function()
    local yaw1,pitch1=Layout.rotate(0,0,10,10,375,.5)
    local yaw2,pitch2=Layout.rotate(0,0,10,10,375,1)
    assert(math.abs(yaw2-2*yaw1)<.00001 and math.abs(pitch2-2*pitch1)<.00001)
end)
test("camera pitch is bounded and zero drag is stable",function()
    local yaw,pitch=Layout.rotate(1,0,0,-9999,375,2);assert(yaw==1 and pitch==math.rad(80))
    local a,b=Layout.rotate(1,.2,0,0,375,1);assert(a==1 and b==.2)
end)
print(("PASS %d touch layout/camera math tests"):format(total))
