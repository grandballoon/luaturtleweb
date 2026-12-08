-- Programming in Lua, chapter 21: privacy
-- Fields of a table are open to anyone. For state no one else may touch,
-- keep it in locals of the function that makes the object, and give the
-- object closures over them. There is no self and no colon: each method
-- already knows its own object's state.

local function new_walker(color)
    local walked = 0           -- private: only the closures below reach it
    local laps = 0

    local function walk(distance)
        pencolor(color)
        forward(distance)
        walked = walked + distance
    end

    local function lap(sides, size)
        for _ = 1, sides do
            walk(size)
            left(360 / sides)
        end
        laps = laps + 1
    end

    local function report()
        return string.format("%s walked %d in %d laps", color, walked, laps)
    end

    return { lap = lap, report = report }
end

local red, blue = new_walker("crimson"), new_walker("royalblue")

speed(0)
pensize(3)
hideturtle()
for i = 1, 5 do
    teleport(-160, -150 + i * 20)
    red.lap(3, 40 + i * 10)
end
teleport(40, -100)
for i = 1, 3 do
    blue.lap(4, 30 + i * 30)
end
print(red.report())
print(blue.report())
print("red.walked is " .. tostring(red.walked) .. ": it isn't a field")
