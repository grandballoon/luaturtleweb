-- turtle/frames.lua
--
-- Incremental frames: what changed on the canvas since the last frame, so
-- the web worker sends each segment once instead of the whole drawing every
-- frame (spec-incremental-frames.md). A pure function over values; the
-- caller (turtle_web.lua) keeps the state between frames.
--
-- The screen's segment log only grows, and a frame's segments are the
-- log's entries that pass three filters (screen:visible_segments()): clears,
-- cleared stamps and undo. So while nothing changes what those filters hide
-- among the entries already sent, a frame is the new entries that pass
-- them, and the renderer appends it to what it has. Anything else is a
-- reset: the frame is the whole visible list, and replaces what it has.
--
-- A frame is a reset when
--   - it is the first, or the log or the plane (the view the host projects
--     through) is a different table than last time;
--   - the cleared-stamp set is a different table (undo restores a copy) or
--     a different size (clearstamp adds to it);
--   - a turtle's hidden-index set (undo) is a different table (clear and
--     reset replace it) or a different size, or a new turtle starts with a
--     non-empty one;
--   - a new entry is a clear, which hides that turtle's earlier entries.
--
-- Sizes rather than contents are compared because the sets only grow until
-- they are replaced. take() reads the screen and never changes it.
--
-- Pure Lua with no platform code; runs on Lua 5.4 and LuaJIT alike.

local Frames = {}

local function size(set)
    local n = 0
    for _ in pairs(set) do n = n + 1 end
    return n
end

-- What the filters depend on, as last seen.
local function observe(screen, plane)
    local hidden = {}
    for i, core in ipairs(screen.turtles) do
        local set = core._hidden_indices or {}
        hidden[i] = { set = set, size = size(set) }
    end
    return {
        log         = screen.segments,
        n           = #screen.segments,
        plane       = plane,
        stamps      = screen._cleared_stamps,
        stamps_size = size(screen._cleared_stamps),
        hidden      = hidden,
    }
end

local function filters_changed(prev, now)
    if prev.log ~= now.log or prev.plane ~= now.plane or now.n < prev.n then return true end
    if prev.stamps ~= now.stamps or prev.stamps_size ~= now.stamps_size then return true end
    for i, h in ipairs(now.hidden) do
        local before = prev.hidden[i]
        if before then
            if before.set ~= h.set or before.size ~= h.size then return true end
        elseif h.size > 0 then
            return true
        end
    end
    return false
end

local function hidden(screen, seg)
    if seg.type == "stamp" and screen._cleared_stamps[seg.id] then return true end
    for _, core in ipairs(screen.turtles) do
        if core._hidden_indices and core._hidden_indices[seg._log_index] then return true end
    end
    return false
end

-- The frame since state prev (nil before the first), on screen with the
-- host's plane: returns reset, the segments (in world units, the log's own
-- entries), and the state to pass next time.
function Frames.take(prev, screen, plane)
    local now = observe(screen, plane)
    if prev == nil or filters_changed(prev, now) then
        return true, screen:visible_segments(), now
    end
    local added = {}
    for i = prev.n + 1, now.n do
        local seg = screen.segments[i]
        if seg.type == "clear" then return true, screen:visible_segments(), now end
        if not hidden(screen, seg) then added[#added + 1] = seg end
    end
    return false, added, now
end

return Frames
