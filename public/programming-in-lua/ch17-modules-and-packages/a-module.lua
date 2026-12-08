-- Programming in Lua, chapter 17: modules
-- A module is a chunk of code that builds a table of functions and returns
-- it. Its locals stay private: only what it puts in the table is shared.
-- require runs a module's code the first time and keeps the table in
-- package.loaded, so later requires get the same table.
-- The playground has no files to require from, so this program writes its
-- own small require over a table of module sources.

local sources = {
    shapes = [[
        local M = {}

        local function side_angle(n) return 360 / n end   -- private

        function M.polygon(n, size)
            for _ = 1, n do forward(size) left(side_angle(n)) end
        end

        function M.star(size)
            for _ = 1, 5 do forward(size) right(144) end
        end

        print("shapes loaded")
        return M
    ]],
}

local loaded = {}

local function require(name)
    if loaded[name] == nil then
        local chunk = assert(load(sources[name], "=" .. name))
        loaded[name] = chunk(name) or true
    end
    return loaded[name]
end

local shapes = require("shapes")
local again = require("shapes")          -- doesn't print "shapes loaded" again
print("the same table both times: " .. tostring(shapes == again))
print("the private function is hidden: " .. tostring(shapes.side_angle == nil))

speed(0)
pensize(3)
pencolor("seagreen") teleport(-170, -60) shapes.polygon(6, 60)
pencolor("purple")   teleport(20, 40)    shapes.star(170)
hideturtle()
