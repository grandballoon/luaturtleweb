-- test/programming_in_lua_test.lua
--
-- The Programming in Lua programs (public/programming-in-lua/chNN-*/*.lua): every
-- one runs on the host without an error and draws inside the canvas, on a
-- wide canvas and on a small square one, and starts with a comment naming
-- its chapter. They teach Lua 5.4, the web's Lua (integer division,
-- bitwise operators, utf8, string.pack), so under LuaJIT this suite only
-- says it was skipped.
--
-- Run from the repo root:  lua test/programming_in_lua_test.lua

if jit then
    print("0 passed, 0 failed (skipped: these programs are Lua 5.4)")
    return
end

package.path = "public/?.lua;" .. package.path

local programs = dofile("test/program_check.lua")

local DIR = "public/programming-in-lua"

local failures, passed = 0, 0

local function check(ok, message)
    if ok then
        passed = passed + 1
    else
        failures = failures + 1
        print("FAIL  " .. message)
    end
end

local paths = {}
local ls = io.popen('ls "' .. DIR .. '"/ch*/*.lua')
for path in ls:lines() do paths[#paths + 1] = path end
ls:close()
check(#paths > 0, "there are no programs in " .. DIR)

for _, path in ipairs(paths) do
    local name = path:sub(#DIR + 2)
    local file = assert(io.open(path))
    local code = file:read("a")
    file:close()

    local chapter = tonumber(name:match("^ch(%d+)"))
    check(code:match("^%-%- Programming in Lua, chapter " .. chapter .. ": %S"),
        name .. " doesn't start with \"-- Programming in Lua, chapter " .. chapter .. ": ...\"")

    for _, size in ipairs(programs.SIZES) do
        local w, h = size[1], size[2]
        local host, err = programs.run(code, w, h)
        check(host ~= nil, string.format("%s at %dx%d %s", name, w, h, tostring(err)))
        if host then
            local outside, inked = programs.off_canvas(host, w, h)
            check(inked > 0, string.format("%s at %dx%d draws nothing", name, w, h))
            check(outside == 0, string.format("%s at %dx%d draws %d points off the canvas", name, w, h, outside))
        end
    end
end

print(string.format("%d passed, %d failed", passed, failures))
os.exit(failures == 0 and 0 or 1)
