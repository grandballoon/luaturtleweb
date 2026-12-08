-- test/vector_test.lua
--
-- Vectors (public/turtle/vector.lua) as plain values: arithmetic, fields,
-- methods, printing, and the errors a learner sees; and the trigonometry in
-- degrees they rotate with (public/turtle/degrees.lua). Then the host's
-- vec(), sin(), cos() and line() commands, and vectors passed where
-- commands take a point.
--
-- Run from the repo root:  lua test/vector_test.lua

package.path = "public/?.lua;" .. package.path

local Host   = require("turtle.host")
local Vector = require("turtle.vector")
local vec    = Vector.vec
local Degrees = require("turtle.degrees")

local failures, passed = 0, 0

local function test(name, fn)
    local ok, err = pcall(fn)
    if ok then
        passed = passed + 1
    else
        failures = failures + 1
        print("FAIL  " .. name .. "\n      " .. tostring(err))
    end
end

-- Values as text, so tables compare by contents; numbers to 9 places.
local function show(v)
    if type(v) == "number" then
        local s = string.format("%.9f", v):gsub("0+$", ""):gsub("%.$", "")
        return s == "-0" and "0" or s
    end
    if type(v) ~= "table" then return tostring(v) end
    local parts = {}
    for i = 1, #v do parts[i] = show(v[i]) end
    return "{" .. table.concat(parts, " ") .. "}"
end

local function eq(actual, expected, what)
    if show(actual) ~= show(expected) then
        error(string.format("%s: expected %s, got %s", what or "value", show(expected), show(actual)), 2)
    end
end

local function fails_with(fn, expected)
    local ok, err = pcall(fn)
    if ok then error("expected the error " .. expected, 2) end
    if err ~= expected then error(string.format("expected the error %q, got %q", expected, tostring(err)), 2) end
end

-- Arithmetic ----------------------------------------------------------------

test("vectors add, subtract and negate component by component", function()
    eq(vec(1, 2) + vec(3, 5), { 4, 7 })
    eq(vec(1, 2, 3) - vec(3, 5, 7), { -2, -3, -4 })
    eq(-vec(1, -2), { -1, 2 })
end)

test("a number scales a vector from either side, and divides it", function()
    eq(3 * vec(1, 2), { 3, 6 })
    eq(vec(1, 2) * 3, { 3, 6 })
    eq(vec(3, 6) / 3, { 1, 2 })
end)

test("operations return new vectors and leave their inputs alone", function()
    local v = vec(1, 2)
    local w = v + vec(1, 1)
    eq(v, { 1, 2 })
    eq(w, { 2, 3 })
    assert(Vector.is_vector(w) and Vector.is_vector(2 * w) and Vector.is_vector(-w))
end)

test("vectors are equal when their components are", function()
    assert(vec(1, 2) == vec(1, 2))
    assert(vec(1, 2) ~= vec(2, 1))
    assert(vec(1, 2) ~= vec(1, 2, 0))
end)

-- Fields and printing -------------------------------------------------------

test("x, y and z name the first three components, and # counts them", function()
    local v = vec(3, 4, 5)
    eq({ v.x, v.y, v.z, v[1], #v }, { 3, 4, 5, 3, 3 })
    eq(vec(3, 4).z, nil)
end)

test("tostring shows whole numbers bare and others to 4 decimals", function()
    eq(tostring(vec(3, 4)), "(3, 4)")
    eq(tostring(vec(-1, 0.5, 1 / 3)), "(-1, 0.5, 0.3333)")
    -- Rounded to a whole number or to zero, not "1." or "-0."
    eq(tostring(vec(0.99999999, -0.00000001)), "(1, 0)")
end)

-- Methods -------------------------------------------------------------------

test("dot, length and unit", function()
    eq(vec(1, 2):dot(vec(3, 4)), 11)
    eq(vec(1, 0, 0):dot(vec(0, 1, 0)), 0)
    eq(vec(3, 4):length(), 5)
    eq(vec(3, 4):unit(), { 0.6, 0.8 })
end)

test("cross is perpendicular in 3D and a signed area in 2D", function()
    eq(vec(1, 0, 0):cross(vec(0, 1, 0)), { 0, 0, 1 })
    eq(vec(0, 1, 0):cross(vec(1, 0, 0)), { 0, 0, -1 })
    eq(vec(2, 3, 4):cross(vec(5, 6, 7)), { -3, 6, -3 })
    eq(vec(3, 0):cross(vec(1, 2)), 6)
    eq(vec(1, 2):cross(vec(3, 0)), -6)
    fails_with(function() return vec(1, 2, 3, 4):cross(vec(1, 2, 3, 4)) end,
        "cross: works on 2D and 3D vectors, not 4D")
    fails_with(function() return vec(1, 2):cross(vec(1, 2, 3)) end,
        "cross: can't combine a 2D vector and a 3D vector")
end)

test("perp turns a 2D vector a quarter turn counterclockwise", function()
    eq(vec(3, 4):perp(), { -4, 3 })
    eq(vec(1, 0):perp():perp(), { -1, 0 })
end)

test("rotate turns counterclockwise by degrees in 2D", function()
    eq(vec(100, 0):rotate(90), { 0, 100 })
    eq(vec(100, 0):rotate(-90), { 0, -100 })
    eq(vec(2, 0):rotate(60), { 1, math.sqrt(3) })
end)

test("rotate toward a perpendicular vector works in any dimension", function()
    local H, L, U = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
    eq(H:rotate(90, L), { 0, 1, 0 })
    eq(H:rotate(90, U), { 0, 0, 1 })
    eq(L:rotate(90, -H), { -1, 0, 0 })
    eq(H:rotate(45, U), { math.sqrt(0.5), 0, math.sqrt(0.5) })
end)

test("sin and cos take degrees and are exact at multiples of 30", function()
    local sin, cos = Degrees.sin, Degrees.cos
    -- Exact, not merely close: compared with ==.
    assert(sin(0) == 0 and sin(30) == 0.5 and sin(90) == 1 and sin(180) == 0)
    assert(sin(210) == -0.5 and sin(270) == -1 and sin(-90) == -1 and sin(720 + 150) == 0.5)
    assert(cos(0) == 1 and cos(60) == 0.5 and cos(90) == 0 and cos(180) == -1 and cos(120) == -0.5)
    eq(sin(45), math.sqrt(0.5))
    eq(cos(45), math.sqrt(0.5))
    eq(sin(10), math.sin(math.rad(10)))
end)

test("rotating by a multiple of 90 degrees lands exactly", function()
    assert(vec(100, 0):rotate(90) == vec(0, 100))
    assert(vec(1, 0, 0):rotate(180, vec(0, 1, 0)) == vec(-1, 0, 0))
end)

-- Errors --------------------------------------------------------------------

test("mismatched or missing operands say what went wrong", function()
    fails_with(function() return vec(1, 2) + vec(1, 2, 3) end, "+: can't combine a 2D vector and a 3D vector")
    fails_with(function() return vec(1, 2) + 1 end, "+: expected a vector, got 1")
    fails_with(function() return vec(1, 2) * vec(3, 4) end,
        "*: can't multiply two vectors; use v:dot(w) or v:cross(w)")
    fails_with(function() return vec(1, 2) * "2" end, '*: expected a number, got "2"')
    fails_with(function() return vec(1, 2) / 0 end, "/: can't divide a vector by 0")
end)

test("methods that need 2D or a nonzero vector say so", function()
    fails_with(function() return vec(1, 2, 3):perp() end,
        "perp: works on 2D vectors; in 3D use v:rotate(angle, toward)")
    fails_with(function() return vec(1, 2, 3):rotate(30) end,
        "rotate: a 3D vector needs the vector to turn toward, like v:rotate(30, w)")
    fails_with(function() return vec(0, 0):unit() end, "unit: the zero vector has no direction")
end)

test("vec checks its components, and fields can't be added", function()
    fails_with(function() return vec(1) end, "vec needs at least 2 numbers, like vec(3, 4), but got 1")
    fails_with(function() return vec(1, "2") end, 'vec: component 2 must be a number, got "2"')
    fails_with(function() local v = vec(1, 2); v.x = 5 end,
        "can't set \"x\" on a vector; make a new one, like v = vec(5, v.y)")
end)

-- On a host -----------------------------------------------------------------

local function host()
    return Host.new({ width = 400, height = 400, seed = 0, print = function() end })
end

local function lines(h)
    local found = {}
    for _, seg in ipairs(h.screen():visible_segments()) do
        if seg.type == "line" then found[#found + 1] = { seg.from[1], seg.from[2], seg.to[1], seg.to[2] } end
    end
    return found
end

test("the host's vec makes vectors and rejects bad calls with usage", function()
    local env = host().env()
    eq(env.vec(3, 4) + env.vec(1, 1), { 4, 5 })
    local ok, err = pcall(env.vec, 3)
    assert(not ok)
    eq(err, "vec: y is missing")
    assert(Host.command_usage(err), "vec shows no usage")
end)

test("the host's sin and cos take degrees and check their argument", function()
    local env = host().env()
    eq({ env.sin(30), env.cos(180) }, { 0.5, -1 })
    local ok, err = pcall(env.sin)
    assert(not ok)
    eq(err, "sin: degrees is missing")
    assert(Host.command_usage(err), "sin shows no usage")
end)

test("line draws between two points, pen up or down, and the turtle stays put", function()
    local h = host()
    local env = h.env()
    env.line(0, 0, 100, 50)
    env.penup()
    env.line({ 10, 20 }, env.vec(30, 40))
    env.line(env.vec(1, 2), 3, 4)
    eq(lines(h), { { 0, 0, 100, 50 }, { 10, 20, 30, 40 }, { 1, 2, 3, 4 } })
    eq({ env.position() }, { 0, 0 })
end)

test("line uses the pen's color and width, and undo removes it", function()
    local h = host()
    local env = h.env()
    env.pencolor("red")
    env.pensize(5)
    env.line(0, 0, 10, 0)
    local seg = h.screen():visible_segments()[1]
    eq({ seg.width, seg.color[1], seg.color[2], seg.color[3] }, { 5, 1, 0, 0 })
    env.undo()
    eq(lines(h), {})
end)

test("line rejects a missing or malformed point", function()
    local env = host().env()
    local ok, err = pcall(env.line, 0, 0, 10)
    assert(not ok)
    eq(err, "line: y is missing")
    ok, err = pcall(env.line, { 0 }, { 1, 2 })
    assert(not ok)
    eq(err, "line: point must be a table of two numbers like {10, 20}, got a table")
end)

test("commands that take a point take a 2D vector", function()
    local h = host()
    local env = h.env()
    env.setpos(env.vec(30, 40))
    eq({ env.position() }, { 30, 40 })
    eq(env.distance(env.vec(0, 0)), 50)
end)

print(string.format("%d passed, %d failed", passed, failures))
os.exit(failures == 0 and 0 or 1)
