-- test/frames_test.lua
--
-- Incremental frames (public/turtle/frames.lua): a renderer that starts
-- over on a reset and appends otherwise always holds exactly what the
-- host's visible_segments() says the canvas shows. Checked after every
-- frame a program posts, for scripted programs that exercise each reset
-- rule and for random programs from a seeded fuzzer, and append-only
-- programs send each segment once, with a single reset.
--
-- The same frames also check the screen's clear filter, which tracks each
-- turtle's latest clear as entries are appended (screen.lua), against the
-- whole-log scan it replaced.
--
-- Run from the repo root:  lua test/frames_test.lua

package.path = "public/?.lua;" .. package.path

local Host   = require("turtle.host")
local Frames = require("turtle.frames")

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

-- Values as text, so segments compare by contents; numbers to 9 places.
local function show(v)
    if type(v) == "number" then
        local s = string.format("%.9f", v):gsub("0+$", ""):gsub("%.$", "")
        return s == "-0" and "0" or s
    end
    if type(v) ~= "table" then return tostring(v) end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    local parts = {}
    for _, k in ipairs(keys) do parts[#parts + 1] = tostring(k) .. "=" .. show(v[k]) end
    return "{" .. table.concat(parts, " ") .. "}"
end

-- What the canvas shows, from scratch: every turtle's latest clear found
-- by scanning the whole log, then the stamp and undo filters as the
-- screen has them.
local function visible_from_scratch(screen)
    local last_clear = {}
    for i, seg in ipairs(screen.segments) do
        if seg.type == "clear" then last_clear[seg.turtle_id] = i end
    end
    local after = {}
    for i, seg in ipairs(screen.segments) do
        local boundary = last_clear[seg.turtle_id]
        if boundary == nil or i > boundary then after[#after + 1] = seg end
    end
    return screen:_filter_undo_hidden(screen:_filter_cleared_stamps(after))
end

-- A host whose every frame goes through take(), applied to a simulated
-- renderer's list the way renderer.js applies it, and compared with what
-- the canvas should show. Returns the host's env and the run's counts.
local function harness()
    local counts = { frames = 0, resets = 0, sent = 0 }
    local state, shown = nil, {}
    local host
    local function frame()
        local reset, segments
        reset, segments, state = Frames.take(state, host.screen(), host.plane())
        segments = host.project(segments)
        counts.frames = counts.frames + 1
        counts.sent = counts.sent + #segments
        if reset then
            counts.resets = counts.resets + 1
            shown = {}
        end
        for _, seg in ipairs(segments) do shown[#shown + 1] = seg end
        local want = show(host.visible_segments())
        local scratch = show(host.project(visible_from_scratch(host.screen())))
        if scratch ~= want then
            error(string.format("after frame %d the screen shows\n        %s\n      but from scratch it is\n        %s",
                counts.frames, want, scratch), 0)
        end
        local got = show(shown)
        if got ~= want then
            error(string.format("after frame %d the renderer holds\n        %s\n      but the canvas shows\n        %s",
                counts.frames, got, want), 0)
        end
    end
    host = Host.new({ width = 400, height = 300, seed = 1, print = function() end,
                      post_frame = function() frame() end })
    local env = host.env()
    frame()   -- the blank canvas the program starts from
    return env, counts, frame, host
end

local function run(code)
    local env, counts, frame, host = harness()
    -- The default turtle with the methods a Turtle() has, for the fuzzer.
    env.default_turtle = function()
        return setmetatable({}, { __index = function(_, name)
            local f = env[name]
            return function(_, ...) return f(...) end
        end })
    end
    local chunk = assert(load(code, "user_code", "t", env))
    chunk()
    frame()   -- the last frame, as the worker posts it
    return counts, host
end

----------------------------------------------------------------
-- Append-only programs: one reset, each segment sent once
----------------------------------------------------------------

test("filled circles send each segment once, after one reset", function()
    local counts, host = run([[
        color("steelblue")
        fillcolor("lightblue", 0.5)
        for i = 1, 30 do
            begin_fill()
            circle(100)
            right(33)
            end_fill()
        end
    ]])
    assert(counts.resets == 1, "resets: " .. counts.resets)
    assert(counts.sent == #host.screen().segments,
        string.format("sent %d of %d logged", counts.sent, #host.screen().segments))
end)

test("a game loop's clear filter starts at its latest clear", function()
    local _, host = run([[
        tracer(0)
        for frame = 1, 50 do
            clear()
            for i = 1, 20 do teleport(i * 5, frame); dot(4) end
            update()
        end
    ]])
    local screen = host.screen()
    assert(#screen.segments == 50 * 21, "logged: " .. #screen.segments)
    assert(screen._live_from == #screen.segments - 19, "scans from " .. screen._live_from)
end)

test("a turtle that never clears keeps the scan from passing its drawing", function()
    local _, host = run([[
        local t = Turtle()
        t:forward(10)
        for frame = 1, 5 do clear(); forward(5) end
    ]])
    local screen = host.screen()
    assert(screen._live_from <= 2, "scans from " .. screen._live_from)
    assert(#host.visible_segments() >= 2)
end)

test("dots, text, stamps and lines append without a reset", function()
    local counts, host = run([[
        speed(0)
        for i = 1, 20 do
            forward(10); dot(5); stamp(); left(18)
            if i % 5 == 0 then write("x" .. i) end
        end
    ]])
    assert(counts.resets == 1, "resets: " .. counts.resets)
    assert(counts.sent == #host.screen().segments)
end)

test("two turtles drawing in turns append without a reset", function()
    local counts = run([[
        local t = Turtle()
        for i = 1, 10 do forward(10); t:back(10); left(36); t:right(36) end
    ]])
    assert(counts.resets == 1, "resets: " .. counts.resets)
end)

----------------------------------------------------------------
-- Each reset rule
----------------------------------------------------------------

test("clear and reset start over, and the frames after append again", function()
    local counts = run([[
        forward(50); clear(); forward(50); left(90); forward(20)
        reset(); forward(30)
    ]])
    assert(counts.resets >= 3, "resets: " .. counts.resets)
end)

test("one turtle's clear keeps the other's drawing", function()
    run([[
        local t = Turtle()
        t:forward(40); forward(40); clear(); left(90); forward(40); t:clear(); forward(10)
    ]])
end)

test("clearstamp and clearstamps take stamps away", function()
    run([[
        speed(0)
        local ids = {}
        for i = 1, 6 do ids[i] = stamp(); forward(20) end
        clearstamp(ids[2])
        forward(5)
        clearstamps(2)
        forward(5)
        clearstamps(-1)
        stamp()
        clearstamps()
    ]])
end)

test("a stamp id cleared before its stamp exists is never shown", function()
    run([[
        speed(0)
        clearstamp(3)
        for i = 1, 4 do stamp(); forward(10) end
    ]])
end)

test("undo takes segments and stamps away, and redraws what clearstamp took", function()
    run([[
        speed(0)
        forward(30); left(90); forward(30)
        undo(); undo()
        local id = stamp(); forward(10)
        clearstamp(id)
        undo()
        forward(10); undo()
        begin_fill(); circle(20); end_fill(); undo()
    ]])
end)

test("a new turtle's undo is noticed", function()
    run([[
        local t = Turtle()
        t:forward(20); t:undo(); forward(10)
    ]])
end)

test("setworldcoordinates and graph reproject what is already drawn", function()
    run([[
        forward(50); left(90); forward(50)
        setworldcoordinates(-10, -10, 10, 10)
        forward(2); dot(4); write("hi"); stamp()
        graph(0, 0, 20, 20)
        forward(3)
        graph(-5, -5, 5, 5, "stretch")
        forward(1)
    ]])
end)

test("tracer batches still add up", function()
    run([[
        tracer(7)
        for i = 1, 40 do forward(5); left(9) end
        update()
        tracer(0)
        for i = 1, 40 do forward(5); right(9) end
        update()
    ]])
end)

----------------------------------------------------------------
-- A seeded fuzzer: random programs, checked after every frame
----------------------------------------------------------------

local ACTIONS = {
    function(r) return string.format("t[%d]:forward(%d)", r(3), r(30)) end,
    function(r) return string.format("t[%d]:left(%d)", r(3), r(180)) end,
    function(r) return string.format("t[%d]:circle(%d, %d)", r(3), r(30), r(360)) end,
    function(r) return string.format("t[%d]:dot(%d)", r(3), r(10)) end,
    function(r) return string.format("t[%d]:write(%q)", r(3), "w" .. r(9)) end,
    function(r) return string.format("ids[#ids + 1] = t[%d]:stamp()", r(3)) end,
    function(r) return string.format("if #ids > 0 then t[%d]:clearstamp(ids[%d] or 1) end", r(3), r(8)) end,
    function(r) return string.format("t[%d]:clearstamps(%d)", r(3), r(5) - 3) end,
    function(r) return string.format("t[%d]:undo()", r(3)) end,
    function(r) return string.format("t[%d]:undo(); t[%d]:undo()", r(3), r(3)) end,
    function(r) return string.format("t[%d]:begin_fill()", r(3)) end,
    function(r) return string.format("t[%d]:end_fill()", r(3)) end,
    function(r) return string.format("if %d == 1 then t[%d]:clear() end", r(6), r(3)) end,
    function(r) return string.format("if %d == 1 then t[%d]:reset() end", r(8), r(3)) end,
    function(r) return string.format("t[%d]:penup(); t[%d]:forward(%d); t[%d]:pendown()", r(3), r(3), r(20), r(3)) end,
    function(r) return string.format("t[%d]:speed(%d)", r(3), r(11) - 1) end,
    function(r) return string.format("tracer(%d)", r(4) - 1) end,
    function(r) return "update()" end,
    function(r) return string.format("if %d == 1 then setworldcoordinates(-%d, -%d, %d, %d) end", r(10), r(300), r(300), r(300), r(300)) end,
    function(r) return string.format("if %d == 1 then graph(0, 0, %d, %d) end", r(12), r(50), r(50)) end,
    function(r) return string.format("if %d == 1 then t[#t + 1] = Turtle() end", r(15)) end,
}

local SEEDS, STEPS = 60, 80

for seed = 1, SEEDS do
    math.randomseed(seed)
    local function r(n) return math.random(n) end
    -- t[1] is the default turtle, through its globals; t[2] and t[3] are
    -- turtles of their own, and the program may add more.
    local lines = { "local ids = {}",
                    "local t = { default_turtle(), Turtle(), Turtle() }" }
    for _ = 1, STEPS do
        lines[#lines + 1] = ACTIONS[r(#ACTIONS)](r)
    end
    local code = table.concat(lines, "\n")
    test("fuzz seed " .. seed, function()
        local ok, err = pcall(run, code)
        if not ok then error(tostring(err) .. "\n      program:\n" .. code, 0) end
    end)
end

print(string.format("%d passed, %d failed", passed, failures))
os.exit(failures == 0 and 0 or 1)
