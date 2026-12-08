-- Programming in Lua, chapter 9: closures
-- newCounter returns a function that keeps counting after newCounter has
-- returned: the function reaches the local count of the call that made it.
-- A function together with the variables it reaches is a closure, and each
-- call to newCounter makes a new count for its closure.
-- Two counters draw two spirals; the right one only counts every other side.

local function newCounter()
    local count = 0
    return function()
        count = count + 1
        return count
    end
end

local left_count, right_count = newCounter(), newCounter()

speed(0)
pensize(2)
teleport(-110, 0)
pencolor("crimson")
for _ = 1, 36 do
    forward(3 * left_count())
    left(90)
end

teleport(110, 0)
pencolor("royalblue")
for side = 1, 36 do
    local n = right_count()
    if side % 2 == 0 then right_count() end   -- an extra count on even sides
    forward(1.5 * n)
    left(90)
end

-- Each closure kept its own count: calling one again gives its next number.
print("next left count: " .. left_count() .. ", next right count: " .. right_count())
hideturtle()
