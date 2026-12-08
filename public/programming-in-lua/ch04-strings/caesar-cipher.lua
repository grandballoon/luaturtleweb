-- Programming in Lua, chapter 4: string.byte and string.char
-- Every character has a numeric code: string.byte("A") is 65.
-- string.char turns codes back into characters. Shifting each letter's code
-- by 3 (and wrapping from Z back to A with %) is the Caesar cipher.

local function shift(text, k)
    local out = ""
    for i = 1, #text do
        local code = text:byte(i)
        if code >= 65 and code <= 90 then          -- "A" to "Z"
            code = (code - 65 + k) % 26 + 65
        end
        out = out .. string.char(code)
    end
    return out
end

local message = "MEET ME AT THE TURTLE"
local secret = shift(message, 3)

hideturtle()
teleport(0, 60)
write(message, false, "center", { "Courier", 22 })
teleport(0, 0)
write(secret, false, "center", { "Courier", 22 })
teleport(0, -60)
write(shift(secret, -3), false, "center", { "Courier", 22 })
