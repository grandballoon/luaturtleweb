-- Programming in Lua, chapter 24: producers, filters and consumers
-- The consumer is in charge: it asks for each value, and the producer
-- runs only until it yields that one. A filter sits between them: it asks
-- the producer and yields to the consumer. Each stage is a plain loop that
-- doesn't know who is on either side.

local function producer()
    return coroutine.wrap(function()
        for _ = 1, 300 do coroutine.yield(math.random(-60, 60)) end
    end)
end

-- Averages the last few turns, so the path is smooth instead of jagged.
local function smooth(source, width)
    return coroutine.wrap(function()
        local recent = {}
        for turn in source do
            recent[#recent + 1] = turn
            if #recent > width then table.remove(recent, 1) end
            local sum = 0
            for _, t in ipairs(recent) do sum = sum + t end
            coroutine.yield(sum / #recent)
        end
    end)
end

local function draw(source, color)
    pencolor(color)
    teleport(0, 0)
    setheading(0)
    for turn in source do
        left(turn)
        forward(6)
        if math.abs(xcor()) > 190 or math.abs(ycor()) > 190 then
            setheading(towards(0, 0))
        end
    end
end

speed(0)
pensize(2)
hideturtle()
draw(producer(), "lightgray")                 -- every turn as it comes
draw(smooth(producer(), 8), "crimson")        -- the same kind of turns, smoothed
