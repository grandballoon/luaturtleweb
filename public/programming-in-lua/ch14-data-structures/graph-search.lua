-- Programming in Lua, chapter 14: graphs
-- Each node is a table with its name, its place, and adj, the set of nodes
-- its arcs lead to. A node table can be a key in another table, so adj
-- holds the nodes themselves, not their names.
-- A breadth-first search finds the path with fewest arcs from A to H.

local places = {
    A = { -170, 0 }, B = { -90, 110 }, C = { -90, -110 }, D = { 0, 30 },
    E = { 10, -140 }, F = { 90, 120 }, G = { 100, -40 }, H = { 180, 20 },
}
local arcs = { "AB", "AC", "BD", "CD", "CE", "DF", "DG", "EG", "FH", "GH", "BF" }

local nodes = {}
for name, place in pairs(places) do
    nodes[name] = { name = name, x = place[1], y = place[2], adj = {} }
end
for _, arc in ipairs(arcs) do
    local a, b = nodes[arc:sub(1, 1)], nodes[arc:sub(2, 2)]
    a.adj[b] = true
    b.adj[a] = true
end

-- came_from[node] is the node the search reached it from.
local function search(from, to)
    local came_from = { [from] = from }
    local frontier = { from }
    local i = 1
    while frontier[i] do
        local node = frontier[i]
        i = i + 1
        if node == to then break end
        for next_node in pairs(node.adj) do
            if not came_from[next_node] then
                came_from[next_node] = node
                frontier[#frontier + 1] = next_node
            end
        end
    end
    local path = { to }
    while path[1] ~= from do table.insert(path, 1, came_from[path[1]]) end
    return path
end

speed(0)
hideturtle()
pensize(2)
for _, arc in ipairs(arcs) do
    local a, b = nodes[arc:sub(1, 1)], nodes[arc:sub(2, 2)]
    line(a.x, a.y, b.x, b.y)
end
local path = search(nodes.A, nodes.H)
pensize(6)
pencolor("crimson")
for i = 2, #path do line(path[i - 1].x, path[i - 1].y, path[i].x, path[i].y) end
for _, node in pairs(nodes) do
    teleport(node.x, node.y)
    dot(28, "white")
    dot(24, "black")
    teleport(node.x, node.y - 7)
    color("white")
    write(node.name, false, "center", { "Arial", 13 })
end
local names = {}
for i, node in ipairs(path) do names[i] = node.name end
print("path: " .. table.concat(names, " -> "))
