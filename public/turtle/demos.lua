-- turtle/demos.lua
--
-- A short demo program for every entry in the command reference (the list
-- in index.html), keyed by the entry's call exactly as the list shows it.
-- The reference shows the selected entry's demo beside a miniature canvas
-- playing it (see command-preview.js).
--
-- A good demo is a few lines that make the command's effect visible: draw
-- something before and after it, or print() what a query returns (the
-- preview shows printed output under its canvas). Keep the drawing within
-- about 200 pixels of the start; the preview scales larger drawings down.
--
-- Pure data: edit freely. test/demos_test.lua checks that every entry has a
-- demo, that every demo belongs to an entry, and that every demo runs.

return {
    -- Movement
    ["forward(n)"]        = "forward(100)",
    ["back(n)"]           = "back(100)",
    ["left(degrees)"]     = "forward(80)\nleft(90)\nforward(80)",
    ["right(degrees)"]    = "forward(80)\nright(90)\nforward(80)",
    ["setpos(x, y)"]      = "setpos(80, 60)\nsetpos(80, -40)",
    ["setheading(angle)"] = "setheading(90)\nforward(60)\nsetheading(0)\nforward(60)",
    ["home()"]            = "forward(80)\nleft(90)\nforward(60)\nhome()",
    ["setx(x)"]           = "left(90)\nforward(60)\nsetx(100)",
    ["sety(y)"]           = "forward(80)\nsety(60)",
    ["teleport(x, y)"]    = "forward(80)\nteleport(0, 50)\nforward(80)",

    -- Pen
    ["penup()"]           = "forward(40)\npenup()\nforward(40)\npendown()\nforward(40)",
    ["pendown()"]         = "penup()\nforward(40)\npendown()\nforward(80)",
    ["pensize(n)"]        = "pensize(1)\nforward(60)\npensize(8)\nforward(60)",
    ["pencolor(r, g, b)"] = "pencolor(1, 0.5, 0)\nforward(60)\npencolor(0, 128, 255)\nforward(60)",
    ['pencolor("name")']  = 'pencolor("red")\nforward(60)\nleft(90)\npencolor("blue")\nforward(60)',
    ['color("red")']      = 'color("red")\nbegin_fill()\ncircle(40)\nend_fill()',
    ['color("red", "blue")'] = 'pensize(4)\ncolor("red", "gold")\nbegin_fill()\ncircle(40)\nend_fill()',

    -- Shapes
    ["circle(radius)"]         = "circle(50)",
    ["circle(radius, extent)"] = "circle(50, 180)",
    ["line(x1, y1, x2, y2)"] = 'line(-80, -40, 80, 40)\nline(-80, 40, 80, -40)\nforward(50)',
    ["line(p, q)"]        = 'local p, q = vec(-80, 0), vec(80, 60)\nline(p, q)\nline({-80, -40}, q)',

    -- Fill
    ["begin_fill()"]       = 'fillcolor("gold")\nbegin_fill()\nfor i = 1, 3 do\n    forward(80)\n    left(120)\nend\nend_fill()',
    ["end_fill()"]         = 'fillcolor("skyblue")\nbegin_fill()\nfor i = 1, 4 do\n    forward(60)\n    left(90)\nend\nend_fill()',
    ["filling()"]          = 'begin_fill()\nprint(filling())\ncircle(40)\nend_fill()\nprint(filling())',
    ["fillcolor(r, g, b)"] = "fillcolor(0, 0.6, 1)\nbegin_fill()\ncircle(40)\nend_fill()",
    ["dot(size)"]          = "dot(30)\nforward(60)\ndot(15)",
    ['dot(size, "red")']   = 'dot(30, "red")\nforward(60)\ndot(20, "gold")',

    -- Text
    ["write(text)"]        = 'forward(40)\nwrite("Hello!")',
    ["write(text, move, align, font)"] = 'write("Hello", false, "center", {"Arial", 28})',

    -- Canvas
    ["bgcolor(r, g, b)"]   = 'bgcolor(0.1, 0.1, 0.2)\npencolor("white")\ncircle(40)',
    ['bgcolor("name")']    = 'bgcolor("navy")\npencolor("gold")\ncircle(40)',
    ["screen_width()"]     = "print(screen_width())",
    ["screen_height()"]    = "print(screen_height())",
    ["clear()"]            = "circle(40)\nclear()\nforward(60)",
    ["reset()"]            = "forward(80)\nleft(90)\nforward(60)\nreset()",
    ["undo()"]             = "forward(80)\nleft(90)\nforward(60)\nundo()\nundo()",
    ["setundobuffer(n)"]   = "setundobuffer(1)\nforward(80)\nleft(90)\nforward(60)\nundo()\nundo()",
    ["speed(n)"]           = "speed(1)\nforward(40)\nspeed(10)\nforward(60)\nspeed(0)\ncircle(30)",

    -- Graphing
    ["graph(left, bottom, right, top)"] = "graph(-5, -5, 5, 5)\naxes()\nsetpos(3, 4)",
    ['graph(left, bottom, right, top, "stretch")'] = 'graph(0, 0, 10, 100, "stretch")\naxes(1, 10)\nsetpos(10, 100)',
    ["graph(left, bottom, right, top, box)"] = 'local g = graph(-3, -1, 3, 9, {x = -220, y = 120, width = 200, height = 200})\naxes()\nplot(function(x) return x * x end, "royalblue")\npenup()\nsetpos(80, -40)\npendown()\ncircle(40)',
    ["setworldcoordinates(left, bottom, right, top)"] = "setworldcoordinates(-10, -10, 10, 10)\nfor i = 1, 4 do\n    forward(8)\n    left(90)\nend",
    ["axes()"]             = "graph(-5, -5, 5, 5)\naxes()\nhideturtle()",
    ["axes(xstep, ystep, xname, yname)"] = 'graph(0, 0, 8, 40, "stretch")\naxes(1, 5, "seconds", "meters")\nhideturtle()',
    ["plot(f, color)"]     = 'graph(-3, -1, 3, 9)\naxes()\nhideturtle()\nplot(function(x) return x * x end, "royalblue")',
    ["mark(x, y, color, label)"] = 'graph(-1, -1, 5, 5)\naxes()\nhideturtle()\nmark(2, 3, "crimson", "(2, 3)")',
    ["g:plot(f, color)"] = 'local left = graph(-4, -2, 4, 2, {x = -220, y = 100, width = 200, height = 200})\nlocal right = graph(-4, -2, 4, 2, {x = 20, y = 100, width = 200, height = 200})\nleft:axes()\nright:axes()\nleft:plot(math.sin, "royalblue")\nright:plot(math.cos, "crimson")\nhideturtle()',
    ["g:tocanvas(x, y)"] = 'local g = graph(-5, -5, 5, 5, {x = -220, y = 100, width = 200, height = 200})\naxes()\nmark(3, 4, "crimson")\nsetpos(g:tocanvas(3, 4))',
    ["g:tograph(x, y)"] = "local g = graph(-5, -5, 5, 5, {x = -220, y = 100, width = 200, height = 200})\naxes()\nsetpos(-150, 50)\nprint(g:tograph(position()))",

    -- Interaction (a recording can't be clicked, so these show the setup)
    ["onclick(f)"]         = 'onclick(function(x, y) setpos(x, y) end)\npenup()\nsety(-40)\nwrite("Click the canvas: the turtle goes there", false, "center")\nhome()\npendown()',
    ["ondrag(f)"]          = 'ondrag(function(x, y) setpos(x, y) end)\npenup()\nsety(-40)\nwrite("Drag across the canvas to draw", false, "center")\nhome()\npendown()',
    ["onrelease(f)"]       = 'onrelease(function(x, y) dot(10) end)\npenup()\nsety(-40)\nwrite("Click and let go to leave a dot", false, "center")\nhome()\npendown()',
    ["onkeypress(f, key)"] = 'onkeypress(function() forward(10) end, "up")\nonkeypress(function() left(15) end, "left")\npenup()\nsety(-40)\nwrite("Steer with the up and left keys", false, "center")\nhome()\npendown()',
    ["onkeyrelease(f, key)"] = 'onkeyrelease(function() stamp() end, "space")\npenup()\nsety(-40)\nwrite("Let go of space to stamp", false, "center")\nhome()\npendown()',
    ["done()"] = "onclick(function(x, y) setpos(x, y) end)\nforward(60)\ndone()",
    ["slider(options)"]    = 'local s = slider({label = "size", min = 10, max = 100, value = 50, x = -100, y = 160})\ncircle(s.value)',
    ["button(options)"]    = 'button({label = "Draw a circle", x = -55, y = 140, onclick = function() circle(40) end})\ncircle(40)',
    ["toggle(options)"]    = 'local fill = toggle({label = "fill", value = true, x = -40, y = 150})\nif fill.value then begin_fill() end\ncircle(50)\nif fill.value then end_fill() end',
    ["radio(options)"]     = 'local r = radio({label = "color", options = {"red", "green", "blue"}, value = "green", x = -170, y = 100})\npencolor(r.value)\npensize(4)\ncircle(50)',
    ["textfield(options)"] = 'local f = textfield({label = "name", value = "Ada", x = -100, y = 110})\nhideturtle()\nwrite("Hello, " .. f.value, false, "center", {"Arial", 20})',
    ["control.value"] = 'local s = slider({label = "size", min = 10, max = 100, value = 50, x = -100, y = 160})\ns.value = 80\ncircle(s.value)',
    ["control:remove()"] = 'local b = button({label = "Gone soon", x = -45, y = 140})\ncircle(40)\nb:remove()',

    -- Turtle
    ["hideturtle()"]       = "circle(40)\nhideturtle()",
    ["showturtle()"]       = "hideturtle()\ncircle(40)\nshowturtle()",
    ["stamp()"]            = "for i = 1, 3 do\n    stamp()\n    forward(40)\nend",
    ["clearstamp(id)"]     = "local id = stamp()\nforward(40)\nstamp()\nforward(40)\nclearstamp(id)",
    ["clearstamps(n)"]     = "for i = 1, 4 do\n    stamp()\n    forward(30)\nend\nclearstamps(2)",
    ["Turtle()"]           = 'local t = Turtle()\nt:pencolor("red")\nt:left(90)\nt:forward(60)\nforward(60)',

    -- State queries
    ["position()"]         = "forward(50)\nprint(position())",
    ["xcor() / ycor()"]    = "setpos(40, 30)\nprint(xcor(), ycor())",
    ["heading()"]          = "left(45)\nforward(40)\nprint(heading())",
    ["isdown()"]           = "print(isdown())\npenup()\nprint(isdown())",
    ["isvisible()"]        = "print(isvisible())\nhideturtle()\nprint(isvisible())",
    ["distance(x, y)"]     = "forward(60)\nprint(distance(0, 0))",
    ["towards(x, y)"]      = "local angle = towards(60, 60)\nprint(angle)\nsetheading(angle)\nforward(80)",

    -- Vectors
    ["vec(x, y)"]         = 'local v = vec(120, 60)\nline({0, 0}, v)\nprint(v)',
    ["vec(x, y, z)"]      = 'local v = vec(1, 2, 3)\nprint(v, #v)',
    ["v + w, v - w, k * v, v / k"] = 'local v, w = vec(100, 0), vec(0, 60)\npencolor("royalblue")\nline({0, 0}, v)\nline(v, v + w)\npencolor("crimson")\nline({0, 0}, v + w)\nprint(v + w, 2 * v, v / 4, -w)',
    ["v.x, v.y, v.z"]     = 'local v = vec(3, 4, 5)\nprint(v.x, v.y, v.z)\nprint(v[1], v[2], v[3])',
    ["v:dot(w)"]          = 'print(vec(1, 2):dot(vec(3, 4)))\nprint(vec(1, 0):dot(vec(0, 1)))',
    ["v:cross(w)"]        = 'local v, w = vec(120, 0), vec(40, 80)\nfillcolor("lightblue")\nbegin_fill()\nsetpos(v)\nsetpos(v + w)\nsetpos(w)\nhome()\nend_fill()\nprint(v:cross(w))\nprint(vec(1, 0, 0):cross(vec(0, 1, 0)))',
    ["v:length()"]        = 'local v = vec(90, 120)\nline({0, 0}, v)\nprint(v:length())',
    ["v:unit()"]          = 'local v = vec(90, 120)\nline({0, 0}, v)\npensize(4)\npencolor("crimson")\nline({0, 0}, 50 * v:unit())\nprint(v:unit())',
    ["v:perp()"]          = 'local v = vec(120, 40)\nline({0, 0}, v)\npencolor("crimson")\nline({0, 0}, v:perp())\nprint(v:perp())',
    ["v:rotate(angle)"]   = 'local v = vec(120, 0)\nfor _ = 1, 6 do\n    line({0, 0}, v)\n    v = v:rotate(30)\nend',
    ["v:rotate(angle, toward)"] = 'local H, U = vec(1, 0, 0), vec(0, 0, 1)\nprint(H:rotate(90, U))\nprint(H:rotate(45, U))',

    -- Trigonometry
    ["sin(degrees)"]      = 'teleport(-90, 0)\nfor angle = 0, 360, 10 do\n    setpos(angle / 2 - 90, 80 * sin(angle))\nend\nprint(sin(30), sin(90), sin(180))',
    ["cos(degrees)"]      = 'teleport(-90, 80)\nfor angle = 0, 360, 10 do\n    setpos(angle / 2 - 90, 80 * cos(angle))\nend\nprint(cos(0), cos(60), cos(90))',

    -- Matrices
    ["mat(i, j)"]         = 'local M = mat(vec(1, 0.5), vec(-0.5, 1))\npencolor("lightgray")\nfor k = -4, 4 do\n    line(M * vec(30 * k, -120), M * vec(30 * k, 120))\n    line(M * vec(-120, 30 * k), M * vec(120, 30 * k))\nend\npensize(3)\npencolor("seagreen")\nline({0, 0}, 60 * M[1])\npencolor("crimson")\nline({0, 0}, 60 * M[2])\nprint(M)',
    ["mat(i, j, k)"]      = 'local M = mat(vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 2))\nprint(M)\nprint(M * vec(1, 1, 1))',
    ["M * v"]             = 'local M = mat(vec(1, 1), vec(-1, 1))\nlocal v = vec(60, 30)\npencolor("gray")\nline({0, 0}, v)\npencolor("royalblue")\nline({0, 0}, v.x * M[1])\nline(v.x * M[1], v.x * M[1] + v.y * M[2])\npensize(3)\npencolor("crimson")\nline({0, 0}, M * v)\nprint(M * v)',
    ["M * N"]             = 'local turn = mat(vec(0, 1), vec(-1, 0))\nlocal shear = mat(vec(1, 0), vec(1, 1))\nlocal v = vec(80, 40)\nline({0, 0}, v)\npencolor("royalblue")\nline({0, 0}, shear * v)\npencolor("crimson")\nline({0, 0}, (turn * shear) * v)\nprint(turn * shear)',
    ["M[1], M[2]"]        = 'local M = mat(vec(2, 1), vec(-1, 1))\npensize(3)\npencolor("seagreen")\nline({0, 0}, 50 * M[1])\npencolor("crimson")\nline({0, 0}, 50 * M[2])\nprint(M[1], M[2])',
    ["M ^ n"]             = 'local M = mat(vec(0.9, 0.3), vec(-0.3, 0.9))\nlocal v = vec(150, 0)\nfor n = 0, 12 do\n    line({0, 0}, M ^ n * v)\nend\nprint(M ^ 4 * M ^ -4)',
    ["M:det()"]           = 'local M = mat(vec(3, 0), vec(1, 2))\nfillcolor("lightblue")\nbegin_fill()\nsetpos(40 * M[1])\nsetpos(40 * (M[1] + M[2]))\nsetpos(40 * M[2])\nhome()\nend_fill()\nprint(M:det())',
    ["M:inverse()"]       = 'local M = mat(vec(1, 1), vec(-1, 1))\nlocal v = vec(80, 20)\nprint(M:inverse())\nprint(M:inverse() * (M * v))',
    ["M:transpose()"]     = 'local M = mat(vec(1, 2), vec(3, 4))\nprint(M)\nprint(M:transpose())',
    ["M:trace()"]         = 'local M = mat(vec(3, 1), vec(1, 3))\nprint(M:trace())',
    ["M:rank()"]          = 'print(mat(vec(1, 2), vec(3, 4)):rank())\nprint(mat(vec(1, 2), vec(2, 4)):rank())\nprint(mat(vec(0, 0), vec(0, 0)):rank())',
}
