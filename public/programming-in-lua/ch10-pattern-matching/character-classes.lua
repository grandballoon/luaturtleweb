-- Programming in Lua, chapter 10: character classes
-- In a pattern, %a matches any letter, %d a digit, %p punctuation, %s a
-- space, %u an upper-case letter and %w a letter or digit. A capital
-- letter flips the class: %A is anything but a letter.
-- One row per class: a dot under each character the class matches.

local text = "Hi! It's 3:45 pm."
local classes = { "%a", "%d", "%p", "%s", "%u", "%w", "%A" }
local colors = { "crimson", "darkorange", "goldenrod", "seagreen", "teal", "royalblue", "purple" }
local font = { "Courier", 16 }

local function column(i) return -120 + (i - 1) * 18 end

hideturtle()
for i = 1, #text do
    teleport(column(i), 150)
    write(text:sub(i, i), false, "center", font)
end
for row, class in ipairs(classes) do
    local y = 120 - (row - 1) * 36
    teleport(-190, y - 8)
    write(class, false, "left", font)
    for i = 1, #text do
        local c = text:sub(i, i)
        teleport(column(i), y)
        if c:match(class) then dot(12, colors[row]) else dot(4, "lightgray") end
    end
end
