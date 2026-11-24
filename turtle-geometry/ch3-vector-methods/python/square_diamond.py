# Turtle Geometry, 3.1: SQUARE and DIAMOND as displacements (figure 3.1).
# DISPLACE.BY moves the turtle by a vector, whatever way it is facing:
# absolute in direction, relative in position. The two shapes are the same
# intrinsically; only the vectors handed to the turtle differ.
#
# pos() returns a Vec2D, so displacing is vector addition.

import math
from turtle import *


def displace_by(v):
    goto(pos() + v)


s = 120
d = s / math.sqrt(2)

S1, S2, S3, S4 = Vec2D(s, 0), Vec2D(0, s), Vec2D(-s, 0), Vec2D(0, -s)
D1, D2, D3, D4 = Vec2D(d, d), Vec2D(-d, d), Vec2D(-d, -d), Vec2D(d, -d)


def square():
    displace_by(S1)
    displace_by(S2)
    displace_by(S3)
    displace_by(S4)


def diamond():
    displace_by(D1)
    displace_by(D2)
    displace_by(D3)
    displace_by(D4)


def jump(x, y):
    penup()
    goto(x, y)
    pendown()


setup(900, 640)
pensize(3)
jump(-180, -60)
square()
jump(90, -85)
diamond()
done()
