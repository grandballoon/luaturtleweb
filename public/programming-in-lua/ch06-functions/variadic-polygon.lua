-- Programming in Lua, chapter 6: variadic functions
-- "..." in a parameter list takes any number of arguments.
-- select("#", ...) counts them, and {...} collects them into a list.
-- path(...) walks one side per argument, turning by an equal share of 360.

local function path(...)
    local sides = { ... }
    local n = select("#", ...)
    for i = 1, n do
        forward(sides[i])
        left(360 / n)
    end
end

speed(3)
pensize(3)
teleport(-190, 0)  pencolor("crimson")   path(90, 90, 90)
teleport(-40, 0)   pencolor("seagreen")  path(70, 70, 70, 70)
teleport(110, 0)   pencolor("steelblue") path(40, 25, 40, 25, 40, 25)

-- table.unpack does the reverse: a list back into separate arguments.
local pentagon = { 60, 60, 60, 60, 60 }
teleport(-30, -170) pencolor("purple") path(table.unpack(pentagon))
hideturtle()
