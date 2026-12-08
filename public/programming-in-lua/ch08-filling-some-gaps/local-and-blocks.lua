-- Programming in Lua, chapter 8: local variables and blocks
-- A local lives only inside the block that declares it: a do ... end, a
-- loop body, a function. Inside, it hides any outer variable with the same
-- name; once the block ends, the outer one is back.

local size = 40
speed(0)

do
    local size = 120          -- a different variable, only inside this do block
    pencolor("crimson")
    teleport(-200, -60)
    for _ = 1, 4 do forward(size) left(90) end
end

pencolor("steelblue")         -- back outside: size is 40 again
teleport(0, -60)
for _ = 1, 4 do forward(size) left(90) end

-- The loop variable i is local to its loop, too: after the loop it is gone.
for i = 1, 3 do teleport(60 + i * 40, 0) dot(20, "gold") end
print("i after the loop:", i)  -- nil
hideturtle()
