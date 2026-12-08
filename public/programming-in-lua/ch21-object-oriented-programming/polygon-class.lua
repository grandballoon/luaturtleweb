-- Programming in Lua, chapter 21: classes
-- An object is a table; its methods take the object as a first parameter,
-- self. The colon hides it: p:draw() means p.draw(p), and
-- "function Polygon:draw()" means "function Polygon.draw(self)".
-- A class is a table that objects use as their metatable's __index, so an
-- object finds there any method or default it lacks.

local Polygon = { sides = 4, size = 50, color = "black" }   -- defaults

function Polygon:new(o)
    o = o or {}
    self.__index = self
    return setmetatable(o, self)
end

function Polygon:draw(x, y)
    teleport(x, y)
    pencolor(self.color)
    for _ = 1, self.sides do
        forward(self.size)
        left(360 / self.sides)
    end
end

function Polygon:grow(factor)
    self.size = self.size * factor   -- writes a field in this object only
end

local square = Polygon:new()
local triangle = Polygon:new({ sides = 3, color = "crimson" })
local octagon = Polygon:new({ sides = 8, size = 30, color = "royalblue" })

speed(0)
pensize(3)
hideturtle()
square:draw(-190, 40)
triangle:draw(-90, 40)
octagon:draw(50, 40)
for _ = 1, 2 do triangle:grow(1.5) end
triangle:draw(-150, -180)
print("triangle.size = " .. triangle.size .. ", the class's size is still " .. Polygon.size)
