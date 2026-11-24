penup()
local ids = {}
for i = 1, 24 do
  forward(30)
  right(15)
  ids[i] = stamp()
end
clearstamp(ids[12])
clearstamps(4)
clearstamps(-4)
clearstamps()
