-- Programming in Lua, chapter 13: string.pack and string.unpack
-- string.pack writes values into a binary string by a format: "i2" is a
-- two-byte signed integer and "<" says little end first. string.unpack
-- reads them back, and also returns where it stopped, so a loop can read
-- one value after another.
-- A star's corners go into bytes and come back out to be drawn.

local corners = {}
for i = 0, 9 do
    local r = i % 2 == 0 and 170 or 70
    corners[#corners + 1] = math.floor(r * cos(90 + i * 36))
    corners[#corners + 1] = math.floor(r * sin(90 + i * 36))
end

local bytes = string.pack("<i2", #corners // 2)
for _, value in ipairs(corners) do
    bytes = bytes .. string.pack("<i2", value)
end
print(#bytes .. " bytes: " .. bytes:sub(1, 8):gsub(".", function(c)
    return string.format("%02X ", c:byte())
end) .. "...")

local count, position = string.unpack("<i2", bytes)
local points = {}
for i = 1, count do
    local x, y
    x, y, position = string.unpack("<i2i2", bytes, position)
    points[i] = { x, y }
end

speed(0)
pensize(3)
pencolor("goldenrod")
fillcolor("lightyellow")
teleport(points[count][1], points[count][2])
begin_fill()
for i = 1, count do setpos(points[i][1], points[i][2]) end
end_fill()
hideturtle()
