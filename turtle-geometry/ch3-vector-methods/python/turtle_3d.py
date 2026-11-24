# Turtle Geometry, 3.4 and 3.5: a three-dimensional turtle.
# Position P and three perpendicular unit vectors: H (heading), L (left)
# and U (up). YAW, PITCH and ROLL each rotate two of them in their plane,
# using the other as Perp. FORWARD projects the new position onto the
# display with perspective, seen by an eye at e looking along ez, with ey
# up and ex to the right. drawline is the book's DRAWLINE, on Python's
# turtle, which is imported as a module so this turtle can take the names
# forward, penup and so on.

import math
import turtle
from turtle import Vec2D


# Vec2D is two-dimensional only, so here is its three-dimensional twin,
# with the same operators: v + w, v - w, -v, k * v, v * k, and v * w for
# the dot product (3.5.2).
class Vec3(tuple):
    def __new__(cls, x, y, z):
        return tuple.__new__(cls, (x, y, z))

    def __add__(self, other):
        return Vec3(self[0] + other[0], self[1] + other[1], self[2] + other[2])

    def __sub__(self, other):
        return Vec3(self[0] - other[0], self[1] - other[1], self[2] - other[2])

    def __neg__(self):
        return Vec3(-self[0], -self[1], -self[2])

    def __mul__(self, other):
        if isinstance(other, Vec3):
            return self[0] * other[0] + self[1] * other[1] + self[2] * other[2]
        return Vec3(self[0] * other, self[1] * other, self[2] * other)

    def __rmul__(self, k):
        return self * k

    def __repr__(self):
        return "(%.2f,%.2f,%.2f)" % self


# The book's COS and SIN take degrees; Python's take radians.
def cos(angle):
    return math.cos(math.radians(angle))


def sin(angle):
    return math.sin(math.radians(angle))


# 3.4.1.
def rotate(vector, perpvector, angle):
    return cos(angle) * vector + sin(angle) * perpvector


# The eye (3.5.4). LENS is the book's L, the distance from the eye to the
# display window, renamed so it doesn't collide with the turtle's L.
ex, ey, ez = Vec3(1, 0, 0), Vec3(0, 1, 0), Vec3(0, 0, 1)
LENS = 700
EYE_DISTANCE = 700


# Turning the eye (III.A): the turtle's rotations, on ex, ey, ez.
def eye_pan(angle):  # about ey
    global ex, ez
    ex, ez = rotate(ex, -ez, angle), rotate(ez, ex, angle)


def eye_tilt(angle):  # about ex
    global ey, ez
    ey, ez = rotate(ey, -ez, angle), rotate(ez, ey, angle)


eye_pan(-35)
eye_tilt(-25)
e = -EYE_DISTANCE * ez  # back off along the line of sight to the origin


# Perspective projection (3.5.4), with the dot product of 3.5.2:
# L / (ez . r) * (ex . r, ey . r), where r = v - e.
# (Parallel projection would be just (ex . r, ey . r).)
def project(v):
    r = v - e
    return LENS / (ez * r) * Vec2D(ex * r, ey * r)


# DRAWLINE, on Python's turtle.
def drawline(p, q):
    turtle.penup()
    turtle.goto(p)
    turtle.pendown()
    turtle.goto(q)


# Turtle state (3.4.3), initialized to the basis x, y, z.
P = Vec3(0, 0, 0)
H = Vec3(1, 0, 0)
L = Vec3(0, 1, 0)
U = Vec3(0, 0, 1)
pen_is_down = True
p_2d = project(P)  # the book's 2D.P


# State-change operators. Python's simultaneous assignment does the work of
# the book's TEMP: both new vectors are computed from the old ones.
def forward(dist):
    global P, p_2d
    P = P + dist * H
    if pen_is_down:
        new_2d_p = project(P)
        drawline(p_2d, new_2d_p)
        p_2d = new_2d_p


def back(dist):
    forward(-dist)


def yaw(angle):
    global H, L
    H, L = rotate(H, L, angle), rotate(L, -H, angle)


def pitch(angle):
    global H, U
    H, U = rotate(H, U, angle), rotate(U, -H, angle)


def roll(angle):
    global L, U
    L, U = rotate(L, U, angle), rotate(U, -L, angle)


# PENDOWN projects, to catch up with moves made while the pen was up.
def penup():
    global pen_is_down
    pen_is_down = False


def pendown():
    global pen_is_down, p_2d
    pen_is_down = True
    p_2d = project(P)


# JUMPUP and JUMPRIGHT (III.B and exercise 6), for the turtle: jumps along
# U, and along -L (L points left), without drawing.
def jumpup(dist):
    global P, p_2d
    P = P + dist * U
    p_2d = project(P)


def jumpright(dist):
    global P, p_2d
    P = P - dist * L
    p_2d = project(P)


# Exercise 6: two candidates for a three-dimensional POLY. The book gives
# no inputs; try poly1(60, 10, 30, 10) and watch it wind off as a helix
# toward a vanishing point past the right edge (exercise 7 asks why).
def poly1(side, roll_angle, yaw_angle, pitch_angle):
    while True:  # REPEAT FOREVER
        forward(side)
        roll(roll_angle)
        yaw(yaw_angle)
        pitch(pitch_angle)


def poly2(side, roll_angle, up, yaw_angle, right_dist, pitch_angle):
    while True:  # REPEAT FOREVER
        forward(side)
        roll(roll_angle)
        jumpup(up)
        yaw(yaw_angle)
        jumpright(right_dist)
        pitch(pitch_angle)


# A cube: a band of four squares, each pitched up from the last.
def cube(side):
    for _ in range(4):
        for _ in range(4):
            forward(side)
            yaw(90)
        forward(side)
        pitch(90)


turtle.setup(900, 640)
turtle.hideturtle()
turtle.pensize(2)
penup()
back(100)
jumpright(100)
jumpup(-100)
pendown()
cube(200)
turtle.done()
