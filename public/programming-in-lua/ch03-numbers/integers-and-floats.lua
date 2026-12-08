-- Programming in Lua, chapter 3: integers and floats
-- Lua numbers come in two subtypes. 3 is an integer, 3.0 is a float,
-- yet 3 == 3.0 is true. math.type() tells them apart.
-- / always gives a float; // rounds down and keeps integers as integers.

local lines = {
    "math.type(3)      = " .. math.type(3),
    "math.type(3.0)    = " .. math.type(3.0),
    "3 == 3.0          = " .. tostring(3 == 3.0),
    "7 / 2             = " .. 7 / 2,
    "7 // 2            = " .. 7 // 2,
    "7.0 // 2          = " .. 7.0 // 2,
    "-7 // 2           = " .. -7 // 2,
    "2^10              = " .. 2^10,
    "maxinteger + 1 == mininteger = " .. tostring(math.maxinteger + 1 == math.mininteger),
}

hideturtle()
for i, text in ipairs(lines) do
    teleport(-190, 170 - i * 34)
    write(text, false, "left", { "Courier", 13 })
end
