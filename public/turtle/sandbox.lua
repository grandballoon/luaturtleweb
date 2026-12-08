-- turtle/sandbox.lua
--
-- The Lua standard library a learner's program sees: everything a program
-- needs to learn the language (metatables, coroutines, load, the raw
-- functions, error handling), and nothing that reaches past the program.
-- Host.env() adds the turtle commands on top.
--
-- What is left out, and why:
--   io, require, dofile, loadfile    there are no files to read
--   debug                            it reaches into the host's own stack
--   string.dump, binary chunks       bytecode is unchecked; load is text only
--   os, except time and date         no environment, processes or files
--   collectgarbage's tuning options  the VM outlives the program
--
-- Boundaries kept, so one run can never change the host or the next run:
--   * string, table, math, os and utf8 are copies, so a program can add to
--     or replace their functions freely.
--   * getmetatable shows only metatables the program set itself (and the
--     environment's own); the host's (vectors, matrices, strings, turtles)
--     read as LOCKED, and setmetatable refuses to replace them, as Lua does
--     for a metatable with a __metatable field.
--   * load gives a chunk the program's environment unless told otherwise.
--   * os.time() and os.date() read the moment the run began (opts.now),
--     not a clock that moves, so a run can be repeated exactly from its
--     seed and start time. os.clock is left out for the same reason. Only
--     memory is beyond the program's control: collectgarbage("count"), and
--     when weak entries and finalizers go.
--   * coroutine is a layer over the real one: a desktop host runs the
--     whole program in a coroutine and yields it after each frame, so a
--     program's own yields are tagged, and resume passes any other yield
--     (the host's) on up before resuming the program's coroutine again.
--   * pcall, xpcall and resume re-raise an error the host calls fatal
--     (Stop, the infinite-loop guard), so a program can't swallow one.
--
-- Pure Lua, so it runs under plain `lua` and LuaJIT alike; functions a Lua
-- lacks (utf8 and coroutine.close on LuaJIT) are left out there.

local M = {}

-- What getmetatable returns for a metatable the program didn't set.
M.LOCKED = "locked by Lua Turtle"

local function copy(t)
    local c = {}
    for k, v in pairs(t) do c[k] = v end
    return c
end


local pack = table.pack or function(...) return { n = select("#", ...), ... } end
local unpack_list = table.unpack or unpack

-- A coroutine table for programs. `fatal(err)` says whether an error must
-- not be caught; `on_create(co)` sees each new coroutine (the web uses it
-- to give the coroutine the instruction hook its main thread has).
function M.coroutine(fatal, on_create)
    local raw = coroutine
    local ours = setmetatable({}, { __mode = "k" })   -- the program's coroutines
    local TAG = {}                                    -- marks a program's own yield

    local lib = {}

    function lib.create(f)
        if type(f) ~= "function" then
            error("bad argument #1 to 'create' (function expected, got " .. type(f) .. ")", 2)
        end
        local co = raw.create(f)
        ours[co] = true
        if on_create then on_create(co) end
        return co
    end

    function lib.isyieldable()
        return ours[raw.running()] == true
    end

    function lib.running()
        local co = raw.running()
        return co, not ours[co]
    end

    lib.status = raw.status

    function lib.yield(...)
        if not ours[raw.running()] then
            error("attempt to yield from outside a coroutine", 2)
        end
        return raw.yield(TAG, ...)
    end

    -- Resumes co until it yields for itself, returns or fails; a yield
    -- that isn't tagged is the host's, so it goes on up and its answer
    -- comes back down.
    function lib.resume(co, ...)
        if not ours[co] then
            error("bad argument #1 to 'resume' (coroutine expected)", 2)
        end
        local r = pack(raw.resume(co, ...))
        while true do
            if not r[1] then
                if fatal(r[2]) then error(r[2], 0) end
                return false, r[2]
            end
            if raw.status(co) == "dead" then return unpack_list(r, 1, r.n) end
            if r[2] == TAG then return true, unpack_list(r, 3, r.n) end
            r = pack(raw.resume(co, raw.yield(unpack_list(r, 2, r.n))))
        end
    end

    function lib.wrap(f)
        local co = lib.create(f)
        return function(...)
            local r = pack(lib.resume(co, ...))
            if not r[1] then error(r[2], 0) end
            return unpack_list(r, 2, r.n)
        end
    end

    if raw.close then
        function lib.close(co)
            if not ours[co] then
                error("bad argument #1 to 'close' (coroutine expected)", 2)
            end
            return raw.close(co)
        end
    end

    return lib
end

-- os for programs: its time and dates, with now standing still at `now`.
-- Given a date table, os.time converts it as usual, and os.date formats
-- any time it is given.
function M.os(now)
    return {
        time = function(date)
            if date == nil then return now end
            return os.time(date)
        end,
        date = function(format, time)
            return os.date(format, time == nil and now or time)
        end,
        difftime = os.difftime,
    }
end

-- The standard library for one run, given its environment (so _G and load
-- can refer to it; its metatable, if it has one, counts as the program's
-- own, so a program can set its own on _G) and the host's options:
--   math      the math table to use (the host's, with its own random)
--   print     the print to use
--   now       the time os.time() and os.date() report, in seconds
--   fatal     function(err) → true for errors a program may not catch
--   on_coroutine  function(co), called for each coroutine a program makes
function M.stdlib(env, opts)
    local fatal = opts.fatal or function() return false end
    local made = setmetatable({}, { __mode = "k" })   -- metatables the program set
    if getmetatable(env) then made[getmetatable(env)] = true end

    local string_lib = copy(string)
    string_lib.dump = nil

    local function sandbox_getmetatable(v)
        local mt = getmetatable(v)
        if mt == nil or made[mt] then return mt end
        return M.LOCKED
    end

    local function sandbox_setmetatable(t, mt)
        if type(t) ~= "table" then
            error("bad argument #1 to 'setmetatable' (table expected, got " .. type(t) .. ")", 2)
        end
        if mt ~= nil and type(mt) ~= "table" then
            error("bad argument #2 to 'setmetatable' (nil or table expected)", 2)
        end
        local current = getmetatable(t)
        if current ~= nil and not made[current] then
            error("cannot change a protected metatable", 2)
        end
        if mt ~= nil then made[mt] = true end
        return setmetatable(t, mt)
    end

    -- Text chunks only, in the program's environment unless given another.
    local function sandbox_load(chunk, name, _, chunk_env)
        if chunk_env == nil then chunk_env = env end
        return load(chunk, name, "t", chunk_env)
    end

    local function rethrow(ok, ...)
        if not ok and fatal((...)) then error((...), 0) end
        return ok, ...
    end

    local function sandbox_pcall(f, ...)
        return rethrow(pcall(f, ...))
    end

    local function sandbox_xpcall(f, handler, ...)
        local caught
        local function guard(e)
            if fatal(e) then caught = e; return e end
            return handler(e)
        end
        local results = pack(xpcall(f, guard, ...))
        if caught ~= nil then error(caught, 0) end
        return unpack_list(results, 1, results.n)
    end

    local KEEP = { collect = true, count = true, step = true, isrunning = true }
    local function sandbox_collectgarbage(option, ...)
        option = option or "collect"
        if not KEEP[option] then
            error("collectgarbage(\"" .. tostring(option) .. "\") is not available here;"
                .. " collect, count, step and isrunning are", 2)
        end
        return collectgarbage(option, ...)
    end

    local lib = {
        _G = env,
        _VERSION = _VERSION,
        assert = assert,
        collectgarbage = sandbox_collectgarbage,
        coroutine = M.coroutine(fatal, opts.on_coroutine),
        error = error,
        getmetatable = sandbox_getmetatable,
        ipairs = ipairs,
        load = sandbox_load,
        math = opts.math,
        next = next,
        os = M.os(opts.now or os.time()),
        pairs = pairs,
        pcall = sandbox_pcall,
        print = opts.print,
        rawequal = rawequal,
        rawget = rawget,
        rawlen = rawlen,
        rawset = rawset,
        select = select,
        setmetatable = sandbox_setmetatable,
        string = string_lib,
        table = copy(table),
        tonumber = tonumber,
        tostring = tostring,
        type = type,
        unpack = unpack,   -- LuaJIT's global; Lua 5.4 has only table.unpack
        xpcall = sandbox_xpcall,
    }
    if utf8 then lib.utf8 = copy(utf8) end
    return lib
end

return M
