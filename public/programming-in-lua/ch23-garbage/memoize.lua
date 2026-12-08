-- Programming in Lua, chapter 23: memoizing with a weak table
-- A memo table keeps each result so a call with the same argument doesn't
-- compute it again. With __mode = "v" its values are weak: an entry the
-- rest of the program no longer uses can be collected, so the memo can't
-- keep every result alive forever.

local made = 0
local cache = setmetatable({}, { __mode = "v" })

local function style(name)
    local result = cache[name]
    if result == nil then
        made = made + 1
        local hue = 0
        for i = 1, #name do hue = (hue * 31 + name:byte(i)) % 360 end
        result = { r = 0.5 + 0.45 * cos(hue), g = 0.5 + 0.45 * cos(hue - 120),
                   b = 0.5 + 0.45 * cos(hue + 120), width = 2 + #name % 6 }
        cache[name] = result
    end
    return result
end

local words = { "lua", "turtle", "garbage", "weak", "lua", "turtle", "lua", "memo", "weak", "lua" }

speed(0)
hideturtle()
for i, word in ipairs(words) do
    local s = style(word)
    pencolor(s.r, s.g, s.b)
    pensize(s.width)
    teleport(-180, 180 - i * 32)
    forward(250)
    teleport(90, 172 - i * 32)
    write(word, false, "left", { "Arial", 12 })
end

local function entries()
    local count = 0
    for _ in pairs(cache) do count = count + 1 end
    return count
end

print(#words .. " calls, " .. made .. " styles made, " .. entries() .. " in the cache")
local keep = style("turtle")      -- the only result still in use
collectgarbage()
print("after collectgarbage(): " .. entries() .. " in the cache, and it's " .. tostring(cache.turtle == keep))
