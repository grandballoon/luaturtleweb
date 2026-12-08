-- Programming in Lua, chapter 8: while, repeat and numeric for
-- while checks its condition before each pass; repeat ... until checks after,
-- so its body always runs at least once, and can see the body's locals.
-- for i = first, last, step counts, and the step can be negative.

speed(0)
pensize(2)

-- while: a spiral that grows until it would leave its corner
pencolor("crimson")
teleport(-140, 0)
local side = 4
while side < 100 do
    forward(side) left(90)
    side = side + 4
end

-- repeat: turn until the heading comes back to where it started
pencolor("seagreen")
teleport(40, 40)
setheading(0)
local turned = 0
repeat
    forward(120) left(144)
    turned = turned + 144
    local back_home = turned % 360 == 0
until back_home

-- for with a negative step: circles that shrink
pencolor("steelblue")
for r = 80, 10, -10 do
    teleport(0, -200)
    circle(r)
end
hideturtle()
