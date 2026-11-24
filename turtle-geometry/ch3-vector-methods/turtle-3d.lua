-- Turtle Geometry, 3.4 and 3.5: a three-dimensional turtle.
-- Position P and three perpendicular unit vectors: H (heading), L (left)
-- and U (up). YAW, PITCH and ROLL each rotate two of them in their plane,
-- using the other as Perp. FORWARD projects the new position onto the
-- display with perspective, seen by an eye at e looking along ez, with ey
-- up and ex to the right. line() is the book's DRAWLINE.

-- The book's COS and SIN take degrees; Lua's take radians.
local function cos(angle) return math.cos(math.rad(angle)) end
local function sin(angle) return math.sin(math.rad(angle)) end

-- 3.4.1. (Built in as vector:rotate(angle, perpvector).)
local function rotate(vector, perpvector, angle)
    return cos(angle) * vector + sin(angle) * perpvector
end

-- The eye (3.5.4). LENS is the book's L, the distance from the eye to the
-- display window, renamed so it doesn't collide with the turtle's L.
local ex, ey, ez = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local LENS = 700
local EYE_DISTANCE = 700

-- Turning the eye (III.A): the turtle's rotations, on ex, ey, ez.
local function eye_pan(angle) -- about ey
    local temp = rotate(ez, ex, angle)
    ex = rotate(ex, -ez, angle)
    ez = temp
end

local function eye_tilt(angle) -- about ex
    local temp = rotate(ez, ey, angle)
    ey = rotate(ey, -ez, angle)
    ez = temp
end

eye_pan(-35)
eye_tilt(-25)
local e = -EYE_DISTANCE * ez -- back off along the line of sight to the origin

-- Perspective projection (3.5.4), with the dot product of 3.5.2:
-- L / (ez . r) * (ex . r, ey . r), where r = v - e.
-- (Parallel projection would be just (ex . r, ey . r).)
local function project(v)
    local r = v - e
    return LENS / ez:dot(r) * vec(ex:dot(r), ey:dot(r))
end

-- Turtle state (3.4.3), initialized to the basis x, y, z.
local P = vec(0, 0, 0)
local H = vec(1, 0, 0)
local L = vec(0, 1, 0)
local U = vec(0, 0, 1)
local pen_is_down = true
local p_2d = project(P) -- the book's 2D.P

-- State-change operators.
local function forward(dist)
    P = P + dist * H
    if pen_is_down then
        local new_2d_p = project(P)
        line(p_2d, new_2d_p)
        p_2d = new_2d_p
    end
end

local function back(dist)
    forward(-dist)
end

local function yaw(angle)
    local temp = rotate(H, L, angle)
    L = rotate(L, -H, angle)
    H = temp
end

local function pitch(angle)
    local temp = rotate(H, U, angle)
    U = rotate(U, -H, angle)
    H = temp
end

local function roll(angle)
    local temp = rotate(L, U, angle)
    U = rotate(U, -L, angle)
    L = temp
end

-- PENDOWN projects, to catch up with moves made while the pen was up.
local function penup() pen_is_down = false end
local function pendown()
    pen_is_down = true
    p_2d = project(P)
end

-- JUMPUP and JUMPRIGHT (III.B and exercise 6), for the turtle: jumps along
-- U, and along -L (L points left), without drawing.
local function jumpup(dist)
    P = P + dist * U
    p_2d = project(P)
end

local function jumpright(dist)
    P = P - dist * L
    p_2d = project(P)
end

-- Exercise 6: two candidates for a three-dimensional POLY. The book gives
-- no inputs; try poly1(60, 10, 30, 10) and watch it wind off as a helix
-- toward a vanishing point past the right edge (exercise 7 asks why).
local function poly1(side, roll_angle, yaw_angle, pitch_angle)
    while true do -- REPEAT FOREVER
        forward(side)
        roll(roll_angle)
        yaw(yaw_angle)
        pitch(pitch_angle)
    end
end

local function poly2(side, roll_angle, up, yaw_angle, right_dist, pitch_angle)
    while true do -- REPEAT FOREVER
        forward(side)
        roll(roll_angle)
        jumpup(up)
        yaw(yaw_angle)
        jumpright(right_dist)
        pitch(pitch_angle)
    end
end

-- A cube: a band of four squares, each pitched up from the last.
local function cube(side)
    for _ = 1, 4 do
        for _ = 1, 4 do
            forward(side)
            yaw(90)
        end
        forward(side)
        pitch(90)
    end
end

hideturtle()
pensize(2)
penup()
back(100)
jumpright(100)
jumpup(-100)
pendown()
cube(200)
