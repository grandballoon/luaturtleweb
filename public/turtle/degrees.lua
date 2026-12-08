-- turtle/degrees.lua
--
-- Sine and cosine of angles in degrees, the unit every turtle command
-- turns in; math.sin and math.cos take radians. At multiples of 30 degrees
-- they return the exact values (sin(180) is 0, sin(30) is 0.5) rather than
-- the near misses floating point gives (1.2e-16, 0.49999999999999994), so
-- a learner who prints them sees what the unit circle says.
--
-- Pure Lua with no platform code, so it runs under plain `lua` for tests.

local M = {}

-- sin at the multiples of 30 degrees in [0, 360).
local EXACT = {
    [0] = 0, [30] = 0.5, [90] = 1, [150] = 0.5,
    [180] = 0, [210] = -0.5, [270] = -1, [330] = -0.5,
}

function M.sin(degrees)
    local exact = EXACT[degrees % 360]
    if exact then return exact end
    return math.sin(math.rad(degrees))
end

function M.cos(degrees)
    return M.sin(degrees + 90)
end

return M
