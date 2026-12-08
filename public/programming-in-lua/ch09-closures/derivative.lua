-- Programming in Lua, chapter 9: functions that make functions
-- derivative(f) returns a new function, an approximation of f's slope at
-- each x. The returned function still reaches f and delta, the arguments
-- of the call that made it. Functions are values: they can be passed in,
-- returned and stored like numbers.

local function derivative(f, delta)
    delta = delta or 1e-4
    return function(x)
        return (f(x + delta) - f(x)) / delta
    end
end

local function cubic(x) return x ^ 3 / 6 - x end

graph(-4, -4, 4, 4, "stretch")
axes(1, 1)
hideturtle()
plot(cubic, "royalblue", 3)                           -- f
plot(derivative(cubic), "crimson", 3)                 -- its slope, x^2 / 2 - 1
plot(derivative(derivative(cubic)), "seagreen", 3)    -- the slope's slope, x

-- Where f is flat, its slope crosses zero.
mark(math.sqrt(2), 0, "crimson", "slope 0")

local slope = derivative(math.sin)
print(string.format("cos(1) = %.6f, derivative(math.sin)(1) = %.6f", math.cos(1), slope(1)))
