-- Turtle Geometry, 3.1.4: MULTIPOLY, any number of POLYs interleaved.
-- The input is a list of {side, angle} pairs, one per POLY: a side of each
-- in turn, then around the list again, forever.

local function vector(direction, length)
    setheading(direction)
    forward(length)
end

local function multipoly(input_list)
    local c = 0
    while true do -- REPEAT FOREVER
        for _, pair in ipairs(input_list) do -- REPEAT FOR [SIDE ANGLE] IN INPUT.LIST
            local side, angle = pair[1], pair[2]
            vector(c * angle, side)
        end
        c = c + 1
    end
end

-- The book's example, three POLYs:
--   multipoly({ { 100, 90 }, { 50, 60 }, { 20, 30 } })
-- Figure 3.10, equal-sided QUADRAPOLYs (the book gives only the angles):
--   angles 1, 8, 16, 2      angles 2, 3, 5, 7
--   angles 20, 30, 40, 50   angles 7, 8, 9, 10
local function quadrapoly(side, a1, a2, a3, a4)
    multipoly({ { side, a1 }, { side, a2 }, { side, a3 }, { side, a4 } })
end

-- Not in the book's procedure: start where the figure comes out centered.
-- A POLY that starts at the origin facing right is inscribed in a circle
-- centered at (side / 2, side / 2 * cot(angle / 2)); a MULTIPOLY's center
-- is the sum of its POLYs' centers, as for DUOPOLY in 3.1.4.
local function start_centered(input_list)
    local x, y = 0, 0
    for _, pair in ipairs(input_list) do
        local side, half = pair[1], math.rad(pair[2] / 2)
        x = x + side / 2
        y = y + side / 2 * math.cos(half) / math.sin(half)
    end
    teleport(-x, -y)
end

speed(0)
start_centered({ { 3, 1 }, { 3, 8 }, { 3, 16 }, { 3, 2 } })
quadrapoly(3, 1, 8, 16, 2)
