-- Programming in Lua, chapter 3: the modulo operator
-- a % b is what is left over after dividing a by b, and it is never negative
-- when b is positive. That makes it the natural way to wrap around a clock:
-- 5 hours after 10 o'clock is (10 + 5) % 12 = 3 o'clock.

local R = 150

speed(0)
for hour = 0, 11 do
    local angle = 90 - hour * 30
    teleport(R * cos(angle), R * sin(angle))
    write(hour == 0 and 12 or hour, false, "center", { "Arial", 18 })
end

-- Step around the clock in jumps of 5 hours. The turtle visits every hour
-- before it gets back to 12, because 5 and 12 share no factor. Try 4 or 3.
local jump = 5
local hour = 0
pencolor("crimson")
pensize(2)
teleport(0, R - 25)
repeat
    hour = (hour + jump) % 12
    local angle = 90 - hour * 30
    setpos((R - 25) * cos(angle), (R - 25) * sin(angle))
until hour == 0
hideturtle()
