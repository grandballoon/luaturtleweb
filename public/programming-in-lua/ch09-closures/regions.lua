-- Programming in Lua, chapter 9: a taste of functional programming
-- A region is a function of a point that says whether the point is inside.
-- disk() makes one region; union, difference and translate make new
-- regions from old ones, all without storing a single point.
-- Here a waxing crescent moon (one disk minus another) and a few stars.

local function disk(cx, cy, r)
    return function(x, y)
        return (x - cx) ^ 2 + (y - cy) ^ 2 <= r ^ 2
    end
end

local function union(a, b)
    return function(x, y) return a(x, y) or b(x, y) end
end

local function difference(a, b)
    return function(x, y) return a(x, y) and not b(x, y) end
end

local function translate(region, dx, dy)
    return function(x, y) return region(x - dx, y - dy) end
end

local full = disk(20, 0, 140)
local moon = difference(full, translate(full, -70, 25))
local stars = union(disk(-150, 120, 10), union(disk(-120, -110, 7), disk(-170, 10, 5)))
local sky = union(moon, stars)

bgcolor("midnightblue")
tracer(0)
for y = -180, 180, 6 do
    for x = -180, 180, 6 do
        if sky(x, y) then
            teleport(x, y)
            dot(6, "gold")
        end
    end
end
update()
hideturtle()
