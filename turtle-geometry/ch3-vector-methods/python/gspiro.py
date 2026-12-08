# Turtle Geometry, 3.1.5: generalized spirolaterals, GSPIRO.
# The basic loop goes forward SIDE, 2 SIDE, ... MAX SIDE, turning LEFT
# after each step except the steps in LIST, where it turns RIGHT.
# With ANGLE 120, MAX 11 and LIST [3 4 6 7] the loop's vectors sum to
# 22 (v0 + v1 + v2) = 0, so the figure is unexpectedly closed (figure 3.11).
#
# Runs forever, like the book's REPEAT FOREVER; close the window to stop it.

from turtle import *


def subgspiro(side, angle, max, list):
    count = 1
    while True:  # REPEAT ... UNTIL COUNT > MAX
        forward(side * count)
        if count in list:  # MEMBER?
            right(angle)
        else:
            left(angle)
        count = count + 1
        if count > max:
            break


def gspiro(side, angle, max, list):
    while True:  # REPEAT FOREVER
        subgspiro(side, angle, max, list)


# Other examples from the chapter:
#   gspiro(10, 90, 8, [4])      irregular unexpectedly closed: 8v0 + 10v1 + 8v2 + 10v3
#   Exercise 20, n odd:         gspiro(side, 360 / n, n * n, [n, 2n, ..., n * n])
#   Exercise 21, n odd:         gspiro(side, 360 / n, n * n - 1, [n - 1, 2n - 1, ..., n * n - 1])
# (The book gives no SIDE.)

setup(900, 640)
speed(0)
penup()
goto(-70, -85)  # so figure 3.11 comes out centered
pendown()
try:
    gspiro(20, 120, 11, [3, 4, 6, 7])
except Terminator:
    pass  # the window was closed, which ends the drawing
