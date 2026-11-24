-- turtle/vector.lua
--
-- Vectors for learner programs: vec(3, 4), vec(1, 0, 0). A vector is a list
-- of numbers with arithmetic, so a program can write the math as it reads
-- on paper:
--
--   P = P + distance * H
--   H = H:rotate(angle)          -- (cos A) H + (sin A) Perp(H)
--   local w = 2 * v - u / 3
--
-- The sandbox has no setmetatable, so programs can't give their own tables
-- operators; this module is how they get them. A vector is still a plain
-- array underneath, v[1], v[2], so every command that takes a point as a
-- table {x, y} takes a 2D vector too: setpos(P), line(P, Q).
--
-- Operators: v + w, v - w, -v, k * v, v * k, v / k, v == w, tostring(v).
-- Fields: v.x, v.y, v.z (the first three components) and #v (how many).
-- Methods: v:dot(w), v:cross(w), v:length(), v:unit(), v:perp() (2D), and
-- v:rotate(a) (2D, a in degrees, counterclockwise) or v:rotate(a, toward)
-- in any dimension: (cos a) v + (sin a) toward, the turn of v toward a
-- perpendicular vector of the same length.
--
-- Matrices (matrix.lua) multiply vectors: M * v. A vector hands any product
-- with a value that is neither a number nor a vector to that value's own
-- multiplication, so the matrix module decides what v * M means.
--
-- No operation changes a vector; each returns a new one. Adding a field
-- (v.x = 5) is an error, since it would hide the component it names.
-- Errors name the operation and are raised at level 0, like args.lua's.
--
-- Pure Lua with no platform code, so it runs under plain `lua` for tests.

local args    = require("turtle.args")
local degrees = require("turtle.degrees")

local M = {}

local Vector = {}
local methods = {}
local FIELDS = { x = 1, y = 2, z = 3 }

local function is_vector(v)
    return getmetatable(v) == Vector
end

local function fail(message)
    error(message, 0)
end

-- A vector from a list of numbers, trusted: the module's own results.
local function make(components)
    return setmetatable(components, Vector)
end

local function check_vector(op, v)
    if not is_vector(v) then
        fail(op .. ": expected a vector, got " .. args.describe(v))
    end
end

local function check_number(op, k)
    local problem = args.NUMBER(k)
    if problem then fail(op .. ": expected " .. problem .. ", got " .. args.describe(k)) end
end

local function check_same_size(op, v, w)
    if #v ~= #w then
        fail(op .. ": can't combine a " .. #v .. "D vector and a " .. #w .. "D vector")
    end
end

-- vec(x, y, ...): at least two finite numbers.
function M.vec(...)
    local n = select("#", ...)
    if n < 2 then
        fail("vec needs at least 2 numbers, like vec(3, 4), but got " .. n)
    end
    local components = { ... }
    for i = 1, n do
        local problem = args.NUMBER(components[i])
        if problem then
            fail("vec: component " .. i .. " must be " .. problem
                .. ", got " .. args.describe(components[i]))
        end
    end
    return make(components)
end

M.is_vector = is_vector

-- A vector from a list of numbers, unchecked, for matrix.lua's results.
M.from_list = make

----------------------------------------------------------------
-- Operators
----------------------------------------------------------------

function Vector.__add(v, w)
    check_vector("+", v)
    check_vector("+", w)
    check_same_size("+", v, w)
    local sum = {}
    for i = 1, #v do sum[i] = v[i] + w[i] end
    return make(sum)
end

function Vector.__sub(v, w)
    check_vector("-", v)
    check_vector("-", w)
    check_same_size("-", v, w)
    local difference = {}
    for i = 1, #v do difference[i] = v[i] - w[i] end
    return make(difference)
end

function Vector.__unm(v)
    local negative = {}
    for i = 1, #v do negative[i] = -v[i] end
    return make(negative)
end

-- k * v or v * k. Two vectors don't multiply: v:dot(w) or v:cross(w) says
-- which product. Any other operand with its own * (a matrix) decides.
function Vector.__mul(a, b)
    if is_vector(a) and is_vector(b) then
        fail("*: can't multiply two vectors; use v:dot(w) or v:cross(w)")
    end
    local k, v = a, b
    if is_vector(a) then k, v = b, a end
    local other = type(k) == "table" and getmetatable(k)
    if other and other ~= Vector and other.__mul then return other.__mul(a, b) end
    check_number("*", k)
    local product = {}
    for i = 1, #v do product[i] = k * v[i] end
    return make(product)
end

function Vector.__div(v, k)
    check_vector("/", v)
    check_number("/", k)
    if k == 0 then fail("/: can't divide a vector by 0") end
    local quotient = {}
    for i = 1, #v do quotient[i] = v[i] / k end
    return make(quotient)
end

function Vector.__eq(v, w)
    if not (is_vector(v) and is_vector(w)) or #v ~= #w then return false end
    for i = 1, #v do
        if v[i] ~= w[i] then return false end
    end
    return true
end

-- Whole numbers without a trailing .0, so vec(3, 4) reads (3, 4) in both
-- Lua 5.4 and LuaJIT; others to 4 significant decimals at most.
local function show(x)
    if x == math.floor(x) and math.abs(x) < 1e15 then return string.format("%d", x) end
    -- Rounding can leave a whole number (0.99999 reads 1.0000) or a negative
    -- zero (-0.00001 reads -0.0000): those print as 1 and 0.
    local shown = string.format("%.4f", x):gsub("0+$", ""):gsub("%.$", "")
    if shown == "-0" then return "0" end
    return shown
end

M.show = show

function Vector.__tostring(v)
    local parts = {}
    for i = 1, #v do parts[i] = show(v[i]) end
    return "(" .. table.concat(parts, ", ") .. ")"
end

function Vector.__index(v, key)
    local i = FIELDS[key]
    if i then return rawget(v, i) end
    return methods[key]
end

-- A new field would hide a component (v.x) or a method (v.dot).
function Vector.__newindex(_, key)
    fail("can't set " .. args.describe(key) .. " on a vector; make a new one, like v = vec(5, v.y)")
end

----------------------------------------------------------------
-- Methods
----------------------------------------------------------------

function methods.dot(v, w)
    check_vector("dot", v)
    check_vector("dot", w)
    check_same_size("dot", v, w)
    local sum = 0
    for i = 1, #v do sum = sum + v[i] * w[i] end
    return sum
end

-- In 3D, the vector perpendicular to v and w, as long as the parallelogram
-- they span is big, pointing by the right-hand rule. In 2D, that
-- parallelogram's signed area: positive when w is counterclockwise of v.
function methods.cross(v, w)
    check_vector("cross", v)
    check_vector("cross", w)
    check_same_size("cross", v, w)
    if #v == 2 then return v[1] * w[2] - v[2] * w[1] end
    if #v ~= 3 then fail("cross: works on 2D and 3D vectors, not " .. #v .. "D") end
    return make({
        v[2] * w[3] - v[3] * w[2],
        v[3] * w[1] - v[1] * w[3],
        v[1] * w[2] - v[2] * w[1],
    })
end

function methods.length(v)
    check_vector("length", v)
    return math.sqrt(methods.dot(v, v))
end

function methods.unit(v)
    check_vector("unit", v)
    local length = methods.length(v)
    if length == 0 then fail("unit: the zero vector has no direction") end
    return v / length
end

-- v turned 90 degrees counterclockwise: Perp(x, y) = (-y, x).
function methods.perp(v)
    check_vector("perp", v)
    if #v ~= 2 then
        fail("perp: works on 2D vectors; in " .. #v .. "D use v:rotate(angle, toward)")
    end
    return make({ -v[2], v[1] })
end

-- (cos a) v + (sin a) toward, with toward = Perp(v) in 2D.
function methods.rotate(v, angle, toward)
    check_vector("rotate", v)
    check_number("rotate", angle)
    if toward == nil then
        if #v ~= 2 then
            fail("rotate: a " .. #v .. "D vector needs the vector to turn toward, like v:rotate(30, w)")
        end
        toward = methods.perp(v)
    else
        check_vector("rotate", toward)
        check_same_size("rotate", v, toward)
    end
    return degrees.cos(angle) * v + degrees.sin(angle) * toward
end

return M
