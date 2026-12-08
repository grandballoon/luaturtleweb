-- Programming in Lua, chapter 5: tables as counters
-- Any value can be a key. count[letter] starts out nil, so (count[letter] or 0)
-- turns "never seen" into 0. pairs() visits every key; ipairs() walks 1, 2, 3...

local text = "the quick brown fox jumps over the lazy dog the end"

local count = {}
for letter in text:gmatch("%a") do
    count[letter] = (count[letter] or 0) + 1
end

speed(0)
pensize(10)
local alphabet = "abcdefghijklmnopqrstuvwxyz"
for i = 1, #alphabet do
    local letter = alphabet:sub(i, i)
    local x = -202 + i * 15
    teleport(x, -140)
    write(letter, false, "center", { "Courier", 12 })
    teleport(x, -115)
    setpos(x, -115 + 30 * (count[letter] or 0))
end
hideturtle()

for letter, n in pairs(count) do
    if n > 3 then print(letter .. " appears " .. n .. " times") end
end
