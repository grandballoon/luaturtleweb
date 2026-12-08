-- Programming in Lua, chapter 5: table constructors
-- {x = 1, y = 2} builds a record: p.x and p["x"] are the same field.
-- { a, b, c } builds a list: its items sit at keys 1, 2, 3, and #list is 3.
-- A list of records is a natural way to store a shape.

local house = {
    { x = -100, y = -100 },
    { x =  100, y = -100 },
    { x =  100, y =   40 },
    { x =    0, y =  140 },
    { x = -100, y =   40 },
}

speed(3)
pensize(3)
teleport(house[#house].x, house[#house].y)   -- start at the last corner
for i = 1, #house do
    setpos(house[i].x, house[i].y)
    dot(10, "crimson")
end
hideturtle()
