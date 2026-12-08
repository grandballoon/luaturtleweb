-- Programming in Lua, chapter 5: tables inside tables
-- A field can hold another table, so data can nest as deep as you like.
-- A variable holds a reference to a table, not a copy: change it through one
-- name, and every name that refers to it sees the change.

local sun = { name = "sun", size = 50, color = "gold", x = 0 }
local planets = {
    { name = "inner", size = 16, color = "tomato", x = 110 },
    { name = "outer", size = 28, color = "steelblue", x = 220 },
}
local system = { star = sun, planets = planets }

local outer = system.planets[2]     -- the same table as planets[2]
outer.color = "seagreen"            -- so this changes system.planets[2] too

speed(0)
teleport(-150 + system.star.x, 0)
dot(system.star.size * 2, system.star.color)
for _, p in ipairs(system.planets) do
    teleport(-150 + p.x, 0)
    dot(p.size * 2, p.color)
    teleport(-150 + p.x, -80)
    write(p.name, false, "center", { "Arial", 14 })
end
hideturtle()
