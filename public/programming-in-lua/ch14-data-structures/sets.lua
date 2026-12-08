-- Programming in Lua, chapter 14: sets
-- A set is a table whose keys are its members, each with the value true:
-- membership is one lookup, set[key]. Two tables are equal only if they are
-- the same table, so a point goes into the set as a string key, "x,y".
-- A random walk on a grid: a cell is red the first time, blue after that.

local visited = {}
local fresh, again = 0, 0
local x, y = 0, 0
local moves = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

tracer(0)
for _ = 1, 600 do
    local key = x .. "," .. y
    teleport(x * 12, y * 12)
    if visited[key] then
        again = again + 1
        dot(6, "steelblue")
    else
        visited[key] = true
        fresh = fresh + 1
        dot(10, "crimson")
    end
    local move = moves[math.random(#moves)]
    x = math.max(-14, math.min(14, x + move[1]))
    y = math.max(-14, math.min(14, y + move[2]))
end
update()
hideturtle()
print(fresh .. " cells visited, " .. again .. " steps onto a cell seen before")
