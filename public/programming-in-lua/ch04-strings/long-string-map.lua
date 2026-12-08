-- Programming in Lua, chapter 4: long strings
-- Text between [[ and ]] can span many lines, and nothing in it is escaped.
-- That makes it handy for a small picture typed right into the program.
-- string.gmatch walks it line by line, string.sub character by character.

local picture = [[
..####....####..
.######..######.
################
################
.##############.
..############..
....########....
......####......
]]

local size = 20
speed(0)
fillcolor("crimson")
local row = 0
for line in string.gmatch(picture, "[^\n]+") do
    for col = 1, #line do
        if line:sub(col, col) == "#" then
            teleport(-160 + col * size, 100 - row * size)
            begin_fill()
            for _ = 1, 4 do forward(size); right(90) end
            end_fill()
        end
    end
    row = row + 1
end
hideturtle()
