-- Programming in Lua, chapter 23: the garbage collector
-- collectgarbage("count") says how much memory Lua is using, in kilobytes.
-- A table no one can reach any more is garbage, and collectgarbage()
-- frees it. A weak table (__mode = "k" for weak keys) doesn't keep its
-- keys alive, and __gc on a metatable runs when its table is collected.
-- The bars show memory as the program builds lists, then lets them go.

local samples = {}
local function sample() samples[#samples + 1] = collectgarbage("count") end

collectgarbage()
sample()
local held = {}
for i = 1, 8 do
    local list = {}
    for j = 1, 2000 do list[j] = { i, j } end
    held[i] = list
    sample()
end
held = nil                     -- nothing reaches the lists now
collectgarbage()
sample()

local low, high = math.huge, 0
for _, kb in ipairs(samples) do low, high = math.min(low, kb), math.max(high, kb) end
speed(0)
hideturtle()
pensize(26)
for i, kb in ipairs(samples) do
    teleport(-180 + (i - 1) * 36, -150)
    setheading(90)
    pencolor(i == #samples and "seagreen" or "steelblue")
    forward(20 + 280 * (kb - low) / (high - low))
end

-- Weak keys: the entry goes once its key is garbage.
local notes = setmetatable({}, { __mode = "k" })
local key = {}
notes[key] = "kept while key is alive"
notes[{}] = "this key is garbage at once"
collectgarbage()
local count = 0
for _ in pairs(notes) do count = count + 1 end
print("entries left in the weak table: " .. count)

-- A finalizer runs when its table is collected.
setmetatable({}, { __gc = function() print("__gc: a table was collected") end })
collectgarbage()
print(string.format("memory went from %.0f KB to %.0f KB and back to %.0f KB", samples[1], high, samples[#samples]))
