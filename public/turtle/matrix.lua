-- turtle/matrix.lua
--
-- Matrices for learner programs, read the way "Essence of Linear Algebra"
-- reads them: a matrix is a linear transformation, written as where it
-- sends each basis vector. Its columns are those landing spots:
--
--   local M = mat(vec(1, 1), vec(-1, 1))   -- i-hat lands on (1, 1),
--                                          -- j-hat on (-1, 1)
--   M * vec(3, 2)        -- 3 * M[1] + 2 * M[2], the vector transformed
--   M * N                -- N first, then M: composition
--   M:det()              -- how much M scales area (volume in 3D)
--
-- A matrix is an array of its columns, so M[1] is where i-hat lands and #M
-- counts the columns. Each column is a vector, all the same size, or, for a
-- matrix with one row, a number: mat(2, 1) turns a 2D vector into a number,
-- the dot product with (2, 1) seen as a transformation. A matrix with one
-- row gives numbers, not vectors: mat(2, 1) * vec(3, 4) is 10.
--
-- Operators: M * v, M * N, k * M, M * k, M / k, M + N, M - N, -M, M ^ n
-- (a whole number; M ^ 0 is the identity, M ^ -1 the inverse), M == N and
-- tostring(M), which prints the rows on their own lines.
-- Methods: M:det(), M:inverse(), M:transpose(), M:trace(), M:rank().
--
-- No operation changes a matrix; each returns a new one. Adding a field
-- (M.rows = 2) is an error, since it reads like a property M has. Errors
-- name the operation and are raised at level 0, like vector.lua's. Sizes
-- read rows by columns: a 3 by 2 matrix sends 2D vectors to 3D.
--
-- Pure Lua with no platform code, so it runs under plain `lua` for tests.

local args   = require("turtle.args")
local Vector = require("turtle.vector")

local M = {}

local Matrix = {}
local methods = {}

local function is_matrix(m)
    return getmetatable(m) == Matrix
end

M.is_matrix = is_matrix

local function fail(message)
    error(message, 0)
end

local function is_number(k)
    return args.NUMBER(k) == nil
end

----------------------------------------------------------------
-- Shape, and converting to and from a grid of entries
----------------------------------------------------------------

local function row_count(m)
    local column = m[1]
    if type(column) == "number" then return 1 end
    return #column
end

local function shape(m)
    return row_count(m) .. " by " .. #m
end

-- g[i][j]: row i, column j.
local function grid(m)
    local rows, g = row_count(m), {}
    for i = 1, rows do
        local row = {}
        for j = 1, #m do
            local column = m[j]
            row[j] = rows == 1 and column or column[i]
        end
        g[i] = row
    end
    return g
end

-- A matrix from a grid, trusted: the module's own results.
local function from_grid(g, rows, columns)
    local m = {}
    for j = 1, columns do
        if rows == 1 then
            m[j] = g[1][j]
        else
            local column = {}
            for i = 1, rows do column[i] = g[i][j] end
            m[j] = Vector.from_list(column)
        end
    end
    return setmetatable(m, Matrix)
end

local function identity_grid(n)
    local g = {}
    for i = 1, n do
        g[i] = {}
        for j = 1, n do g[i][j] = i == j and 1 or 0 end
    end
    return g
end

local function copy_grid(g)
    local copy = {}
    for i = 1, #g do
        copy[i] = {}
        for j = 1, #g[i] do copy[i][j] = g[i][j] end
    end
    return copy
end

-- Below this, an entry left after elimination counts as zero: a rounding
-- error's worth, measured against the matrix's biggest entry.
local function zero_tolerance(g)
    local biggest = 0
    for i = 1, #g do
        for j = 1, #g[i] do biggest = math.max(biggest, math.abs(g[i][j])) end
    end
    return biggest * 1e-10
end

-- The row from `from` down with the biggest entry in column j.
local function pivot_row(g, from, j)
    local best = from
    for i = from + 1, #g do
        if math.abs(g[i][j]) > math.abs(g[best][j]) then best = i end
    end
    return best
end

local function check_square(op, m)
    if row_count(m) ~= #m then
        fail(op .. ": needs a square matrix, but this one is " .. shape(m))
    end
end

local function check_matrix(op, m)
    if not is_matrix(m) then
        fail(op .. ": expected a matrix, got " .. args.describe(m))
    end
end

----------------------------------------------------------------
-- mat(column, column, ...)
----------------------------------------------------------------

local function column_size(column)
    if type(column) == "number" then return "1 number" end
    return #column .. " numbers"
end

function M.mat(...)
    local n = select("#", ...)
    if n < 1 then
        fail("mat needs at least 1 column, like mat(vec(1, 0), vec(0, 1)), but got 0")
    end
    local columns = { ... }
    local first = columns[1]
    for j = 1, n do
        local column = columns[j]
        if not (Vector.is_vector(column) or is_number(column)) then
            fail("mat: column " .. j .. " must be a vector or a number, got " .. args.describe(column))
        end
        if type(column) ~= type(first) or (type(column) == "table" and #column ~= #first) then
            fail("mat: columns must all be the same size, but column 1 has " .. column_size(first)
                .. " and column " .. j .. " has " .. column_size(column))
        end
    end
    return setmetatable(columns, Matrix)
end

----------------------------------------------------------------
-- Operators
----------------------------------------------------------------

local function map_entries(m, f)
    local g = grid(m)
    for i = 1, #g do
        for j = 1, #g[i] do g[i][j] = f(g[i][j], i, j) end
    end
    return from_grid(g, row_count(m), #m)
end

-- M * v: v's components weight M's columns, v.x * M[1] + v.y * M[2] + ...
local function transform(m, v)
    if #v ~= #m then
        fail("*: a " .. shape(m) .. " matrix transforms " .. #m .. "D vectors, but got a "
            .. #v .. "D vector")
    end
    local g, rows, result = grid(m), row_count(m), {}
    for i = 1, rows do
        local sum = 0
        for j = 1, #m do sum = sum + g[i][j] * v[j] end
        result[i] = sum
    end
    if rows == 1 then return result[1] end
    return Vector.from_list(result)
end

-- M * N: N first, then M.
local function compose(m, n)
    if #m ~= row_count(n) then
        fail("*: can't multiply a " .. shape(m) .. " matrix by a " .. shape(n)
            .. " matrix; M * N needs as many columns in M as rows in N")
    end
    local a, b, rows, columns, g = grid(m), grid(n), row_count(m), #n, {}
    for i = 1, rows do
        g[i] = {}
        for j = 1, columns do
            local sum = 0
            for k = 1, #m do sum = sum + a[i][k] * b[k][j] end
            g[i][j] = sum
        end
    end
    return from_grid(g, rows, columns)
end

function Matrix.__mul(a, b)
    if is_matrix(a) and is_matrix(b) then return compose(a, b) end
    if is_matrix(a) and Vector.is_vector(b) then return transform(a, b) end
    if Vector.is_vector(a) then
        fail("*: put the matrix first, like M * v, to transform a vector")
    end
    local k, m = a, b
    if is_matrix(a) then k, m = b, a end
    if not is_number(k) then
        fail("*: expected a number, a vector or a matrix, got " .. args.describe(k))
    end
    return map_entries(m, function(x) return k * x end)
end

local function combine(op, a, b, f)
    check_matrix(op, a)
    check_matrix(op, b)
    if row_count(a) ~= row_count(b) or #a ~= #b then
        fail(op .. ": can't combine a " .. shape(a) .. " matrix and a " .. shape(b) .. " matrix")
    end
    local other = grid(b)
    return map_entries(a, function(x, i, j) return f(x, other[i][j]) end)
end

function Matrix.__add(a, b)
    return combine("+", a, b, function(x, y) return x + y end)
end

function Matrix.__sub(a, b)
    return combine("-", a, b, function(x, y) return x - y end)
end

function Matrix.__unm(m)
    return map_entries(m, function(x) return -x end)
end

function Matrix.__div(m, k)
    if is_matrix(k) then fail("/: can't divide by a matrix; multiply by M:inverse() instead") end
    check_matrix("/", m)
    if not is_number(k) then fail("/: expected a number, got " .. args.describe(k)) end
    if k == 0 then fail("/: can't divide a matrix by 0") end
    return map_entries(m, function(x) return x / k end)
end

-- M ^ n: M applied n times; a negative n applies the inverse.
function Matrix.__pow(m, n)
    check_matrix("^", m)
    if args.WHOLE(n) then fail("^: the power must be a whole number, got " .. args.describe(n)) end
    check_square("^", m)
    local base = m
    if n < 0 then base, n = methods.inverse(m), -n end
    local result = from_grid(identity_grid(#m), #m, #m)
    while n > 0 do
        if n % 2 == 1 then result = compose(result, base) end
        base, n = compose(base, base), math.floor(n / 2)
    end
    return result
end

function Matrix.__eq(a, b)
    if not (is_matrix(a) and is_matrix(b)) then return false end
    if row_count(a) ~= row_count(b) or #a ~= #b then return false end
    for j = 1, #a do
        if a[j] ~= b[j] then return false end
    end
    return true
end

-- Each row on its own line, its entries lined up in columns:
--   [1  -1]
--   [1   1]
function Matrix.__tostring(m)
    local g, widths = grid(m), {}
    for i = 1, #g do
        for j = 1, #m do
            g[i][j] = Vector.show(g[i][j])
            widths[j] = math.max(widths[j] or 0, #g[i][j])
        end
    end
    local lines = {}
    for i = 1, #g do
        local cells = {}
        for j = 1, #m do cells[j] = string.rep(" ", widths[j] - #g[i][j]) .. g[i][j] end
        lines[i] = "[" .. table.concat(cells, "  ") .. "]"
    end
    return table.concat(lines, "\n")
end

function Matrix.__index(_, key)
    return methods[key]
end

-- A new field would read like a property of the matrix, or hide a method.
function Matrix.__newindex()
    fail("can't change a matrix; make a new one with mat(...)")
end

----------------------------------------------------------------
-- Methods
----------------------------------------------------------------

-- Fraction-free (Bareiss) elimination: every division is exact for whole
-- numbers, so a matrix of whole numbers has a whole determinant.
function methods.det(m)
    check_matrix("det", m)
    check_square("det", m)
    local a, n, sign, previous = grid(m), #m, 1, 1
    for k = 1, n - 1 do
        local p = pivot_row(a, k, k)
        if a[p][k] == 0 then return 0 end
        if p ~= k then a[p], a[k], sign = a[k], a[p], -sign end
        for i = k + 1, n do
            for j = k + 1, n do
                a[i][j] = (a[i][j] * a[k][k] - a[i][k] * a[k][j]) / previous
            end
        end
        previous = a[k][k]
    end
    local det = sign * a[n][n]
    -- Lua 5.4's / always gives a float; print a whole determinant as 2, not 2.0.
    return math.tointeger and math.tointeger(det) or det
end

-- Gauss-Jordan elimination on [M | I], which leaves [I | M's inverse].
function methods.inverse(m)
    check_matrix("inverse", m)
    check_square("inverse", m)
    local a, n = grid(m), #m
    local tolerance = zero_tolerance(a)
    local inverse = identity_grid(n)
    for k = 1, n do
        local p = pivot_row(a, k, k)
        if math.abs(a[p][k]) <= tolerance then
            fail("inverse: this matrix squishes space flat (its determinant is 0), "
                .. "so no matrix undoes it")
        end
        a[p], a[k] = a[k], a[p]
        inverse[p], inverse[k] = inverse[k], inverse[p]
        local pivot = a[k][k]
        for j = 1, n do
            a[k][j] = a[k][j] / pivot
            inverse[k][j] = inverse[k][j] / pivot
        end
        for i = 1, n do
            local factor = a[i][k]
            if i ~= k and factor ~= 0 then
                for j = 1, n do
                    a[i][j] = a[i][j] - factor * a[k][j]
                    inverse[i][j] = inverse[i][j] - factor * inverse[k][j]
                end
            end
        end
    end
    return from_grid(inverse, n, n)
end

-- Rows become columns: the matrix flipped over its diagonal.
function methods.transpose(m)
    check_matrix("transpose", m)
    local g, flipped = grid(m), {}
    for j = 1, #m do
        flipped[j] = {}
        for i = 1, #g do flipped[j][i] = g[i][j] end
    end
    return from_grid(flipped, #m, #g)
end

-- The sum of the diagonal entries; in 2D, the sum of the eigenvalues.
function methods.trace(m)
    check_matrix("trace", m)
    check_square("trace", m)
    local g, sum = grid(m), 0
    for i = 1, #m do sum = sum + g[i][i] end
    return sum
end

-- How many dimensions the output has: 2 if M keeps the plane a plane, 1 if
-- it squishes it onto a line, 0 if onto a point.
function methods.rank(m)
    check_matrix("rank", m)
    local a = copy_grid(grid(m))
    local tolerance, rank = zero_tolerance(a), 0
    for j = 1, #m do
        if rank == #a then break end
        local p = pivot_row(a, rank + 1, j)
        if math.abs(a[p][j]) > tolerance then
            rank = rank + 1
            a[p], a[rank] = a[rank], a[p]
            for i = rank + 1, #a do
                local factor = a[i][j] / a[rank][j]
                for k = j, #m do a[i][k] = a[i][k] - factor * a[rank][k] end
            end
        end
    end
    return rank
end

return M
