-- Programming in Lua, chapter 15: data files
-- A data file can be Lua code: Shape{...} is just a call of Shape with a
-- table. To read the file, load runs it with Shape as the only global it
-- can see, so each record arrives as a call, ready to be used.

local data = [[
Shape{ sides = 3, size = 110, x = -170, y = 40,   color = "crimson" }
Shape{ sides = 4, size = 80,  x = 20,   y = 40,   color = "darkorange" }
Shape{ sides = 6, size = 45,  x = -140, y = -170, color = "seagreen" }
Shape{ sides = 8, size = 38,  x = 50,   y = -170, color = "royalblue",
       filled = true }
]]

local count = 0
local function Shape(record)
    count = count + 1
    teleport(record.x, record.y)
    pencolor(record.color)
    fillcolor(record.color)
    if record.filled then begin_fill() end
    for _ = 1, record.sides do
        forward(record.size)
        left(360 / record.sides)
    end
    if record.filled then end_fill() end
end

speed(0)
pensize(3)
local chunk, err = load(data, "=shapes", "t", { Shape = Shape })
if chunk then chunk() else print(err) end
print(count .. " shapes read")
hideturtle()
