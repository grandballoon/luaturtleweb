-- test/linear_algebra_test.lua
--
-- The linear algebra example programs (linear-algebra/*.lua): each runs
-- without an error at every canvas size the library is checked at, draws
-- something, and keeps its ink on the canvas.
--
-- Run from the repo root:  lua test/linear_algebra_test.lua

package.path = "public/?.lua;test/?.lua;" .. package.path

local program = require("program_check")

local failures, passed = 0, 0

local function check(ok, message)
    if ok then
        passed = passed + 1
    else
        failures = failures + 1
        print("FAIL  " .. message)
    end
end

local names = {}
local listing = assert(io.popen("ls linear-algebra"))
for name in listing:lines() do
    if name:match("%.lua$") then names[#names + 1] = name end
end
listing:close()
check(#names > 0, "found no programs in linear-algebra/")

for _, name in ipairs(names) do
    local file = assert(io.open("linear-algebra/" .. name))
    local code = file:read("*a")
    file:close()
    for _, size in ipairs(program.SIZES) do
        local where = string.format("%s at %dx%d", name, size[1], size[2])
        local host, err = program.run(code, size[1], size[2])
        check(host ~= nil, where .. " " .. tostring(err))
        if host then
            local outside, inked = program.off_canvas(host, size[1], size[2])
            check(inked > 0, where .. " draws nothing")
            check(outside == 0, string.format("%s puts %d of %d points off the canvas", where, outside, inked))
        end
    end
end

print(passed .. " passed, " .. failures .. " failed")
if failures > 0 then os.exit(1) end
