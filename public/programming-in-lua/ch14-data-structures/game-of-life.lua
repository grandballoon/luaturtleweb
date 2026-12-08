-- Programming in Lua, chapter 14: matrices
-- A matrix is a table of rows, each row a table: grid[row][column].
-- Each generation is a new matrix built from the old one, so every cell
-- is decided from the same old neighbors.
-- Four generations of the Game of Life, left to right: a glider moves.

local N = 10

local function new_grid()
    local grid = {}
    for row = 1, N do
        grid[row] = {}
        for column = 1, N do grid[row][column] = false end
    end
    return grid
end

local function neighbors(grid, row, column)
    local count = 0
    for dr = -1, 1 do
        for dc = -1, 1 do
            local r = grid[row + dr]   -- nil above the top row and below the bottom
            if (dr ~= 0 or dc ~= 0) and r and r[column + dc] then count = count + 1 end
        end
    end
    return count
end

local function step(grid)
    local next_grid = new_grid()
    for row = 1, N do
        for column = 1, N do
            local n = neighbors(grid, row, column)
            next_grid[row][column] = n == 3 or (n == 2 and grid[row][column])
        end
    end
    return next_grid
end

local grid = new_grid()
grid[2][3], grid[3][4], grid[4][2], grid[4][3], grid[4][4] = true, true, true, true, true

tracer(0)
for generation = 0, 3 do
    local left_edge = -195 + generation * 100
    for row = 1, N do
        for column = 1, N do
            teleport(left_edge + column * 9, 50 - row * 9)
            dot(grid[row][column] and 8 or 3, grid[row][column] and "seagreen" or "lightgray")
        end
    end
    grid = step(grid)
end
update()
hideturtle()
