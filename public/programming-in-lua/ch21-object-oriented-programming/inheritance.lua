-- Programming in Lua, chapter 21: inheritance
-- A class is an object too, so a class can make a subclass with new, just
-- as it makes objects. Star:new() looks up a method first in the object,
-- then in Star, then in Shape. Star overrides draw; Spiral calls Shape's
-- draw for each turn, the way a subclass reuses its base class.

local Shape = { size = 60, color = "black", turn = 90, steps = 4 }

function Shape:new(o)
    o = o or {}
    self.__index = self
    return setmetatable(o, self)
end

function Shape:draw()
    pencolor(self.color)
    for _ = 1, self.steps do
        forward(self.size)
        left(self.turn)
    end
end

local Star = Shape:new({ steps = 5, turn = 144, color = "goldenrod" })

function Star:draw()                  -- overrides Shape.draw
    fillcolor(self.color)
    begin_fill()
    Shape.draw(self)                  -- the base class's draw, on this star
    end_fill()
end

local Spiral = Shape:new({ color = "purple", turns = 6 })

function Spiral:draw()
    for _ = 1, self.turns do
        Shape.draw(self)
        right(360 / self.turns)
    end
end

speed(0)
pensize(2)
hideturtle()
teleport(-190, 60) Shape:new():draw()
teleport(-90, 70)  Star:new({ size = 110 }):draw()
teleport(-60, -110) Star:new({ size = 70, color = "darkorange" }):draw()
teleport(120, 20)  Spiral:new({ size = 50 }):draw()

local spiral = Spiral:new()
print("spiral.steps comes from Shape: " .. spiral.steps)
print("getmetatable(Spiral) == Shape: " .. tostring(getmetatable(Spiral) == Shape))
