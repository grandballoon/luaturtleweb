-- Programming in Lua, chapter 4: the string library
-- # gives a string's length, .. joins strings, and string.rep, upper,
-- reverse and sub make new strings (strings never change in place).
-- s:upper() is a shorter way to write string.upper(s).

local s = "turtle"

local lines = {
    '#s               = ' .. #s,
    's .. "s"         = ' .. s .. "s",
    's:upper()        = ' .. s:upper(),
    's:reverse()      = ' .. s:reverse(),
    's:sub(1, 4)      = ' .. s:sub(1, 4),
    's:sub(-3)        = ' .. s:sub(-3),
    's:rep(3, "-")    = ' .. s:rep(3, "-"),
    '"10" + 1         = ' .. "10" + 1,
    'tostring(10)..1  = ' .. tostring(10) .. 1,
}

hideturtle()
for i, text in ipairs(lines) do
    teleport(-190, 170 - i * 34)
    write(text, false, "left", { "Courier", 13 })
end
