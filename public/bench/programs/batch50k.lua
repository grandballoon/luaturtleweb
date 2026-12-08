-- 50,000 strokes drawn under tracer(0) before a single update(): more
-- than the infinite-loop guard's 50M instructions, so this checks that
-- batched drawing counts as drawing.
tracer(0)
hideturtle()
for i = 1, 50000 do
  pencolor((i % 255) / 255, 0.3, 1 - (i % 255) / 255)
  forward(i / 160)
  left(59.7)
end
update()
