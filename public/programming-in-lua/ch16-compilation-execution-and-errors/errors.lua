-- Programming in Lua, chapter 16: errors
-- error raises an error; its second argument says whom to blame: 1 (the
-- default) is the function that called error, 2 is that function's caller.
-- assert(v, message) raises message when v is false or nil, and returns v.
-- pcall runs a function and returns false and the error instead of
-- stopping. An error can be any value, a table too.

local function polygon(sides, size)
    if type(sides) ~= "number" or sides < 3 then
        error("polygon needs 3 or more sides, got " .. tostring(sides), 2)
    end
    if size > 120 then
        error({ code = "too big", size = size })   -- a table as the error value
    end
    for _ = 1, sides do
        forward(size)
        left(360 / sides)
    end
end

local tries = { { 5, 60 }, { 2, 60 }, { 6, 200 }, { "four", 60 }, { 8, 25 } }

speed(0)
pensize(3)
hideturtle()
for i, try in ipairs(tries) do
    local x = -175 + (i - 1) * 80
    teleport(x, 40)
    local ok, err = pcall(polygon, try[1], try[2])
    teleport(x, -60)
    if ok then
        write("ok", false, "left", { "Arial", 12 })
    elseif type(err) == "table" then
        write(err.code .. ": " .. err.size, false, "left", { "Arial", 12 })
    else
        print(err)
        write("error", false, "left", { "Arial", 12 })
    end
end

-- Level 2 puts the line that called polygon in front of the message.
local _, message = pcall(function()
    polygon(1, 10)                  -- the message names this line
end)
print(message)

-- assert returns its value, so it can guard a conversion in place.
local n = assert(tonumber("12"), "not a number")
print("assert passed " .. n .. " through")
