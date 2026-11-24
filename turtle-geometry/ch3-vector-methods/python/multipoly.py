# Turtle Geometry, 3.1.4: MULTIPOLY, any number of POLYs interleaved.
# The input is a list of (side, angle) pairs, one per POLY: a side of each
# in turn, then around the list again, forever.
#
# Runs forever, like the book's REPEAT FOREVER; close the window to stop it.

import math
from turtle import *


def vector(direction, length):
    setheading(direction)
    forward(length)


def multipoly(input_list):
    c = 0
    while True:  # REPEAT FOREVER
        for side, angle in input_list:  # REPEAT FOR [SIDE ANGLE] IN INPUT.LIST
            vector(c * angle, side)
        c = c + 1


# The book's example, three POLYs:
#   multipoly([(100, 90), (50, 60), (20, 30)])
# Figure 3.10, equal-sided QUADRAPOLYs (the book gives only the angles):
#   angles 1, 8, 16, 2      angles 2, 3, 5, 7
#   angles 20, 30, 40, 50   angles 7, 8, 9, 10
def quadrapoly(side, a1, a2, a3, a4):
    multipoly([(side, a1), (side, a2), (side, a3), (side, a4)])


# Not in the book's procedure: start where the figure comes out centered.
# A POLY that starts at the origin facing right is inscribed in a circle
# centered at (side / 2, side / 2 * cot(angle / 2)); a MULTIPOLY's center
# is the sum of its POLYs' centers, as for DUOPOLY in 3.1.4.
def start_centered(input_list):
    center = Vec2D(0, 0)
    for side, angle in input_list:
        half = math.radians(angle / 2)
        center = center + Vec2D(side / 2, side / 2 * math.cos(half) / math.sin(half))
    penup()
    goto(-center)
    pendown()


setup(900, 640)
speed(0)
tracer(8)  # thousands of tiny sides: show every 8th screen update, for speed
start_centered([(3, 1), (3, 8), (3, 16), (3, 2)])
try:
    quadrapoly(3, 1, 8, 16, 2)
except Terminator:
    pass  # the window was closed, which ends the drawing
