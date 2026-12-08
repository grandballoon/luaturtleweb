-- Programming in Lua, chapter 20: __index for default values
-- Reading a field a table lacks gives nil, unless its metatable has an
-- __index. Then Lua looks there: in a table, here the defaults. The field
-- isn't copied: rawget(t, k) reads only the table itself, and shows nil.
-- Each shape gives only the fields it changes.

local defaults = { sides = 4, size = 60, color = "slategray", width = 2 }
local with_defaults = { __index = defaults }

local shapes = {
    {},
    { sides = 3, color = "crimson" },
    { size = 35, sides = 8 },
    { color = "darkorange", width = 6 },
    { sides = 6, size = 40, color = "seagreen" },
}

speed(0)
hideturtle()
for i, shape in ipairs(shapes) do
    setmetatable(shape, with_defaults)
    teleport(-200 + (i - 1) * 82, -30)
    pencolor(shape.color)
    pensize(shape.width)
    for _ = 1, shape.sides do
        forward(shape.size)
        left(360 / shape.sides)
    end
end

local first = shapes[1]
print("first.sides = " .. first.sides .. ", rawget(first, \"sides\") = " .. tostring(rawget(first, "sides")))

-- Changing a default changes every shape that didn't set its own.
defaults.color = "purple"
print("now shapes[3].color = " .. shapes[3].color)
