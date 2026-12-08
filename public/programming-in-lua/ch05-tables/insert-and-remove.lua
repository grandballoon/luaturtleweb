-- Programming in Lua, chapter 5: table.insert and table.remove
-- table.insert(t, v) adds v at the end; table.remove(t) takes the last one off.
-- Used together they make a stack: last in, first out.
-- table.insert(t, 1, v) and table.remove(t, 1) work at the front instead.

local stack = {}
for _, color in ipairs({ "red", "orange", "gold", "green", "blue" }) do
    table.insert(stack, color)
end

speed(0)
local function show(y, label)
    teleport(-200, y)
    write(label, false, "left", { "Arial", 14 })
    for i, color in ipairs(stack) do
        teleport(-20 + i * 40, y + 8)
        dot(34, color)
    end
end

show(120, "five pushed")
table.remove(stack)
table.remove(stack)
show(40, "popped two")
table.insert(stack, 1, "purple")
show(-40, "purple at the front")
table.remove(stack, 1)
show(-120, "front removed")
hideturtle()
