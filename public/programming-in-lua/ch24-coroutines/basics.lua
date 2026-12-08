-- Programming in Lua, chapter 24: coroutine basics
-- coroutine.create makes a coroutine from a function; resume runs it until
-- it calls yield, and resume returns what was yielded. The next resume
-- continues right after the yield, and its arguments become yield's
-- results. coroutine.status says "suspended", "running" or "dead".
-- The coroutine draws one side per resume; between sides the main program
-- puts a dot where it stopped.

local walker = coroutine.create(function(sides)
    local side = 0
    while side < sides do
        side = side + 1
        local length = coroutine.yield(side)   -- what the next resume passes in
        pencolor("royalblue")
        forward(length)
        left(360 / sides)
    end
    return "done after " .. side .. " sides"
end)

speed(3)
pensize(3)
teleport(-60, -120)
local _, side = coroutine.resume(walker, 7)     -- starts it: sides = 7
while coroutine.status(walker) == "suspended" do
    dot(14, "crimson")
    local ok, result = coroutine.resume(walker, 50 + side * 6)
    if coroutine.status(walker) == "dead" then print(result) end
    side = result
end
print("status now: " .. coroutine.status(walker))
print("resuming a dead coroutine: ", coroutine.resume(walker))
hideturtle()
