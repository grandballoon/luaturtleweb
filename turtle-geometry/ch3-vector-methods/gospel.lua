-- Turtle Geometry, 3.1.5: GOSPEL, after Bill Gosper and Richard Schroeppel.
-- Each turn doubles: ANGLE, 2 ANGLE, 4 ANGLE, ... With ANGLE 40 the turns,
-- modulo 360, repeat every 6 steps (the order of 2 modulo 9), and the loop
-- closes (figure 3.12a). With ANGLE 10 two extra steps come first, a tail
-- leading into the same loop (figure 3.12b).
--
-- One change from the book: the doubled angle is reduced modulo 360, as the
-- book does when it lists the turns. Doubling forever would overflow to
-- infinity after about a thousand steps; the turns are the same either way.

local function gospel(side, angle)
    left(angle)
    forward(side)
    return gospel(side, (2 * angle) % 360) -- a tail call, so it can go on forever
end

-- Figure 3.12: gospel(300, 40) and gospel(300, 10). Here at half that size,
-- so they fit the canvas.

speed(0)
teleport(15, -85) -- so figure 3.12a comes out centered
gospel(150, 40)
