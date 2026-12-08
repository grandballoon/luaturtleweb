-- Programming in Lua, chapter 18: iterators and closures
-- An iterator is a function the generic for calls again and again; each
-- call gives the next values, and nil ends the loop. A closure keeps the
-- iterator's place between calls.
-- corners(n, r) gives each corner of a regular polygon, one per call.

local function corners(n, radius)
    local i = 0
    return function()
        i = i + 1
        if i <= n then
            local angle = 90 + i * 360 / n
            return i, radius * cos(angle), radius * sin(angle)
        end
    end
end

speed(0)
pensize(2)
for n = 3, 8 do
    pencolor(n % 2 == 0 and "royalblue" or "crimson")
    local radius = 25 + (n - 3) * 32
    teleport(0, radius)
    for _, x, y in corners(n, radius) do
        setpos(x, y)
    end
end
hideturtle()

-- The for loop only needs a function, so we can call one by hand too.
local next_corner = corners(4, 10)
print(next_corner())
print(next_corner())
