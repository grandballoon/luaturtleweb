-- Programming in Lua, chapter 10: string.gsub with a table
-- When gsub's replacement is a table, each match is looked up in it and
-- replaced by what it finds. A match the table has no entry for (here + and
-- -) stays as it was. gsub also returns how many matches it replaced.
-- Rewriting every F as a small path, again and again, grows a Koch curve.

local rules = { F = "F+F-F-F+F" }

local path = "F"
for _ = 1, 3 do
    path = path:gsub(".", rules)
end

local _, lines = path:gsub("F", "F")
print(#path .. " characters, " .. lines .. " lines")

speed(0)
pensize(2)
pencolor("teal")
teleport(-189, -70)
for move in path:gmatch(".") do
    if move == "F" then forward(14)
    elseif move == "+" then left(90)
    else right(90) end
end
hideturtle()
