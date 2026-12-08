-- Programming in Lua, chapter 18: traversing a table in order
-- pairs gives a table's keys in no particular order. To go in order,
-- copy the keys into a list, sort the list, and walk it, all inside an
-- iterator, so the loop reads like any other for.

local function pairs_by_keys(t, order)
    local keys = {}
    for key in pairs(t) do keys[#keys + 1] = key end
    table.sort(keys, order)
    local i = 0
    return function()
        i = i + 1
        if keys[i] ~= nil then return keys[i], t[keys[i]] end
    end
end

local paint = {
    teal = 48, crimson = 70, gold = 25, orchid = 55,
    slategray = 35, tomato = 62, olive = 42, navy = 30,
}

speed(0)
hideturtle()
local y = 165
for name, size in pairs_by_keys(paint) do
    teleport(-60, y)
    dot(size * 0.5, name)
    teleport(-20, y - 7)
    pencolor("black")
    write(name .. "  " .. size, false, "left", { "Arial", 13 })
    y = y - 45
end

-- Any order function works: here, the biggest first.
local order = {}
for name in pairs_by_keys(paint, function(a, b) return paint[a] > paint[b] end) do
    order[#order + 1] = name
end
print("by size: " .. table.concat(order, ", "))
