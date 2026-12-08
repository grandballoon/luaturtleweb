-- Programming in Lua, chapter 1: a first program
-- A function that calls itself: n! is n times (n - 1)!, and 0! is 1.
-- Each factorial is printed, and drawn as a bar as tall as its number of digits.

local function fact(n)
    if n == 0 then
        return 1
    else
        return n * fact(n - 1)
    end
end

speed(0)
pensize(8)
for n = 0, 20 do
    local digits = #tostring(fact(n))
    print(n .. "! = " .. fact(n))
    teleport(-200 + n * 20, -150)
    setheading(90)
    forward(digits * 15)
end
hideturtle()
