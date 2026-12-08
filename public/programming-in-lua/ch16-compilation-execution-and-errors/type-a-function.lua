-- Programming in Lua, chapter 16: load
-- load compiles a string of Lua code into a function, at run time. Its
-- fourth argument is the environment the code sees: here only the math
-- functions, so a formula can say sin(x) but can't touch anything else.
-- A syntax error isn't raised: load returns nil and the message instead,
-- and pcall catches an error while the formula runs.
-- Type a formula in x and press Return.

local math_only = {}
for name, f in pairs(math) do math_only[name] = f end

local function draw(formula)
    clear()
    axes(1, 1)
    local chunk, err = load("return function(x) return " .. formula .. " end", "=formula", "t", math_only)
    if not chunk then
        print("does not compile: " .. err)
        return
    end
    local f = chunk()
    local ok, run_err = pcall(f, 0.5)
    if not ok then
        print("fails at x = 0.5: " .. run_err)
        return
    end
    plot(f, "crimson", 3)
end

graph(-6, -4, 6, 4, { x = -190, y = 150, width = 380, height = 330 })
textfield{
    label = "y =",
    value = "sin(x) * 2 + x / 3",
    x = -190, y = 190,
    width = 300,
    onsubmit = draw,
}
hideturtle()
draw("sin(x) * 2 + x / 3")
