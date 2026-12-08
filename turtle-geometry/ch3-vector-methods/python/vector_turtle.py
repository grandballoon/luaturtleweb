# Turtle Geometry, 3.3: a planar turtle built from vectors.
# Its state is a position vector P and a unit heading vector H. FORWARD
# adds DISTANCE * H to P; LEFT rotates H by the rotation formula
#   Rotate(v, A) = (cos A) v + (sin A) Perp(v).
# Python's turtle only serves as the graphics system: drawline is the
# book's DRAWLINE. Its own forward, left and so on go unused, so it is
# imported as a module rather than with *, and this turtle's procedures
# can take their names.
#
# Runs forever, like the book's REPEAT FOREVER; close the window to stop it.

import math
import turtle
from turtle import Vec2D


# The book's COS and SIN take degrees; Python's take radians.
def cos(angle):
    return math.cos(math.radians(angle))


def sin(angle):
    return math.sin(math.radians(angle))


# Subprocedures used in computing rotations (3.2.2). Vec2D adds and scales
# with + and *, the book's ADD and MULTIPLY. (It also has rotation built
# in, as v.rotate(angle).)
def perp(v):
    return Vec2D(-v[1], v[0])


def rotate(vector, angle):
    return cos(angle) * vector + sin(angle) * perp(vector)


# DRAWLINE, on Python's turtle.
def drawline(p, q):
    turtle.penup()
    turtle.goto(p)
    turtle.pendown()
    turtle.goto(q)


# Turtle state.
P = Vec2D(0, 0)
H = Vec2D(1, 0)
pen_is_down = True


# State-change operators.
def forward(distance):
    global P
    new_p = P + distance * H
    if pen_is_down:
        drawline(P, new_p)
    P = new_p


def back(distance):
    forward(-distance)


def left(angle):
    global H
    H = rotate(H, angle)


def right(angle):
    left(-angle)


# Exercise 1: the pen.
def penup():
    global pen_is_down
    pen_is_down = False


def pendown():
    global pen_is_down
    pen_is_down = True


# Exercise 3: reading the state back. HEADING is H's angle from the x axis.
def xcor():
    return P[0]


def ycor():
    return P[1]


def heading():
    # (+ 360 first, so a rounding error just below 0 reads 0, not 360.)
    return (math.degrees(math.atan2(H[1], H[0])) + 360) % 360


# A POLY drawn by the vector turtle: a five-pointed star, centered by
# starting from a vertex 131 steps from the middle.
def poly(side, angle):
    while True:  # REPEAT FOREVER
        forward(side)
        left(angle)


turtle.setup(900, 640)
turtle.hideturtle()
turtle.pensize(2)
penup()
left(18)
back(131)
right(18)
pendown()
print("vector turtle at", xcor(), ycor(), "heading", heading())
try:
    poly(250, 144)
except turtle.Terminator:
    pass  # the window was closed, which ends the drawing
