-- Programming in Lua, chapter 13: reading the bits of an integer
-- (n >> b) & 1 is bit b of n: shift it down to the bottom, then keep only
-- that bit. Each row shows a number's eight lowest bits, a filled dot for
-- 1, and the row's Hamming weight, how many of its bits are 1.
-- Integers wrap around: math.maxinteger + 1 is math.mininteger, and
-- math.ult compares two integers as if they were unsigned.

local numbers = { 1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144 }
local font = { "Courier", 13 }

local function weight(n)
    local count = 0
    while n ~= 0 do
        count = count + (n & 1)
        n = n >> 1          -- a logical shift: zeros come in from the left
    end
    return count
end

hideturtle()
for row, n in ipairs(numbers) do
    local y = 170 - (row - 1) * 32
    teleport(-120, y - 7)
    write(n, false, "right", font)
    for b = 7, 0, -1 do
        teleport(-90 + (7 - b) * 28, y)
        if (n >> b) & 1 == 1 then dot(20, "darkorange") else dot(8, "lightgray") end
    end
    teleport(150, y - 7)
    write(weight(n), false, "left", font)
end

print(string.format("math.maxinteger = 0x%X", math.maxinteger))
print("math.maxinteger + 1 == math.mininteger: " .. tostring(math.maxinteger + 1 == math.mininteger))
-- Read as unsigned, -1 is all 1 bits, the biggest number of all:
print(string.format("-1 = 0x%X, and math.ult(1, -1) is %s", -1, tostring(math.ult(1, -1))))
