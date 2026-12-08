-- Programming in Lua, chapter 1: types and values
-- Every value carries its own type, and type() tells you which.
-- A variable has no type; it just holds whatever value you last gave it.

local values = { 42, 3.14, "hello", true, print, {} }

hideturtle()
for i, v in ipairs(values) do
    teleport(-200, 150 - i * 45)
    write(tostring(v) .. "  is a  " .. type(v), false, "left", { "Arial", 18 })
end

-- nil is a type too: a global you never set has the value nil.
teleport(-200, -180)
write("never_set  is a  " .. type(never_set), false, "left", { "Arial", 18 })
