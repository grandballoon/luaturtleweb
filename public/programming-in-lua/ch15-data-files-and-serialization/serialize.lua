-- Programming in Lua, chapter 15: serialization
-- serialize writes a value as Lua code that rebuilds it: numbers as they
-- are, strings with %q (quoted, with any special characters escaped), and
-- tables as constructors, nested tables indented one more level. A table's
-- list part needs no keys; other keys are names, or [key] when they aren't.
-- The flower below is drawn from the copy load reads back, not the original.

local function serialize(value, indent)
    indent = indent or ""
    if type(value) == "number" or type(value) == "boolean" then
        return tostring(value)
    elseif type(value) == "string" then
        return string.format("%q", value)
    elseif type(value) == "table" then
        local inner = indent .. "  "
        local lines = { "{" }
        for _, v in ipairs(value) do
            lines[#lines + 1] = inner .. serialize(v, inner) .. ","
        end
        for k, v in pairs(value) do
            if not (math.type(k) == "integer" and k >= 1 and k <= #value) then
                local key = type(k) == "string" and k:match("^[%a_][%w_]*$") and k
                    or "[" .. serialize(k) .. "]"
                lines[#lines + 1] = inner .. key .. " = " .. serialize(v, inner) .. ","
            end
        end
        lines[#lines + 1] = indent .. "}"
        return table.concat(lines, "\n")
    end
    error("cannot serialize a " .. type(value))
end

local flower = {
    name = "daisy \"Lua\"",
    petals = 12,
    size = 300,
    colors = { "gold", "darkorange" },
    center = { x = 0, y = 20, color = "saddlebrown" },
}

local text = serialize(flower)
print(text)
local copy = load("return " .. text)()

speed(0)
hideturtle()
for i = 1, copy.petals do
    teleport(copy.center.x, copy.center.y)
    setheading(i * 360 / copy.petals)
    fillcolor(copy.colors[i % 2 + 1])
    pencolor(copy.colors[i % 2 + 1])
    begin_fill()
    circle(copy.size / 2, 60)
    left(120)
    circle(copy.size / 2, 60)
    end_fill()
end
teleport(copy.center.x, copy.center.y)
dot(40, copy.center.color)
teleport(0, -190)
pencolor("black")
write(copy.name, false, "center", { "Arial", 16 })
