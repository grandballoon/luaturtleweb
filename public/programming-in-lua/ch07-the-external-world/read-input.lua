-- Programming in Lua, chapter 7: reading input
-- The book reads a line from the keyboard with io.read. On the web there is
-- no console to read from, so a text field stands in for it: type a number
-- of sides and press Return, and the onsubmit function gets the line you typed.
-- Whatever comes in is a string; tonumber turns it into a number, or nil.

local function polygon(n)
    clear()
    teleport(-50, -100)
    for _ = 1, n do
        forward(400 / n)
        left(360 / n)
    end
end

textfield{
    label = "sides",
    value = "5",
    x = -100, y = 170,
    onsubmit = function(line)
        local n = tonumber(line)
        if n and n >= 3 and n <= 50 then
            polygon(math.floor(n))
        else
            print("not a number from 3 to 50: " .. line)
        end
    end,
}

speed(0)
polygon(5)
hideturtle()
