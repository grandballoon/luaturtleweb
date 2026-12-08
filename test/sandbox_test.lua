-- test/sandbox_test.lua
--
-- The standard library a program sees (public/turtle/sandbox.lua), through
-- the host's env, as a program would use it: its own metatables, locked
-- host ones, copies of the shared libraries, load, coroutines (including
-- under a host that yields after each frame, as the desktop app does), and
-- errors a program may not catch.
--
-- Run from the repo root:  lua test/sandbox_test.lua

package.path = "public/?.lua;" .. package.path

local Host    = require("turtle.host")
local Sandbox = require("turtle.sandbox")

local failures, passed = 0, 0

local function test(name, fn)
    local ok, err = pcall(fn)
    if ok then
        passed = passed + 1
    else
        failures = failures + 1
        print("FAIL  " .. name .. "\n      " .. tostring(err))
    end
end

local function eq(actual, expected, what)
    if actual ~= expected then
        error(what .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual), 2)
    end
end

-- Runs code in a fresh host's env and returns the env, after the program
-- ran; opts go to Host.new.
local function run(code, opts)
    opts = opts or {}
    opts.seed = 0
    opts.print = opts.print or function() end
    local env = Host.new(opts).env()
    assert(load(code, "user_code", "t", env))()
    return env
end

local function fails(code, opts)
    local ok, err = pcall(run, code, opts)
    assert(not ok, "expected the program to fail")
    return tostring(err)
end

-- Metatables ----------------------------------------------------------

test("a program's own metatable gives its tables operators", function()
    local env = run([[
        local V = {}
        V.__add = function(a, b) return setmetatable({ a[1] + b[1] }, V) end
        local sum = setmetatable({ 2 }, V) + setmetatable({ 3 }, V)
        result = sum[1]
        same = getmetatable(sum) == V
    ]])
    eq(env.result, 5, "the sum")
    eq(env.same, true, "getmetatable returns the program's metatable")
end)

test("the host's metatables read as locked and can't be replaced", function()
    local env = run([[
        of_vector = getmetatable(vec(1, 2))
        of_string = getmetatable("text")
        of_control = getmetatable(button({ label = "go" }))
    ]])
    eq(env.of_vector, Sandbox.LOCKED, "a vector")
    eq(env.of_string, Sandbox.LOCKED, "a string")
    eq(env.of_control, Sandbox.LOCKED, "a button")
    local err = fails("setmetatable(vec(1, 2), {})")
    assert(err:find("protected metatable", 1, true), err)
end)

test("a program may set the metatable of _G, its own environment", function()
    local env = run([[
        marker = 1
        same = _G.marker == 1
        setmetatable(_G, { __index = function(_, name) return "no " .. name end })
        answer = undefined_name
    ]])
    eq(env.same, true, "_G is the env")
    eq(env.answer, "no undefined_name", "the program's __index")
end)

test("setmetatable checks its arguments as Lua does", function()
    assert(fails("setmetatable(1, {})"):find("table expected", 1, true))
    assert(fails("setmetatable({}, 1)"):find("nil or table expected", 1, true))
end)

-- Shared libraries ----------------------------------------------------

test("string, table, math, os and utf8 are copies", function()
    local rep, insert, sin = string.rep, table.insert, math.sin
    run([[
        string.rep = nil
        function string.shout(s) return s:upper() .. "!" end
        table.insert = nil
        math.sin = nil
        os.time = nil
        if utf8 then utf8.char = nil end
    ]])
    eq(string.rep, rep, "string.rep")
    eq(string.shout, nil, "string.shout")
    eq(table.insert, insert, "table.insert")
    eq(math.sin, sin, "math.sin")
    assert(os.time, "os.time")
    if utf8 then assert(utf8.char, "utf8.char") end
    -- and the next run starts with the real ones again
    local env = run("ok = string.rep('ab', 2) == 'abab'")
    eq(env.ok, true, "a later run's string.rep")
end)

test("the library leaves out what reaches past the program", function()
    local env = run("")
    for _, name in ipairs({ "io", "require", "dofile", "loadfile", "debug", "package" }) do
        eq(env[name], nil, name)
    end
    eq(env.string.dump, nil, "string.dump")
    eq(env.os.execute, nil, "os.execute")
    eq(env.os.getenv, nil, "os.getenv")
    eq(env.os.clock, nil, "os.clock")
    assert(env.os.time and env.os.date and env.os.difftime, "the time and dates")
end)

test("the program's clock reads the moment the run began", function()
    local env = run([[
        now = os.time()
        later = os.time()
        today = os.date("*t")
        new_year = os.time({ year = 2027, month = 1, day = 1, hour = 0 })
        same_day = os.date("%Y-%m-%d", new_year)
    ]], { time = 1800000000 })
    eq(env.now, 1800000000, "os.time()")
    eq(env.later, env.now, "it stands still")
    eq(env.today.year, os.date("*t", 1800000000).year, "os.date()")
    eq(env.same_day, "2027-01-01", "os.date of a given time")
    eq(env.new_year, os.time({ year = 2027, month = 1, day = 1, hour = 0 }), "os.time of a table")
end)

test("collectgarbage counts and collects, and keeps its tuning to itself", function()
    local env = run("kb = collectgarbage('count'); collectgarbage(); collectgarbage('collect')")
    eq(type(env.kb), "number", "count")
    assert(fails("collectgarbage('stop')"):find("not available", 1, true))
end)

-- load ----------------------------------------------------------------

test("load runs text in the program's environment unless given another", function()
    local env = run([[
        x = 10
        doubled = load("return x * 2")()
        local alone = load("return x", "alone", "t", { x = 1 })
        own = alone()
        local f, err = load("return 1", "b", "b")
        text_only = f ~= nil
    ]])
    eq(env.doubled, 20, "the program's x")
    eq(env.own, 1, "the given environment's x")
    eq(env.text_only, true, "load accepts text even when asked for binary only")
end)

test("load can't reach the host's globals", function()
    local env = run("seen = load('return _turtle_secret')()")
    _G._turtle_secret = "secret"
    local env2 = run("seen = load('return _turtle_secret')()")
    _G._turtle_secret = nil
    eq(env.seen, nil, "before")
    eq(env2.seen, nil, "after")
end)

-- Coroutines ----------------------------------------------------------

test("coroutines yield and resume with values", function()
    local env = run([[
        local co = coroutine.create(function(a)
            local b = coroutine.yield(a + 1)
            return b * 10
        end)
        _, first = coroutine.resume(co, 1)
        _, second = coroutine.resume(co, 5)
        status = coroutine.status(co)
        again = { coroutine.resume(co) }
        inside = coroutine.wrap(function() return coroutine.isyieldable() end)()
        outside = coroutine.isyieldable()
    ]])
    eq(env.first, 2, "the first yield")
    eq(env.second, 50, "the return")
    eq(env.status, "dead", "status")
    eq(env.again[1], false, "a dead coroutine can't resume")
    eq(env.inside, true, "yieldable inside")
    eq(env.outside, false, "not yieldable outside")
end)

test("wrap makes a generator, and its errors reach the caller", function()
    local env = run([[
        local squares = coroutine.wrap(function()
            for i = 1, 3 do coroutine.yield(i * i) end
        end)
        list = { squares(), squares(), squares() }
        local boom = coroutine.wrap(function() error("inside", 0) end)
        ok, err = pcall(boom)
    ]])
    eq(table.concat(env.list, " "), "1 4 9", "the squares")
    eq(env.ok, false, "the error")
    eq(env.err, "inside", "its message")
end)

test("yield outside a coroutine is an error, even under a yielding host", function()
    assert(fails("coroutine.yield(1)"):find("outside a coroutine", 1, true))
    local co = coroutine.create(function() return pcall(run, "coroutine.yield(1)") end)
    local _, ok, err = coroutine.resume(co)
    eq(ok, false, "the program fails")
    assert(tostring(err):find("outside a coroutine", 1, true), tostring(err))
end)

-- The desktop app runs the program in a coroutine and yields it after
-- every frame. A program's coroutine that draws must still see only its
-- own yields, and the host must still see every frame.
test("a host's frame yields pass through a program's coroutines", function()
    local FRAME = {}
    local frames = 0
    local env
    local program = coroutine.create(function()
        env = run([[
            speed(1)
            local walker = coroutine.wrap(function()
                for i = 1, 3 do
                    forward(10)
                    local inner = coroutine.wrap(function() forward(1); coroutine.yield("in") end)
                    coroutine.yield(i, inner())
                end
            end)
            got = {}
            for _ = 1, 3 do
                local i, from_inner = walker()
                got[#got + 1] = i .. from_inner
            end
            x = xcor()
        ]], { post_frame = function() coroutine.yield(FRAME) end })
    end)
    while true do
        local ok, signal = coroutine.resume(program)
        assert(ok, signal)
        if coroutine.status(program) == "dead" then break end
        eq(signal, FRAME, "only frames reach the host")
        frames = frames + 1
    end
    eq(table.concat(env.got, " "), "1in 2in 3in", "the program's own yields")
    eq(env.x, 33, "the turtle walked")
    assert(frames > 3, "the host saw the frames, got " .. frames)
end)

test("each coroutine a program makes goes to on_coroutine", function()
    local made = 0
    run("coroutine.wrap(function() end)(); coroutine.create(print)",
        { on_coroutine = function(co) made = made + 1; eq(type(co), "thread", "a coroutine") end })
    eq(made, 2, "both coroutines")
end)

-- Errors a program may not catch ---------------------------------------

test("pcall, xpcall and coroutines re-raise a fatal error", function()
    local function stop() return error("__STOPPED__", 0) end
    local opts = function()
        return { fatal = function(e) return e == "__STOPPED__" end }
    end
    local programs = {
        "pcall(stop)",
        "xpcall(stop, function(e) return e end)",
        "coroutine.resume(coroutine.create(stop))",
        "pcall(coroutine.wrap(stop))",
    }
    for _, code in ipairs(programs) do
        local o = opts()
        local env = Host.new(o).env()
        env.stop = stop
        local ok, err = pcall(assert(load(code .. "; reached = true", "user_code", "t", env)))
        eq(ok, false, code)
        eq(err, "__STOPPED__", code)
        eq(env.reached, nil, code .. " stopped the program")
    end
    -- and an ordinary error is still the program's to catch
    local env = run([[
        ok, err = pcall(error, "mine", 0)
        handled = select(2, xpcall(error, function(e) return "handled " .. e end, "mine", 0))
    ]], { fatal = function(e) return e == "__STOPPED__" end })
    eq(env.ok, false, "pcall")
    eq(env.err, "mine", "pcall's error")
    eq(env.handled, "handled mine", "xpcall's handler")
end)

print(string.format("%d passed, %d failed", passed, failures))
os.exit(failures == 0 and 0 or 1)
