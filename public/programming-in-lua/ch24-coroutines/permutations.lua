-- Programming in Lua, chapter 24: a recursive generator
-- permgen puts each element last in turn and permutes the rest, yielding
-- at the bottom of the recursion. A yield from deep inside nested calls
-- still goes straight back to whoever resumed the coroutine, so the loop
-- below gets one finished permutation per call.

local function permgen(list, n)
    n = n or #list
    if n <= 1 then
        coroutine.yield(list)
    else
        for i = 1, n do
            list[n], list[i] = list[i], list[n]
            permgen(list, n - 1)
            list[n], list[i] = list[i], list[n]
        end
    end
end

local function permutations(list)
    return coroutine.wrap(function() permgen(list) end)
end

local colors = { "crimson", "gold", "seagreen", "royalblue" }

speed(0)
hideturtle()
local count = 0
for p in permutations(colors) do
    local column, row = count % 4, count // 4
    for i, color in ipairs(p) do
        teleport(-180 + column * 100 + (i - 1) * 18, 160 - row * 60)
        dot(16, color)
    end
    count = count + 1
end
print(count .. " permutations of " .. #colors .. " colors")
