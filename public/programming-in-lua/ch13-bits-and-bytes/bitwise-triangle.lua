-- Programming in Lua, chapter 13: bitwise operators
-- Lua 5.4 integers have bitwise operators: & (and), | (or), ~ (xor, or
-- not with one operand), << and >> (shifts). x & y is 0 exactly when x and
-- y share no 1 bits, and those cells form a Sierpinski triangle.

local size = 64
local cell = 5

tracer(0)
for y = 0, size - 1 do
    for x = 0, size - 1 do
        if x & y == 0 then
            teleport(-160 + x * cell, -160 + y * cell)
            dot(cell, "darkslateblue")
        elseif (x ~ y) % 7 == 0 then
            teleport(-160 + x * cell, -160 + y * cell)
            dot(2, "lightsteelblue")   -- a faint pattern from xor
        end
    end
end
update()
hideturtle()
print(string.format("5 & 3 = %d, 5 | 3 = %d, 5 ~ 3 = %d, 1 << 4 = %d, ~0 = %d",
    5 & 3, 5 | 3, 5 ~ 3, 1 << 4, ~0))
