-- Programming in Lua, chapter 20: proxies with __index and __newindex
-- A proxy is an empty table whose metatable decides what reading and
-- writing it mean. __index, as a function, runs on every read of a missing
-- field; __newindex runs on every write of one. __call makes the table
-- callable like a function.
-- Here the proxy is the turtle: write pos.x and the turtle moves.

local pos = setmetatable({}, {
    __index = function(_, key)
        if key == "x" then return xcor() end
        if key == "y" then return ycor() end
        if key == "heading" then return heading() end
    end,
    __newindex = function(_, key, value)
        if key == "x" then setx(value)
        elseif key == "y" then sety(value)
        elseif key == "heading" then setheading(value)
        else error("pos has no field " .. key, 2) end
    end,
    __call = function(_, x, y) setpos(x, y) end,
})

speed(4)
pensize(3)
pencolor("teal")
pos.x = 150
pos.y = 150
pos.x = -150
pos.y = -150
pos(150, -150)
pos.heading = 135
forward(100)
print("the turtle is at " .. math.floor(pos.x) .. ", " .. math.floor(pos.y) .. " facing " .. pos.heading)

-- A read-only table: the proxy stays empty, so every write reaches __newindex.
local function read_only(t)
    return setmetatable({}, {
        __index = t,
        __newindex = function() error("this table is read-only", 2) end,
    })
end
local days = read_only({ "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" })
print(days[2], pcall(function() days[2] = "Moon" end))

local ok, err = pcall(function() pos.z = 1 end)
print(err)
hideturtle()
