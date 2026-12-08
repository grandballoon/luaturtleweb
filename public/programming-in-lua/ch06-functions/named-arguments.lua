-- Programming in Lua, chapter 6: named arguments
-- Lua has no named parameters, but a function can take one table instead.
-- When that table is the only argument, the parentheses can go:
-- box{ width = 100 } means box({ width = 100 }). Missing fields get defaults.

local function box(options)
    local w = options.width or 80
    local h = options.height or w
    teleport(options.x or 0, options.y or 0)
    pencolor(options.color or "black")
    fillcolor(options.fill or "white")
    begin_fill()
    for _ = 1, 2 do
        forward(w) left(90)
        forward(h) left(90)
    end
    end_fill()
end

speed(0)
pensize(3)
box{ x = -200, y = -50 }
box{ x = -100, y = -50, width = 90, fill = "gold" }
box{ x = 20, y = -50, width = 170, height = 60, color = "steelblue", fill = "lightblue" }
hideturtle()
