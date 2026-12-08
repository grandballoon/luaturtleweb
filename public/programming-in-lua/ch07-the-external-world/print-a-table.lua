-- Programming in Lua, chapter 7: writing output
-- The book writes with io.write; here print() goes to the terminal under the
-- canvas. print puts a tab between its arguments and a newline at the end.
-- For neat columns, build each line with string.format first.

local shapes = {
    { name = "triangle", sides = 3 },
    { name = "square",   sides = 4 },
    { name = "hexagon",  sides = 6 },
    { name = "octagon",  sides = 8 },
}

print("plain print:", "a", 1, true)
print(string.format("%-10s %5s %8s", "shape", "sides", "turn"))
for _, s in ipairs(shapes) do
    print(string.format("%-10s %5d %8.1f", s.name, s.sides, 360 / s.sides))
end

-- The same table, drawn.
speed(0)
for i, s in ipairs(shapes) do
    teleport(-250 + i * 100, -40)
    for _ = 1, s.sides do
        forward(160 / s.sides)
        left(360 / s.sides)
    end
end
hideturtle()
