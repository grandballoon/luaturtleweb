-- Programming in Lua, chapter 3: rounding
-- math.floor rounds down, math.ceil rounds up, and math.floor(x + 0.5) rounds
-- to the nearest whole number. Here a smooth sine wave (gray) is rounded to
-- whole steps of 40 (red), which turns it into a staircase.

local function round(x) return math.floor(x + 0.5) end

speed(0)
pencolor("gray")
teleport(-200, 0)
for x = -200, 200, 4 do setpos(x, 120 * sin(2 * x)) end

pencolor("crimson")
pensize(2)
teleport(-200, 0)
for x = -200, 200, 4 do setpos(x, 40 * round(120 * sin(2 * x) / 40)) end
hideturtle()
