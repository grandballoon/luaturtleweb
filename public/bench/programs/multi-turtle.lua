local a, b, c = Turtle(), Turtle(), Turtle()
a:pencolor("crimson")
b:pencolor("seagreen")
c:pencolor("royalblue")
b:left(120)
c:left(240)
for i = 1, 24 do
  a:forward(i * 2)
  a:right(50)
  b:forward(i * 2)
  b:right(50)
  c:forward(i * 2)
  c:right(50)
end
