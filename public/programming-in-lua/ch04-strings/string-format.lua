-- Programming in Lua, chapter 4: string.format
-- string.format fills a template: %d for an integer, %5.2f for a float with
-- 2 decimals in 5 columns, %.1f for 1 decimal, %s for a string, %x for hexadecimal.
-- Here it labels each spoke of a star with its angle and its end point.

local spokes = 8
local R = 150

speed(0)
for i = 0, spokes - 1 do
    local angle = i * 360 / spokes
    local x, y = R * cos(angle), R * sin(angle)
    teleport(0, 0)
    setpos(x, y)
    local label = string.format("  %d°  (%.1f, %.1f)  ", angle, x, y)
    write(label, false, x < -1 and "right" or "left", { "Courier", 12 })
end

teleport(-150, -200)
write(string.format("%d spokes, %s, 255 in hex is %x", spokes, "evenly spaced", 255),
      false, "left", { "Arial", 14 })
hideturtle()
