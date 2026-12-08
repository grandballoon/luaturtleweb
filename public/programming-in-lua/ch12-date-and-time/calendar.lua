-- Programming in Lua, chapter 12: os.time and os.date
-- os.time turns a date table into a number of seconds; os.date turns the
-- seconds back into a table, filling in the weekday (wday, 1 is Sunday).
-- os.time also normalizes: day 0 of next month is the last day of this one.
-- This month's calendar, with today circled.

local today = os.date("*t")
local first = os.date("*t", os.time({ year = today.year, month = today.month, day = 1 }))
local last = os.date("*t", os.time({ year = today.year, month = today.month + 1, day = 0 }))

local function cell(column, row)
    return -150 + column * 50, 100 - row * 42
end

hideturtle()
teleport(0, 170)
write(os.date("%B %Y"), false, "center", { "Arial", 20 })
for column, name in ipairs({ "Su", "Mo", "Tu", "We", "Th", "Fr", "Sa" }) do
    local x, y = cell(column - 1, 0)
    teleport(x, y + 30)
    write(name, false, "center", { "Arial", 12 })
end

local column, row = first.wday - 1, 0
for day = 1, last.day do
    local x, y = cell(column, row)
    if day == today.day then
        teleport(x, y + 7)
        dot(32, "gold")
    end
    teleport(x, y)
    write(day, false, "center", { "Arial", 14 })
    column = column + 1
    if column == 7 then column, row = 0, row + 1 end
end
print(last.day .. " days; the 1st is a " .. os.date("%A", os.time(first)))
