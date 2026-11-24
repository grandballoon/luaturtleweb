-- Turtle Geometry, 3.3: a planar turtle built from vectors.
-- Its state is a position vector P and a unit heading vector H. FORWARD
-- adds DISTANCE * H to P; LEFT rotates H by the rotation formula
--   Rotate(v, A) = (cos A) v + (sin A) Perp(v).
-- The real turtle only serves as the graphics system: line() is the book's
-- DRAWLINE.

-- The book's COS and SIN take degrees; Lua's take radians.
local function cos(angle) return math.cos(math.rad(angle)) end
local function sin(angle) return math.sin(math.rad(angle)) end

-- Subprocedures used in computing rotations (3.2.2). Vectors add and scale
-- with + and *, the book's ADD and MULTIPLY. (vec also has these built in,
-- as v:perp() and v:rotate(angle).)
local function perp(v)
    return vec(-v.y, v.x)
end

local function rotate(vector, angle)
    return cos(angle) * vector + sin(angle) * perp(vector)
end

-- Turtle state.
local P = vec(0, 0)
local H = vec(1, 0)
local pen_is_down = true

-- State-change operators.
local function forward(distance)
    local new_p = P + distance * H
    if pen_is_down then line(P, new_p) end
    P = new_p
end

local function back(distance)
    forward(-distance)
end

local function left(angle)
    H = rotate(H, angle)
end

local function right(angle)
    left(-angle)
end

-- Exercise 1: the pen.
local function penup() pen_is_down = false end
local function pendown() pen_is_down = true end

-- Exercise 3: reading the state back. HEADING is H's angle from the x axis.
local atan2 = math.atan2 or math.atan
local function xcor() return P.x end
local function ycor() return P.y end
local function heading() return math.deg(atan2(H.y, H.x)) % 360 end

-- A POLY drawn by the vector turtle: a five-pointed star, centered by
-- starting from a vertex 131 steps from the middle.
local function poly(side, angle)
    while true do -- REPEAT FOREVER
        forward(side)
        left(angle)
    end
end

hideturtle()
pensize(2)
penup()
left(18)
back(131)
right(18)
pendown()
print("vector turtle at", xcor(), ycor(), "heading", heading())
poly(250, 144)
