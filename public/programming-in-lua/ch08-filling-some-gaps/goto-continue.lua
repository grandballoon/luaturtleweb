-- Programming in Lua, chapter 8: goto
-- Lua has no "continue", but goto can jump to a label like ::continue::
-- at the end of a loop body, which skips the rest of that pass.
-- Here every third side of the polygon is skipped: the pen lifts over it.

speed(3)
pensize(3)
teleport(-30, -112)
for side = 1, 12 do
    if side % 3 == 0 then
        penup() forward(60) pendown() left(30)
        goto continue
    end
    forward(60)
    left(30)
    ::continue::
end
hideturtle()
