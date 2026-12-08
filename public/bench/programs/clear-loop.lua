tracer(0)
hideturtle()
for frame = 1, 120 do
  clear()
  home()
  setheading(frame * 3)
  for side = 1, 6 do
    forward(90)
    right(60)
  end
  update()
end
