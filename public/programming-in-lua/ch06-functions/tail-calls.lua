-- Programming in Lua, chapter 6: proper tail calls
-- When a function ends with "return f(...)", Lua does not keep the caller
-- around, so the chain of calls can go on as long as it likes without running
-- out of stack. Here two functions hand off to each other until steps run out.

local turn_left, turn_right

function turn_left(length, steps)
    if steps == 0 then return end
    left(91) forward(length)
    return turn_right(length + 3, steps - 1)
end

function turn_right(length, steps)
    if steps == 0 then return end
    left(89) forward(length)
    return turn_left(length + 3, steps - 1)
end

speed(0)
pencolor("teal")
turn_left(2, 120)
hideturtle()

-- A million calls deep, and still no stack overflow, because each call is
-- a tail call. Take away the "return" and Lua would have to remember them all.
local function count_down(n)
    if n == 0 then return "made it to zero" end
    return count_down(n - 1)
end
print(count_down(1000000))
