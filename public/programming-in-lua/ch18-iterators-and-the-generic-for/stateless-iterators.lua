-- Programming in Lua, chapter 18: stateless iterators and the generic for
-- "for a, b in f, s, c do" calls f(s, c) for each pass, and the first value
-- it returns becomes the next c. The iterator keeps no state of its own,
-- so one function serves every loop. ipairs works this way, and so does
-- pairs: it returns next, the table and nil.
-- fromto(a, b, step) is a stateless iterator like a numeric for.

local function step_iter(state, i)
    i = i + state.step
    if i <= state.last then return i end
end

local function fromto(first, last, step)
    step = step or 1
    return step_iter, { last = last, step = step }, first - step
end

speed(0)
pensize(2)
hideturtle()
teleport(0, 0)
for size in fromto(6, 240, 12) do
    pencolor(size / 240, 0.3, 1 - size / 240)
    forward(size)
    left(91)
end

-- The same loop without fromto, spelled out by hand.
local f, s, c = fromto(1, 3)
while true do
    c = f(s, c)
    if c == nil then break end
    print("by hand: " .. c)
end

-- next is the stateless iterator under pairs.
for key, value in next, { shape = "spiral", turn = 91 } do
    print(key, value)
end
