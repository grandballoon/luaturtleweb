-- Programming in Lua, chapter 10: string.gmatch and captures
-- gmatch walks a string, one match of the pattern at a time. Parentheses
-- in the pattern capture parts of each match, and the for loop gets one
-- variable per capture. '(%a+)%s+(%S+)' is a word, some space, and then
-- any run of characters that aren't space.
-- A tiny turtle language: each command is a word and one argument.

local script = [[
    color crimson   width 3
    fd 100 lt 72  fd 100 lt 72  fd 100 lt 72  fd 100 lt 72  fd 100 lt 72
    color seagreen  jump -40
    fd 60 rt 120  fd 60 rt 120  fd 60 rt 120
]]

local commands = {
    fd = forward,
    lt = left,
    rt = right,
    color = pencolor,
    width = pensize,
    jump = function(n) penup() forward(n) pendown() end,
}

speed(3)
teleport(-50, -100)
for word, argument in script:gmatch("(%a+)%s+(%S+)") do
    local command = commands[word]
    if command then
        command(tonumber(argument) or argument)   -- a number if it reads as one
    else
        print("unknown command: " .. word)
    end
end
hideturtle()
