-- Programming in Lua, chapter 10: UTF-8
-- A Lua string is bytes. A character outside ASCII, like π, takes two to
-- four of them, so #s counts bytes while utf8.len(s) counts characters.
-- utf8.codes walks a string one character at a time, giving each one's
-- byte position and code point; utf8.char turns code points back into text.

local text = "Lua ♥ π ≈ 3.14 ✓"
print("#text = " .. #text .. " bytes, utf8.len(text) = " .. utf8.len(text) .. " characters")

-- Each character around a circle, with its code point under it.
local count = utf8.len(text)
local i = 0
hideturtle()
for position, code in utf8.codes(text) do
    local angle = 90 - i * 360 / count
    local x, y = 150 * cos(angle), 150 * sin(angle)
    teleport(x, y)
    write(utf8.char(code), false, "center", { "Arial", 22 })
    teleport(x, y - 16)
    write(code, false, "center", { "Arial", 9 })
    i = i + 1
end

-- utf8.char takes any number of code points.
teleport(0, -10)
write(utf8.char(72, 105, 0x1F422), false, "center", { "Arial", 28 })
