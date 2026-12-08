-- Programming in Lua, chapter 14: queues
-- A queue keeps two indices, first and last, so pushing at one end and
-- popping from the other take the same time however long the queue is
-- (table.remove(t, 1) would shift every item along).
-- The turtle stamps as it walks; the queue holds the stamps' ids, and the
-- oldest is cleared whenever there are more than twelve. A faint line
-- shows the whole walk.

local function new_queue()
    return { first = 1, last = 0 }
end

local function push(queue, value)
    queue.last = queue.last + 1
    queue[queue.last] = value
end

local function pop(queue)
    local value = queue[queue.first]
    queue[queue.first] = nil          -- let the item go
    queue.first = queue.first + 1
    return value
end

local function length(queue) return queue.last - queue.first + 1 end

local stamps = new_queue()
speed(6)
pencolor("lightgray")
fillcolor("darkorange")
for _ = 1, 80 do
    forward(18)
    left(math.random(-40, 40))
    if math.abs(xcor()) > 160 or math.abs(ycor()) > 160 then setheading(towards(0, 0)) end
    push(stamps, stamp())
    if length(stamps) > 12 then clearstamp(pop(stamps)) end
end
print("stamps on the canvas: " .. length(stamps) .. ", ids " .. stamps.first .. " to " .. stamps.last)
