-- Turtle Geometry, 3.1.5: generalized spirolaterals, GSPIRO.
-- The basic loop goes forward SIDE, 2 SIDE, ... MAX SIDE, turning LEFT
-- after each step except the steps in LIST, where it turns RIGHT.
-- With ANGLE 120, MAX 11 and LIST [3 4 6 7] the loop's vectors sum to
-- 22 (v0 + v1 + v2) = 0, so the figure is unexpectedly closed (figure 3.11).

local function member(item, list)
    for _, x in ipairs(list) do
        if x == item then return true end
    end
    return false
end

local function subgspiro(side, angle, max, list)
    local count = 1
    repeat
        forward(side * count)
        if member(count, list)
            then right(angle)
            else left(angle)
        end
        count = count + 1
    until count > max
end

local function gspiro(side, angle, max, list)
    while true do -- REPEAT FOREVER
        subgspiro(side, angle, max, list)
    end
end

-- Other examples from the chapter:
--   gspiro(10, 90, 8, { 4 })    irregular unexpectedly closed: 8v0 + 10v1 + 8v2 + 10v3
--   Exercise 20, n odd:         gspiro(side, 360 / n, n * n, { n, 2n, ..., n * n })
--   Exercise 21, n odd:         gspiro(side, 360 / n, n * n - 1, { n - 1, 2n - 1, ..., n * n - 1 })
-- (The book gives no SIDE.)

speed(0)
teleport(-70, -85) -- so figure 3.11 comes out centered
gspiro(20, 120, 11, { 3, 4, 6, 7 })
