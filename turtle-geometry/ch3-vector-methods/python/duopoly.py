# Turtle Geometry, 3.1.4: DUOPOLY, two POLYs interleaved as vectors.
# Side k of each POLY keeps the heading it would have alone: k times its
# angle. VECTOR uses the book's convention, which is also Python turtle's
# default ("standard" mode): heading 0 faces right and headings grow
# counterclockwise.
#
# Runs forever, like the book's REPEAT FOREVER; close the window to stop it.

import math
from turtle import *


def vector(direction, length):
    setheading(direction)
    forward(length)


def duopoly(side1, angle1, side2, angle2):
    c = 0
    while True:  # REPEAT FOREVER
        vector(c * angle1, side1)
        vector(c * angle2, side2)
        c = c + 1


# Figure 3.7:
#   duopoly(150, 90, 150, 320)   duopoly(200, 90, 200, 300)
#   duopoly(40, 10, 40, -15)     duopoly(4, 2, 8, -2)
#   duopoly(200, 62, 200, 300)   duopoly(60, 19, 60, -20)
# Figure 3.9 (fourfold, then approximately sevenfold symmetry):
#   duopoly(100, 45, 40, 9)      duopoly(35, 32, 20, 4)
# Exercise 8 of 3.2, an ellipse: duopoly(a, b, c, -b) with a, b, c small.

# Not in the book's procedure: start where the figure comes out centered.
# A POLY that starts at the origin facing right is inscribed in a circle
# centered at (side / 2, side / 2 * cot(angle / 2)), and the DUOPOLY's
# center is the sum of its two POLYs' centers, c = cv + cu (3.1.4).
def poly_center(side, angle):
    half = math.radians(angle / 2)
    return Vec2D(side / 2, side / 2 * math.cos(half) / math.sin(half))


def start_centered(side1, angle1, side2, angle2):
    penup()
    goto(-(poly_center(side1, angle1) + poly_center(side2, angle2)))
    pendown()


setup(900, 640)
speed(0)
start_centered(150, 90, 150, 320)
try:
    duopoly(150, 90, 150, 320)
except Terminator:
    pass  # the window was closed, which ends the drawing
