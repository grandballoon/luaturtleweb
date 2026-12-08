-- A game loop: 300 balls cleared and redrawn every frame. Every frame is a
-- reset, and the canvas never holds more than 300 dots, however long the
-- segment log grows.
tracer(0)
hideturtle()
local balls = {}
for i = 1, 300 do
  balls[i] = { x = math.random(-350, 350), y = math.random(-250, 250),
               dx = math.random(-6, 6), dy = math.random(-6, 6),
               size = math.random(6, 24) }
end
for frame = 1, 400 do
  clear()
  for _, b in ipairs(balls) do
    b.x, b.y = b.x + b.dx, b.y + b.dy
    if math.abs(b.x) > 380 then b.dx = -b.dx end
    if math.abs(b.y) > 280 then b.dy = -b.dy end
    teleport(b.x, b.y)
    dot(b.size, (b.x + 400) / 800, 0.5, (b.y + 300) / 600)
  end
  update()
end
