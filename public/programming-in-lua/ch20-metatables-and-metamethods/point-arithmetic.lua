-- Programming in Lua, chapter 20: arithmetic metamethods
-- setmetatable gives a table a metatable. When Lua adds two tables, it
-- looks in the metatable for __add and calls it; likewise __sub, __mul,
-- __div, __unm (unary minus), __eq for == and __tostring for tostring.
-- With these, points add like numbers. The chaos game: jump halfway to a
-- random corner, again and again, and a Sierpinski triangle appears.

local Point = {}

local function point(x, y)
    return setmetatable({ x = x, y = y }, Point)
end

Point.__add = function(a, b) return point(a.x + b.x, a.y + b.y) end
Point.__sub = function(a, b) return point(a.x - b.x, a.y - b.y) end
Point.__div = function(a, k) return point(a.x / k, a.y / k) end
Point.__unm = function(a) return point(-a.x, -a.y) end
Point.__eq = function(a, b) return a.x == b.x and a.y == b.y end
Point.__tostring = function(a) return string.format("(%g, %g)", a.x, a.y) end

local corners = { point(0, 180), point(-190, -150), point(190, -150) }
local p = point(0, 0)

tracer(0)
for i = 1, 4000 do
    local corner = corners[math.random(3)]
    p = (p + corner) / 2
    if i > 10 then
        teleport(p.x, p.y)
        dot(2, i % 3 == 0 and "crimson" or "darkslateblue")
    end
end
update()
hideturtle()

print("last point: " .. tostring(p))
print("point(1, 2) == point(1, 2): " .. tostring(point(1, 2) == point(1, 2)))
print("-(corner 1 - corner 2) = " .. tostring(-(corners[1] - corners[2])))
