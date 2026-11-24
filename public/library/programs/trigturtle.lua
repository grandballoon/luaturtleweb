-- TrigTurtle: a turtle that knows the trigonometry of its own circles
-- TrigTurtle.new() makes a turtle with every usual method (forward, left,
-- circle, pencolor, ...) plus three circles that draw a little more:
--
--   t:tancircle(radius, theta, extent, steps)
--       circle(), then the tangent line at angle theta
--   t:tricircle(radius, theta, extent, steps)
--       circle(), then the reference triangle at theta: center to the
--       point (the radius), down to the x-axis (r sin theta), and back
--       along it to the center (r cos theta)
--   t:wavecircle(radius, waves, heading, extent, steps)
--       circle(), then the waves named in waves ("sin", "cos", "tan",
--       "csc", "sec", "cot"), unrolled along heading from where
--       that direction leaves the circle
--
-- theta is in radians, measured counterclockwise from the way the turtle
-- faces when the circle starts: that direction is the circle's x-axis.
-- heading is in degrees, like setheading(); it defaults to the turtle's.
-- A wave's x is arc length, so one turn of the circle is 2 pi r of wave.
--
-- t:spawn() makes a new TrigTurtle where t is, facing where t faces, with
-- t's pen. Each circle draws its extra lines with a spawned helper and
-- returns it, so the circle's turtle ends where circle() leaves it and
-- helper:clear() erases just the extras.

----------------------------------------------------------------
-- The geometry: plain functions of numbers, no drawing.
----------------------------------------------------------------

local Trig = {}

local RAD = math.pi / 180

-- The center of circle(radius) started at (x, y) facing heading: radius
-- to the turtle's left (to its right when radius is negative).
function Trig.center(x, y, heading, radius)
    local a = (heading + 90) * RAD
    return x + radius * math.cos(a), y + radius * math.sin(a)
end

-- The point at angle theta on the circle of radius r about (cx, cy),
-- whose x-axis points along heading.
function Trig.at(cx, cy, heading, r, theta)
    local a = heading * RAD + theta
    return cx + r * math.cos(a), cy + r * math.sin(a)
end

-- The tangent at theta: a segment of the given length, centered on the
-- point where it touches, perpendicular to the radius there.
function Trig.tangent(cx, cy, heading, r, theta, length)
    local px, py = Trig.at(cx, cy, heading, r, theta)
    local a = heading * RAD + theta
    local dx, dy = -math.sin(a) * length / 2, math.cos(a) * length / 2
    return { { px - dx, py - dy }, { px + dx, py + dy } }, px, py
end

-- The reference triangle at theta: the center, the point on the circle,
-- and the foot of the perpendicular from that point to the x-axis.
function Trig.triangle(cx, cy, heading, r, theta)
    local px, py = Trig.at(cx, cy, heading, r, theta)
    local h = heading * RAD
    local along = r * math.cos(theta)
    return { { cx, cy }, { px, py }, { cx + along * math.cos(h), cy + along * math.sin(h) } }
end

Trig.WAVES = {
    sin = math.sin,
    cos = math.cos,
    tan = math.tan,
    csc = function(t) return 1 / math.sin(t) end,
    sec = function(t) return 1 / math.cos(t) end,
    cot = function(t) return 1 / math.tan(t) end,
}

-- The wave y = r f(t) for t from 0 to extent radians, with x = r t along
-- heading from (ox, oy). Values past clip radii (near tan's, sec's, ...
-- asymptotes) are left out, so the wave comes back as a list of pieces,
-- each a list of points to join.
function Trig.wave(f, ox, oy, heading, r, extent, steps, clip)
    local h = heading * RAD
    local ux, uy = math.cos(h), math.sin(h)      -- along the wave's x-axis
    local vx, vy = -uy, ux                       -- along its y-axis
    local pieces, piece, last = {}, nil, nil
    for i = 0, steps do
        local t = extent * i / steps
        local v = f(t)
        local ok = v == v and math.abs(v) <= clip
        if ok and last and math.abs(v - last) > clip then ok = false end   -- jumped an asymptote
        if ok then
            if not piece then
                piece = {}
                pieces[#pieces + 1] = piece
            end
            local x, y = r * t, r * v
            piece[#piece + 1] = { ox + x * ux + y * vx, oy + x * uy + y * vy }
            last = v
        else
            piece, last = nil, nil
        end
    end
    return pieces
end

----------------------------------------------------------------
-- The turtle: draws what Trig works out.
----------------------------------------------------------------

-- How the extras look. Change these to restyle every TrigTurtle.
local STYLE = {
    tangent    = "crimson",
    radius     = "dimgray",
    cosine_leg = "royalblue",
    sine_leg   = "darkorange",
    waves      = { sin = "darkorange", cos = "royalblue", tan = "seagreen",
                   csc = "orchid", sec = "teal", cot = "goldenrod" },
    clip       = 2,     -- how far, in radii, a wave may go from its axis
}

local TrigTurtle = {}

-- A TrigTurtle is a table of methods: one for each of the inner turtle's,
-- passed through to it, then TrigTurtle's own on top. (Programs have no
-- metatables, so each instance gets its own copies.)
function TrigTurtle.new()
    local inner = Turtle()
    local self = {}
    for name, method in pairs(inner) do
        self[name] = function(this, ...)
            if this ~= self then
                error("call it as t:" .. name .. "(...), with a colon", 2)
            end
            return method(inner, ...)
        end
    end
    for name, method in pairs(TrigTurtle) do
        if name ~= "new" then self[name] = method end
    end
    return self
end

-- A new TrigTurtle here, facing this way, with this pen and speed.
function TrigTurtle:spawn()
    local child = TrigTurtle.new()
    child:hideturtle()
    child:teleport(self:position())
    child:setheading(self:heading())
    child:pencolor(self:pencolor())
    child:pensize(self:pensize())
    child:speed(self:speed())
    if not self:isdown() then child:penup() end
    if self:isvisible() then child:showturtle() end
    return child
end

-- A hidden helper for a circle's extras: it lifts its pen to move.
function TrigTurtle:_helper()
    local helper = self:spawn()
    helper:hideturtle()
    return helper
end

function TrigTurtle:_polyline(points, color)
    if color then self:pencolor(color) end
    self:penup()
    self:teleport(points[1][1], points[1][2])
    self:pendown()
    for i = 2, #points do self:setpos(points[i][1], points[i][2]) end
end

-- Where this turtle's circle(radius) will be: its center, size and axis.
function TrigTurtle:_circle_frame(radius)
    local x, y = self:position()
    local heading = self:heading()
    local cx, cy = Trig.center(x, y, heading, radius)
    return cx, cy, heading, math.abs(radius)
end

function TrigTurtle:tancircle(radius, theta, extent, steps)
    local cx, cy, heading, r = self:_circle_frame(radius)
    self:circle(radius, extent, steps)
    local helper = self:_helper()
    local line, px, py = Trig.tangent(cx, cy, heading, r, theta, 2 * r)
    helper:_polyline(line, STYLE.tangent)
    helper:teleport(px, py)
    helper:dot(6, STYLE.tangent)
    return helper
end

function TrigTurtle:tricircle(radius, theta, extent, steps)
    local cx, cy, heading, r = self:_circle_frame(radius)
    self:circle(radius, extent, steps)
    local helper = self:_helper()
    local corners = Trig.triangle(cx, cy, heading, r, theta)
    local c, p, foot = corners[1], corners[2], corners[3]
    helper:_polyline({ c, p }, STYLE.radius)
    helper:_polyline({ p, foot }, STYLE.sine_leg)
    helper:_polyline({ foot, c }, STYLE.cosine_leg)
    return helper
end

function TrigTurtle:wavecircle(radius, waves, heading, extent, steps)
    local cx, cy, own_heading, r = self:_circle_frame(radius)
    heading = heading or own_heading
    extent = extent or 360
    self:circle(radius, extent, steps)
    if type(waves) == "string" then waves = { waves } end
    local helper = self:_helper()
    local ox, oy = Trig.at(cx, cy, heading, r, 0)     -- the edge, along heading
    local samples = math.max(60, math.floor(math.abs(extent)))
    for _, name in ipairs(waves) do
        local f = Trig.WAVES[name]
        if not f then error("wavecircle knows sin, cos, tan, csc, sec and cot, not " .. tostring(name), 2) end
        local pieces = Trig.wave(f, ox, oy, heading, r, extent * RAD, samples, STYLE.clip)
        for _, piece in ipairs(pieces) do
            if #piece > 1 then helper:_polyline(piece, STYLE.waves[name]) end
        end
    end
    return helper
end

----------------------------------------------------------------
-- A demo: one of each, sized to the canvas.
----------------------------------------------------------------

local W, H = screen_width(), screen_height()
local u = math.min(W, H) / 9     -- every circle's radius
hideturtle()

local t = TrigTurtle.new()
t:hideturtle()
t:speed(8)
t:pensize(2)
t:pencolor("black")

-- A tangent at 45 degrees, top left.
t:teleport(-W / 4, H / 2 - 1.6 * u - u)
t:tancircle(u, math.pi / 4)  

-- The reference triangle at 60 degrees, top right.
t:teleport(W / 4, H / 2 - 1.6 * u - u)
t:tricircle(u, math.pi / 3)

-- Sine, cosine and tangent unrolled from one circle, along the bottom.
t:teleport(-math.pi * u, -H / 2 + 2.2 * u - u)
t:wavecircle(u, { "sin", "cos", "tan" })
