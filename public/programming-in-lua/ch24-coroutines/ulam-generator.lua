-- Programming in Lua, chapter 24: coroutines as generators
-- coroutine.wrap makes a coroutine you call like a function: each call
-- resumes it and returns what it yields. A generator yields its values one
-- at a time, and keeps its place in between, here a square spiral of cells.
-- The primes along the spiral line up on diagonals: Ulam's spiral.

local function spiral()
    return coroutine.wrap(function()
        local x, y, dx, dy = 0, 0, 1, 0
        local run = 1
        while true do
            for _ = 1, 2 do
                for _ = 1, run do
                    coroutine.yield(x, y)
                    x, y = x + dx, y + dy
                end
                dx, dy = -dy, dx            -- a quarter turn left
            end
            run = run + 1
        end
    end)
end

local function is_prime(n)
    if n < 2 then return false end
    for d = 2, math.floor(math.sqrt(n)) do
        if n % d == 0 then return false end
    end
    return true
end

local next_cell = spiral()
tracer(0)
for n = 1, 61 * 61 do
    local x, y = next_cell()
    if is_prime(n) then
        teleport(x * 6, y * 6)
        dot(5, "darkslateblue")
    end
end
update()
hideturtle()
