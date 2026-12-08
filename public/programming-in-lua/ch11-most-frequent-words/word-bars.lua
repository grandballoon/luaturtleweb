-- Programming in Lua, chapter 11: the most frequent words
-- A table counts each word: the word is the key, its count the value.
-- Then a list of the words is sorted with an order function: by count,
-- highest first, and alphabetically when two counts tie.
-- Short words like "the" and "a" are skipped, so the interesting ones show.

local text = [[
The turtle walks forward and the turtle turns left. A turtle that walks
forward and turns the same angle again and again draws a polygon. If the
turtle walks a little farther each time it turns, it draws a spiral. Walk,
turn, walk, turn: every drawing the turtle makes is walking and turning.
]]

local counts = {}
for found in text:gmatch("%a+") do
    local word = found:lower()
    if #word > 3 then
        counts[word] = (counts[word] or 0) + 1
    end
end

local words = {}
for word in pairs(counts) do words[#words + 1] = word end
table.sort(words, function(a, b)
    if counts[a] ~= counts[b] then return counts[a] > counts[b] end
    return a < b
end)

-- The top eight as bars.
local top = math.min(8, #words)
local font = { "Arial", 13 }
hideturtle()
speed(0)
for i = 1, top do
    local word, n = words[i], counts[words[i]]
    local y = 160 - (i - 1) * 42
    teleport(-90, y - 8)
    write(word, false, "right", font)
    teleport(-80, y)
    pensize(24)
    pencolor("steelblue")
    setheading(0)
    forward(n * 40)
    teleport(-80 + n * 40 + 10, y - 8)
    write(n, false, "left", font)
end
