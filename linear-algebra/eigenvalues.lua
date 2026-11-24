-- Eigenvectors and eigenvalues, after "Essence of Linear Algebra", chapter 14.
--
-- A transformation knocks most vectors off the line they started on. An
-- eigenvector stays on its own line: M only stretches it, by a number
-- called its eigenvalue. In symbols, M * v = lambda * v.
--
-- For a 2 by 2 matrix, two numbers M already gives us pin the eigenvalues
-- down. The trace is their sum and the determinant is their product. So
-- with m their mean (half the trace) and p their product (the determinant),
-- they are
--
--   m + sqrt(m^2 - p)   and   m - sqrt(m^2 - p)
--
-- When m^2 - p is negative there are none: M turns every line, as a
-- rotation does.
--
-- The picture: gray spokes run from vectors around a circle to where M
-- sends them. Most spokes swing sideways; along the colored lines they
-- only stretch. Those lines are the eigenvectors' spans.

-- The eigenvalues of a 2 by 2 matrix, biggest first: two, one or none.
local function eigenvalues(M)
    local m, p = M:trace() / 2, M:det()
    local gap = m * m - p
    if gap < 0 then return {} end
    local spread = math.sqrt(gap)
    if spread == 0 then return { m } end
    return { m + spread, m - spread }
end

-- A unit eigenvector for the eigenvalue lambda. M - lambda * I squishes the
-- eigenvector to zero, so each row of M - lambda * I has a dot product of
-- 0 with it: the eigenvector is perpendicular to the rows.
local function eigenvector(M, lambda)
    local shifted = M - lambda * mat(vec(1, 0), vec(0, 1))
    local row = vec(shifted[1].x, shifted[2].x)
    if row:length() < 1e-9 then row = vec(shifted[1].y, shifted[2].y) end
    if row:length() < 1e-9 then return vec(1, 0) end  -- M = lambda * I: every vector is one
    local v = row:perp():unit()
    -- -v is just as good an eigenvector; pick the one pointing right.
    if v.x < 0 or (v.x == 0 and v.y < 0) then v = -v end
    return v
end

local M = mat(vec(3, 0), vec(1, 2))
local SIZE = 4  -- the graph runs from -SIZE to SIZE both ways
local colors = { "crimson", "royalblue" }

graph(-SIZE, -SIZE, SIZE, SIZE)
axes()
hideturtle()

-- The spokes: a vector on the unit circle to its image.
pencolor("gray")
for angle = 0, 345, 15 do
    local v = vec(1, 0):rotate(angle)
    line(v, M * v)
end

for i, lambda in ipairs(eigenvalues(M)) do
    local v = eigenvector(M, lambda)
    -- The span: every multiple of v, out to the graph's edge.
    local reach = SIZE / math.max(math.abs(v.x), math.abs(v.y))
    pencolor(colors[i])
    pensize(1)
    line(-reach * v, reach * v)
    -- The eigenvector and its image, lambda times as long.
    pensize(4)
    line({ 0, 0 }, M * v)
    local tip, shown = M * v, string.format("%g", lambda)
    mark(tip.x, tip.y, colors[i], "lambda = " .. shown)
    print("eigenvalue " .. shown .. ", eigenvector " .. tostring(v)
        .. ": M * v = " .. tostring(M * v) .. ", lambda * v = " .. tostring(lambda * v))
end

print("trace " .. M:trace() .. " = sum of eigenvalues; det " .. M:det() .. " = their product")
