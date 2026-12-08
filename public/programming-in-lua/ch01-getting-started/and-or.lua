-- Programming in Lua, chapter 1: and, or, not
-- Only false and nil count as false; 0 and "" count as true.
-- "a or b" gives a if a is true, otherwise b, so it fills in defaults.
-- "c and a or b" picks a when c is true (as long as a is not false or nil).

local function ring(size, color)
    size = size or 50          -- no size given? use 50
    color = color or "gray"    -- no color given? use gray
    pencolor(color)
    teleport(0, -size)
    circle(size)
end

local a, b = 120, 80
local bigger = (a > b) and a or b

speed(0)
pensize(3)
ring()                          -- both defaults
ring(b, "steelblue")
ring(bigger, "crimson")         -- the larger of a and b
hideturtle()
