tracer(0)
speed(0)
for i = 1, 20000 do
  forward(1 + i % 7)
  right(61)
end
update()
