-- Programming in Lua, chapter 22: _ENV
-- Every free name x in a chunk means _ENV.x, and _ENV starts as the global
-- table. A chunk loaded with an environment of its own sees that table as
-- its globals instead. Here one drawing runs three times, each in a table
-- whose __index falls back to _G, so only forward and pencolor differ.

local drawing = [[
    pencolor(ink)
    for _ = 1, 5 do
        forward(80)
        right(144)
    end
]]

local function environment(scale, ink)
    local env = setmetatable({ ink = ink }, { __index = _G })
    env.forward = function(n) forward(n * scale) end
    return env
end

speed(0)
pensize(3)
hideturtle()
local runs = { { 0.6, "crimson", -190, 150 }, { 1.2, "seagreen", 60, 150 }, { 2.2, "royalblue", -88, -10 } }
for _, run in ipairs(runs) do
    teleport(run[3], run[4])
    setheading(0)
    load(drawing, "=star", "t", environment(run[1], run[2]))()
end

-- Inside a block, a local _ENV changes what free names mean.
do
    local _ENV = { print = print, label = "free names here look in a small table" }
    print(label, forward)          -- forward is nil in this _ENV
end
