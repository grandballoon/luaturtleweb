-- Programming in Lua, chapter 22: catching undeclared globals
-- Reading a global nobody set gives nil, so a misspelled name fails
-- quietly. A metatable on _G can catch it: __index runs on reading a
-- missing global, __newindex on creating a new one. declare uses rawset,
-- which writes the table without calling the metamethod.

local function declare(name, value)
    rawset(_G, name, value)
end

setmetatable(_G, {
    __newindex = function(_, name)
        error("assigning to undeclared global '" .. name .. "'", 2)
    end,
    __index = function(_, name)
        error("reading undeclared global '" .. name .. "'", 2)
    end,
})

declare("size", 50)
declare("sides", 6)

speed(0)
pensize(3)
pencolor("teal")
hideturtle()
teleport(-120, -40)
for _ = 1, sides do
    forward(size)
    left(360 / sides)
end

-- Two slips the metatable catches:
local ok, err = pcall(function() teleport(60, -40) for _ = 1, sides do forward(sise) left(60) end end)
print(err)
ok, err = pcall(function() colour = "red" end)
print(err)

-- An assignment to a declared global is fine.
size = 30
teleport(60, -40)
pencolor("crimson")
for _ = 1, sides do
    forward(size)
    left(360 / sides)
end
