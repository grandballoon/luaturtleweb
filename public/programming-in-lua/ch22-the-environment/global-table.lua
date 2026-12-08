-- Programming in Lua, chapter 22: the global table
-- Global variables live in an ordinary table, _G, keyed by name. So a
-- program can read and write a global whose name it only knows at run
-- time: _G[name]. getfield follows a dotted name like "styles.leaf.color"
-- one table at a time.

local function getfield(path)
    local value = _G
    for name in path:gmatch("[%a_][%w_]*") do
        value = value[name]
        if value == nil then return nil end
    end
    return value
end

local function setfield(path, value)
    local t = _G
    for name, dot in path:gmatch("([%a_][%w_]*)(%.?)") do
        if dot == "." then
            t[name] = t[name] or {}
            t = t[name]
        else
            t[name] = value
        end
    end
end

setfield("styles.leaf.color", "forestgreen")
setfield("styles.leaf.size", 70)
setfield("styles.stem.color", "saddlebrown")

-- Commands are globals too: a triangle from names in a list.
local moves = { "forward", "left", "forward", "left", "forward" }
local amounts = { 60, 120, 60, 120, 60 }

speed(0)
pensize(4)
hideturtle()
_G["pencolor"](getfield("styles.stem.color"))
teleport(0, -180)
setheading(90)
forward(180)
pencolor(getfield("styles.leaf.color"))
fillcolor(getfield("styles.leaf.color"))
for _, angle in ipairs({ 30, 150 }) do
    teleport(0, 0)
    setheading(angle)
    begin_fill()
    circle(getfield("styles.leaf.size"), 90)
    left(90)
    circle(getfield("styles.leaf.size"), 90)
    end_fill()
end
teleport(-60, 100)
setheading(0)
pencolor("goldenrod")
for i, name in ipairs(moves) do _G[name](amounts[i]) end

print("getfield(\"styles.leaf.size\") = " .. getfield("styles.leaf.size"))
print("getfield(\"styles.root.size\") = " .. tostring(getfield("styles.root.size")))
