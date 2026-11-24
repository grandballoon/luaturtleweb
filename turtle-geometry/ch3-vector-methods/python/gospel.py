# Turtle Geometry, 3.1.5: GOSPEL, after Bill Gosper and Richard Schroeppel.
# Each turn doubles: ANGLE, 2 ANGLE, 4 ANGLE, ... With ANGLE 40 the turns,
# modulo 360, repeat every 6 steps (the order of 2 modulo 9), and the loop
# closes (figure 3.12a). With ANGLE 10 two extra steps come first, a tail
# leading into the same loop (figure 3.12b).
#
# Two changes from the book:
# - The book's GOSPEL calls itself last. Python doesn't turn that tail call
#   into a jump, so it would stop at the recursion limit after about a
#   thousand steps; here it is the loop the tail call amounts to.
# - The doubled angle is reduced modulo 360, as the book does when it lists
#   the turns, so it stays small; the turns are the same either way.
#
# Runs forever; close the window to stop it.

from turtle import *


def gospel(side, angle):
    while True:
        left(angle)
        forward(side)
        angle = (2 * angle) % 360  # GOSPEL :SIDE 2 * :ANGLE


# Figure 3.12: gospel(300, 40) and gospel(300, 10). Here at half that size,
# so they fit the window.

setup(900, 640)
speed(0)
penup()
goto(15, -85)  # so figure 3.12a comes out centered
pendown()
try:
    gospel(150, 40)
except Terminator:
    pass  # the window was closed, which ends the drawing
