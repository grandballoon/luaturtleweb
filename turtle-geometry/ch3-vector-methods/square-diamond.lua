-- Turtle Geometry, 3.1: SQUARE and DIAMOND as displacements (figure 3.1).
-- DISPLACE.BY moves the turtle by a vector, whatever way it is facing:
-- absolute in direction, relative in position. The two shapes are the same
-- intrinsically; only the vectors handed to the turtle differ.

local function displace_by(v)
    setpos(vec(position()) + v)
end

local s = 120
local d = s / math.sqrt(2)

local S1, S2, S3, S4 = vec(s, 0), vec(0, s), vec(-s, 0), vec(0, -s)
local D1, D2, D3, D4 = vec(d, d), vec(-d, d), vec(-d, -d), vec(d, -d)

local function square()
    displace_by(S1)
    displace_by(S2)
    displace_by(S3)
    displace_by(S4)
end

local function diamond()
    displace_by(D1)
    displace_by(D2)
    displace_by(D3)
    displace_by(D4)
end

pensize(3)
teleport(-180, -60)
square()
teleport(90, -85)
diamond()
