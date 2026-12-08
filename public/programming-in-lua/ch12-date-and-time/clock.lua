-- Programming in Lua, chapter 12: os.date with "*t"
-- os.date("*t") returns the date and time as a table with fields year,
-- month, day, hour, min, sec, wday (1 is Sunday) and yday. os.date with a
-- format string writes the same moment as text instead.
-- Here the fields set the hands of a clock. In the playground a program's
-- clock stands still at the moment you pressed Run, so a run can be
-- repeated exactly; run it again to see the hands move.

local now = os.date("*t")

local function hand(angle, length, width, color)
    teleport(0, 0)
    setheading(90 - angle)   -- clock angles go clockwise from 12
    pensize(width)
    pencolor(color)
    forward(length)
end

speed(0)
hideturtle()
-- the face: a dot for each hour, a bigger one every three
for h = 1, 12 do
    teleport(160 * sin(h * 30), 160 * cos(h * 30))
    dot(h % 3 == 0 and 16 or 8, "dimgray")
end

local minutes = now.min + now.sec / 60
local hours = now.hour % 12 + minutes / 60
hand(hours * 30, 90, 8, "black")
hand(minutes * 6, 135, 5, "black")
hand(now.sec * 6, 145, 2, "crimson")
teleport(0, 0)
dot(14, "crimson")

teleport(0, -195)
write(os.date("%A, %B %d, %H:%M"), false, "center", { "Arial", 14 })
