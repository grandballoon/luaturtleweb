-- Programming in Lua, chapter 9: redefining a function
-- A function lives in a variable, so a program can replace it, even one
-- it was given, like forward. The new forward keeps the old one in a local
-- of a do block: after the block, nothing but the new forward can reach
-- the old one. This is how a sandbox hides what a program may not call.

do
    local old_forward = forward
    local dash = 8
    forward = function(distance)
        local walked = 0
        while walked < distance do
            local step = math.min(dash, distance - walked)
            old_forward(step)
            if isdown() then penup() else pendown() end
            walked = walked + step
        end
        pendown()
    end
end

-- Every forward from here on is dashed, even inside other functions.
local function star(size)
    for _ = 1, 5 do
        forward(size)
        right(144)
    end
end

speed(0)
pensize(3)
pencolor("purple")
teleport(-150, 50)
star(300)
hideturtle()
