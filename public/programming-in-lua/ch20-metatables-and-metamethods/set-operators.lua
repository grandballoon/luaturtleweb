-- Programming in Lua, chapter 20: metamethods for sets
-- Every set shares one metatable, so every set gets the same operators:
-- a + b is the union, a * b the intersection, a - b the difference,
-- #a counts the members (__len), and a <= b asks if a is a subset (__le).
-- Each row dots the numbers 1 to 24 that are in its set.

local Set = {}
Set.__index = Set

local function new(list)
    local set = setmetatable({}, Set)
    for _, v in ipairs(list) do set[v] = true end
    return set
end

local function where(predicate)
    local list = {}
    for n = 1, 24 do if predicate(n) then list[#list + 1] = n end end
    return new(list)
end

Set.__add = function(a, b)
    local result = new({})
    for k in pairs(a) do result[k] = true end
    for k in pairs(b) do result[k] = true end
    return result
end
Set.__mul = function(a, b)
    local result = new({})
    for k in pairs(a) do result[k] = b[k] end
    return result
end
Set.__sub = function(a, b)
    local result = new({})
    for k in pairs(a) do if not b[k] then result[k] = true end end
    return result
end
Set.__len = function(a)
    local count = 0
    for _ in pairs(a) do count = count + 1 end
    return count
end
Set.__le = function(a, b)
    for k in pairs(a) do if not b[k] then return false end end
    return true
end

local evens = where(function(n) return n % 2 == 0 end)
local threes = where(function(n) return n % 3 == 0 end)
local rows = {
    { "evens", evens }, { "threes", threes },
    { "e + t", evens + threes }, { "e * t", evens * threes }, { "e - t", evens - threes },
}

hideturtle()
local font = { "Courier", 12 }
for n = 1, 24 do
    teleport(-130 + (n - 1) * 14, 150)
    if n % 6 == 0 then write(n, false, "center", { "Arial", 9 }) end
end
for row, entry in ipairs(rows) do
    local name, set = entry[1], entry[2]
    local y = 120 - (row - 1) * 50
    teleport(-200, y - 6)
    write(name, false, "left", font)
    for n = 1, 24 do
        teleport(-130 + (n - 1) * 14, y)
        if set[n] then dot(11, "teal") else dot(3, "lightgray") end
    end
    teleport(200, y - 6)
    write(#set, false, "right", font)
end
print("e * t <= evens: " .. tostring(evens * threes <= evens))
print("evens <= threes: " .. tostring(evens <= threes))
