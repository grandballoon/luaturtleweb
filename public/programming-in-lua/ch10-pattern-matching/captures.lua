-- Programming in Lua, chapter 10: string.match and captures
-- With captures in its pattern, string.match returns one value per capture,
-- or nil when the line doesn't match. %( and %) match parentheses: % makes
-- a magic character plain. %-? is an optional minus sign.

local drawing = [[
hexagon at (-120, 40) size 50 color crimson
square at (40, 60) size 70 color royalblue
triangle at (-60, -150) size 90 color seagreen
pentagon at (80, -120) size 55 color darkorange
a line that is not a shape
]]

local sides = { triangle = 3, square = 4, pentagon = 5, hexagon = 6 }
local pattern = "(%a+) at %((%-?%d+), (%-?%d+)%) size (%d+) color (%a+)"

speed(0)
pensize(3)
for line in drawing:gmatch("[^\n]+") do
    local shape, x, y, size, color = line:match(pattern)
    if shape and sides[shape] then
        teleport(tonumber(x), tonumber(y))
        pencolor(color)
        for _ = 1, sides[shape] do
            forward(tonumber(size))
            left(360 / sides[shape])
        end
    else
        print("skipped: " .. line)
    end
end
hideturtle()
