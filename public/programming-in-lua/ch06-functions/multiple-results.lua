-- Programming in Lua, chapter 6: multiple results
-- A function can return several values: return x, y.
-- Passed as the last argument, all of them flow on: setpos(on_circle(...))
-- gets both x and y. In the middle of a list it is cut down to the first one.

local function on_circle(radius, angle)
    return radius * cos(angle), radius * sin(angle)
end

speed(0)
pensize(2)
teleport(on_circle(150, 0))
for angle = 0, 360 * 3, 3 do
    pencolor(angle / 1080, 0.4, 1 - angle / 1080)
    setpos(on_circle(150 * cos(angle * 7 / 3), angle))
end

local x = on_circle(150, 45)          -- only the first result is kept
print("x alone:", x)
print("both:", on_circle(150, 45))
hideturtle()
