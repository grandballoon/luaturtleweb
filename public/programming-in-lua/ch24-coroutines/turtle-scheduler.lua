-- Programming in Lua, chapter 24: taking turns
-- Each turtle's drawing is a coroutine that yields after every side. A
-- dispatcher resumes them one after another until all are dead, so four
-- drawings grow at the same time. No turtle runs while another does: each
-- gives up its turn by yielding. (Chapter 26 builds this into a scheduler
-- for downloads that wait on the network.)

local function polygon_task(t, sides, size, repeats)
    return coroutine.create(function()
        for _ = 1, repeats do
            for _ = 1, sides do
                t:forward(size)
                t:left(360 / sides)
                coroutine.yield()
            end
            t:left(360 / repeats)
        end
    end)
end

local function turtle_at(x, y, color)
    local t = Turtle()
    t:speed(0)
    t:pensize(2)
    t:pencolor(color)
    t:teleport(x, y)
    return t
end

local tasks = {
    polygon_task(turtle_at(-100, 100, "crimson"), 3, 60, 12),
    polygon_task(turtle_at(100, 100, "seagreen"), 4, 45, 10),
    polygon_task(turtle_at(-100, -100, "royalblue"), 5, 35, 9),
    polygon_task(turtle_at(100, -100, "darkorange"), 6, 30, 8),
}

local turns = 0
while #tasks > 0 do
    for i = #tasks, 1, -1 do
        coroutine.resume(tasks[i])
        turns = turns + 1
        if coroutine.status(tasks[i]) == "dead" then table.remove(tasks, i) end
    end
end
hideturtle()
print(turns .. " turns handed out")
