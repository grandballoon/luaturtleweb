-- test/matrix_test.lua
--
-- Matrices (public/turtle/matrix.lua) as plain values: building them from
-- columns, transforming vectors, composing, the methods, printing, and the
-- errors a learner sees. Then the host's mat() command.
--
-- Run from the repo root:  lua test/matrix_test.lua

package.path = "public/?.lua;" .. package.path

local Host   = require("turtle.host")
local Vector = require("turtle.vector")
local Matrix = require("turtle.matrix")
local vec, mat = Vector.vec, Matrix.mat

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

-- Values as text, so tables compare by contents; numbers to 9 places. A
-- matrix reads as its list of columns.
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

local I = mat(vec(1, 0), vec(0, 1))
local turn = mat(vec(0, 1), vec(-1, 0))   -- a quarter turn counterclockwise
local shear = mat(vec(1, 0), vec(1, 1))

-- Building -------------------------------------------------------------------

test("a matrix is its columns: where each basis vector lands", function()
    local M = mat(vec(1, 1), vec(-1, 1))
    eq(M, { { 1, 1 }, { -1, 1 } })
    eq(#M, 2)
    assert(M[1] == vec(1, 1) and M[2] == vec(-1, 1))
    assert(Matrix.is_matrix(M) and not Matrix.is_matrix(vec(1, 1)))
end)

test("columns of numbers make a matrix with one row", function()
    eq(mat(2, 1), { 2, 1 })
    eq(mat(2, 1) * vec(3, 4), 10)
end)

test("non-square matrices move vectors between dimensions", function()
    local up = mat(vec(1, 0, 0), vec(0, 1, 0))   -- 3 by 2: the plane into space
    eq(up * vec(3, 4), { 3, 4, 0 })
    eq(up:transpose() * vec(3, 4, 5), { 3, 4 })
end)

-- Transforming and composing -------------------------------------------------

test("M * v is v's components weighting M's columns", function()
    local M = mat(vec(1, 1), vec(-1, 1))
    local v = vec(3, 2)
    eq(M * v, { 1, 5 })
    assert(M * v == v.x * M[1] + v.y * M[2])
    eq(I * v, v)
end)

test("M * N applies N first, then M", function()
    local v = vec(2, 1)
    eq((turn * shear) * v, turn * (shear * v))
    eq(turn * shear, { { 0, 1 }, { -1, 1 } })
    eq(shear * turn, { { 1, 1 }, { -1, 0 } })
end)

test("composing works across sizes", function()
    local down = mat(vec(1, 0), vec(0, 1), vec(0, 0))   -- 2 by 3: drop z
    local up = mat(vec(1, 0, 0), vec(0, 1, 0))
    eq(down * up, I)
    eq(mat(2, 1) * turn, { 1, -2 })
end)

test("numbers scale; matrices add, subtract and negate", function()
    eq(2 * I, { { 2, 0 }, { 0, 2 } })
    eq(I * 2, { { 2, 0 }, { 0, 2 } })
    eq(turn / 2, { { 0, 0.5 }, { -0.5, 0 } })
    eq(turn + shear, { { 1, 1 }, { 0, 1 } })
    eq(turn - shear, { { -1, 1 }, { -2, -1 } })
    eq(-turn, { { 0, -1 }, { 1, 0 } })
end)

test("powers repeat the transformation; 0 is the identity, -1 the inverse", function()
    assert(turn ^ 0 == I)
    assert(turn ^ 2 == -I)
    assert(turn ^ 4 == I)
    assert(turn ^ -1 == turn ^ 3)
    eq(shear ^ 5, { { 1, 0 }, { 5, 1 } })
end)

test("operations return new matrices and leave their inputs alone", function()
    local M = mat(vec(1, 2), vec(3, 4))
    local _ = M * M + 2 * M
    eq(M, { { 1, 2 }, { 3, 4 } })
end)

test("matrices are equal when their entries are", function()
    assert(mat(vec(1, 2), vec(3, 4)) == mat(vec(1, 2), vec(3, 4)))
    assert(mat(vec(1, 2), vec(3, 4)) ~= mat(vec(1, 3), vec(2, 4)))
    assert(mat(1, 2) ~= mat(vec(1, 0), vec(2, 0)))
end)

-- Methods --------------------------------------------------------------------

test("det is the area scale factor, negative when space flips", function()
    eq(mat(vec(3, 0), vec(0, 2)):det(), 6)
    eq(shear:det(), 1)
    eq(mat(vec(0, 1), vec(1, 0)):det(), -1)
    eq(mat(vec(1, 2), vec(2, 4)):det(), 0)
    eq(mat(vec(2, 0, 0), vec(0, 3, 0), vec(0, 0, 4)):det(), 24)
    eq(mat(vec(0, 0, 1), vec(0, 1, 0), vec(1, 0, 0)):det(), -1)
    eq(mat(5):det(), 5)
end)

test("det of whole numbers is exact, and composing multiplies it", function()
    local A = mat(vec(2, -1, 0, 3), vec(1, 4, -2, 0), vec(0, 5, 1, -1), vec(3, 0, 2, 1))
    local B = mat(vec(1, 2, 0, 0), vec(0, 1, 3, 0), vec(0, 0, 1, 4), vec(5, 0, 0, 1))
    assert(math.type == nil or math.type(A:det()) == "integer", "det of whole numbers isn't whole")
    eq((A * B):det(), A:det() * B:det())
    eq(tostring(mat(vec(1, 1), vec(-1, 1)):det()), "2")
end)

test("inverse undoes the transformation", function()
    local M = mat(vec(1, 1), vec(-1, 1))
    eq(M:inverse(), { { 0.5, -0.5 }, { 0.5, 0.5 } })
    eq(M:inverse() * (M * vec(7, -3)), { 7, -3 })
    assert(turn:inverse() == turn ^ 3)
    local A = mat(vec(2, 1, 0), vec(0, 1, 4), vec(1, 0, 1))
    eq(A * A:inverse(), mat(vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)))
end)

test("transpose swaps rows and columns", function()
    eq(mat(vec(1, 2), vec(3, 4)):transpose(), { { 1, 3 }, { 2, 4 } })
    eq(mat(vec(1, 2, 3), vec(4, 5, 6)):transpose(), { { 1, 4 }, { 2, 5 }, { 3, 6 } })
    eq(mat(vec(1, 2), vec(3, 4)):transpose():transpose(), { { 1, 2 }, { 3, 4 } })
end)

test("trace sums the diagonal", function()
    eq(mat(vec(3, 1), vec(1, 3)):trace(), 6)
    eq(turn:trace(), 0)
end)

test("rank counts the dimensions of the output", function()
    eq(mat(vec(1, 2), vec(3, 4)):rank(), 2)
    eq(mat(vec(1, 2), vec(2, 4)):rank(), 1)
    eq(mat(vec(0, 0), vec(0, 0)):rank(), 0)
    eq(mat(vec(1, 0, 0), vec(0, 1, 0), vec(1, 1, 0)):rank(), 2)
    eq(mat(vec(1, 0, 0), vec(0, 1, 0)):rank(), 2)
    eq(mat(2, 1):rank(), 1)
end)

test("rank and inverse see past rounding errors", function()
    local c, s = math.cos(math.rad(10)), math.sin(math.rad(10))
    local R = mat(vec(c, s), vec(-s, c))
    local flat = mat(R * vec(1, 2), R * vec(2, 4))   -- a line, slightly blurred by rounding
    eq(flat:rank(), 1)
    fails_with(function() return flat:inverse() end,
        "inverse: this matrix squishes space flat (its determinant is 0), so no matrix undoes it")
end)

-- Printing -------------------------------------------------------------------

test("tostring prints each row on its own line, lined up", function()
    eq(tostring(mat(vec(1, 1), vec(-1, 1))), "[1  -1]\n[1   1]")
    eq(tostring(mat(vec(0.5, 10), vec(2, 3))), "[0.5  2]\n[ 10  3]")
    eq(tostring(mat(2, 1)), "[2  1]")
end)

-- Errors ---------------------------------------------------------------------

test("mat checks its columns", function()
    fails_with(function() return mat() end,
        "mat needs at least 1 column, like mat(vec(1, 0), vec(0, 1)), but got 0")
    fails_with(function() return mat(vec(1, 0), "x") end, 'mat: column 2 must be a vector or a number, got "x"')
    fails_with(function() return mat(vec(1, 0), vec(0, 1, 0)) end,
        "mat: columns must all be the same size, but column 1 has 2 numbers and column 2 has 3 numbers")
    fails_with(function() return mat(1, vec(0, 1)) end,
        "mat: columns must all be the same size, but column 1 has 1 number and column 2 has 2 numbers")
end)

test("mismatched products say which sizes don't fit", function()
    local up = mat(vec(1, 0, 0), vec(0, 1, 0))
    fails_with(function() return up * vec(1, 2, 3) end,
        "*: a 3 by 2 matrix transforms 2D vectors, but got a 3D vector")
    fails_with(function() return up * up end,
        "*: can't multiply a 3 by 2 matrix by a 3 by 2 matrix; M * N needs as many columns in M as rows in N")
    fails_with(function() return vec(1, 2) * turn end, "*: put the matrix first, like M * v, to transform a vector")
    fails_with(function() return turn * "2" end, '*: expected a number, a vector or a matrix, got "2"')
    fails_with(function() return turn + up end, "+: can't combine a 2 by 2 matrix and a 3 by 2 matrix")
    fails_with(function() return turn + 1 end, "+: expected a matrix, got 1")
end)

test("division, powers and square-only methods explain themselves", function()
    local up = mat(vec(1, 0, 0), vec(0, 1, 0))
    fails_with(function() return turn / 0 end, "/: can't divide a matrix by 0")
    fails_with(function() return turn / turn end, "/: can't divide by a matrix; multiply by M:inverse() instead")
    fails_with(function() return turn ^ 0.5 end, "^: the power must be a whole number, got 0.5")
    fails_with(function() return up ^ 2 end, "^: needs a square matrix, but this one is 3 by 2")
    fails_with(function() return up:det() end, "det: needs a square matrix, but this one is 3 by 2")
    fails_with(function() return up:inverse() end, "inverse: needs a square matrix, but this one is 3 by 2")
    fails_with(function() return up:trace() end, "trace: needs a square matrix, but this one is 3 by 2")
    fails_with(function() return mat(vec(1, 2), vec(2, 4)) ^ -1 end,
        "inverse: this matrix squishes space flat (its determinant is 0), so no matrix undoes it")
    fails_with(function() local M = mat(vec(1, 0), vec(0, 1)); M.rows = 2 end,
        "can't change a matrix; make a new one with mat(...)")
end)

-- On a host ------------------------------------------------------------------

test("the host's mat makes matrices and rejects bad calls with usage", function()
    local env = Host.new({ width = 400, height = 400, seed = 0, print = function() end }).env()
    eq(env.mat(env.vec(0, 1), env.vec(-1, 0)) * env.vec(1, 0), { 0, 1 })
    local ok, err = pcall(env.mat)
    assert(not ok)
    eq(err, "mat: column 1 is missing")
    assert(Host.command_usage(err), "mat shows no usage")
    ok, err = pcall(env.mat, env.vec(1, 0), { 0, 1 })
    assert(not ok)
    eq(err, "mat: column 2 must be a vector or a number, got a table")
end)

test("a transformed vector is a point every drawing command takes", function()
    local h = Host.new({ width = 400, height = 400, seed = 0, print = function() end })
    local env = h.env()
    local M = env.mat(env.vec(0, 1), env.vec(-1, 0))
    env.setpos(M * env.vec(100, 0))
    eq({ env.position() }, { 0, 100 })
end)

print(passed .. " passed, " .. failures .. " failed")
if failures > 0 then os.exit(1) end
