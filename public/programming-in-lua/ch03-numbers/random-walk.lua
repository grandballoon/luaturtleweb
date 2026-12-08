-- Programming in Lua, chapter 3: math.random
-- math.random() gives a float in [0, 1); math.random(n) an integer from 1 to n;
-- math.random(m, n) an integer from m to n. Each step the turtle turns a random
-- quarter turn and walks a random length.

speed(0)
pensize(2)
for step = 1, 400 do
    pencolor(math.random(), 0.5, 1 - step / 400)
    setheading(90 * math.random(0, 3))
    forward(math.random(5, 15))
    -- math.abs and math.max keep the walk on the canvas
    if math.max(math.abs(xcor()), math.abs(ycor())) > 180 then home() end
end
hideturtle()
