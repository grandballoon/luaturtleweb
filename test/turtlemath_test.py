"""Tests for python/turtlemath.py: the Python twin of Lua Turtle's vec(),
mat(), sin() and cos(). They mirror test/vector_test.lua and
test/matrix_test.lua, so the two languages keep answering alike.

Run from the repo root:  python3 -m unittest discover -s test -p '*_test.py'
"""

import math
import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "python"))

from turtlemath import Matrix, Vector, cos, mat, sin, vec  # noqa: E402

I = mat(vec(1, 0), vec(0, 1))
TURN = mat(vec(0, 1), vec(-1, 0))   # a quarter turn counterclockwise
SHEAR = mat(vec(1, 0), vec(1, 1))


class Close(unittest.TestCase):
    def assertClose(self, actual, expected):
        """Numbers, vectors and matrices, entry by entry, to 9 places."""
        if isinstance(expected, (int, float)):
            self.assertAlmostEqual(actual, expected, places=9)
            return
        self.assertEqual(len(actual), len(expected))
        for a, e in zip(actual, expected):
            self.assertClose(a, e)

    def assertFails(self, kind, message, f):
        with self.assertRaises(kind) as caught:
            f()
        self.assertEqual(str(caught.exception), message)


class VectorTest(Close):
    def test_arithmetic(self):
        self.assertEqual(vec(1, 2) + vec(3, 5), vec(4, 7))
        self.assertEqual(vec(1, 2, 3) - vec(3, 5, 7), vec(-2, -3, -4))
        self.assertEqual(-vec(1, -2), vec(-1, 2))
        self.assertEqual(3 * vec(1, 2), vec(3, 6))
        self.assertEqual(vec(1, 2) * 3, vec(3, 6))
        self.assertEqual(vec(3, 6) / 3, vec(1, 2))
        self.assertIsInstance(2 * vec(1, 2), Vector)

    def test_equality(self):
        self.assertEqual(vec(1, 2), vec(1, 2))
        self.assertNotEqual(vec(1, 2), vec(2, 1))
        self.assertNotEqual(vec(1, 2), vec(1, 2, 0))
        self.assertNotEqual(vec(1, 2), (1, 2))

    def test_components(self):
        v = vec(3, 4, 5)
        self.assertEqual((v.x, v.y, v.z, v[0], len(v)), (3, 4, 5, 3, 3))
        self.assertFails(AttributeError, "a 2D vector has no z", lambda: vec(3, 4).z)

    def test_printing(self):
        self.assertEqual(str(vec(3, 4)), "(3, 4)")
        self.assertEqual(str(vec(-1, 0.5, 1 / 3)), "(-1, 0.5, 0.3333)")
        self.assertEqual(str(vec(0.99999999, -0.00000001)), "(1, 0)")
        self.assertEqual(repr(vec(3, 4)), "vec(3, 4)")

    def test_methods(self):
        self.assertEqual(vec(1, 2).dot(vec(3, 4)), 11)
        self.assertEqual(vec(3, 4).length(), 5)
        self.assertClose(vec(3, 4).unit(), (0.6, 0.8))
        self.assertEqual(vec(3, 4).perp(), vec(-4, 3))

    def test_cross(self):
        self.assertEqual(vec(1, 0, 0).cross(vec(0, 1, 0)), vec(0, 0, 1))
        self.assertEqual(vec(2, 3, 4).cross(vec(5, 6, 7)), vec(-3, 6, -3))
        self.assertEqual(vec(3, 0).cross(vec(1, 2)), 6)
        self.assertEqual(vec(1, 2).cross(vec(3, 0)), -6)
        self.assertFails(ValueError, "cross: works on 2D and 3D vectors, not 4D",
                         lambda: vec(1, 2, 3, 4).cross(vec(1, 2, 3, 4)))

    def test_rotate(self):
        self.assertEqual(vec(100, 0).rotate(90), vec(0, 100))
        self.assertClose(vec(2, 0).rotate(60), (1, math.sqrt(3)))
        self.assertEqual(vec(1, 0, 0).rotate(90, vec(0, 0, 1)), vec(0, 0, 1))

    def test_degrees(self):
        self.assertTrue(sin(0) == 0 and sin(30) == 0.5 and sin(90) == 1 and sin(180) == 0)
        self.assertTrue(sin(-90) == -1 and cos(60) == 0.5 and cos(180) == -1)
        self.assertClose(sin(45), math.sqrt(0.5))

    def test_errors(self):
        self.assertFails(ValueError, "+: can't combine a 2D vector and a 3D vector",
                         lambda: vec(1, 2) + vec(1, 2, 3))
        self.assertFails(TypeError, "+: expected a vector, got 1", lambda: vec(1, 2) + 1)
        self.assertFails(TypeError, "+: expected a vector, got 1", lambda: 1 + vec(1, 2))
        self.assertFails(TypeError, "*: can't multiply two vectors; use v.dot(w) or v.cross(w)",
                         lambda: vec(1, 2) * vec(3, 4))
        self.assertFails(TypeError, '*: expected a number, got "2"', lambda: vec(1, 2) * "2")
        self.assertFails(ZeroDivisionError, "/: can't divide a vector by 0", lambda: vec(1, 2) / 0)
        self.assertFails(ValueError, "unit: the zero vector has no direction", lambda: vec(0, 0).unit())
        self.assertFails(TypeError, "vec needs at least 2 numbers, like vec(3, 4), but got 1",
                         lambda: vec(1))
        self.assertFails(TypeError, 'vec: component 2 must be a number, got "2"', lambda: vec(1, "2"))
        self.assertFails(TypeError, "vec: component 1 must be a finite number, got inf",
                         lambda: vec(math.inf, 2))

    def test_a_2d_vector_is_a_pair(self):
        x, y = vec(3, 4)
        self.assertEqual((x, y), (3, 4))


class MatrixTest(Close):
    def test_columns(self):
        M = mat(vec(1, 1), vec(-1, 1))
        self.assertEqual(len(M), 2)
        self.assertEqual((M[0], M[1]), (vec(1, 1), vec(-1, 1)))
        self.assertIsInstance(M, Matrix)
        self.assertEqual(mat(2, 1) * vec(3, 4), 10)

    def test_transform(self):
        M = mat(vec(1, 1), vec(-1, 1))
        v = vec(3, 2)
        self.assertEqual(M * v, vec(1, 5))
        self.assertEqual(M * v, v.x * M[0] + v.y * M[1])
        up = mat(vec(1, 0, 0), vec(0, 1, 0))
        self.assertEqual(up * vec(3, 4), vec(3, 4, 0))

    def test_compose(self):
        v = vec(2, 1)
        self.assertEqual((TURN * SHEAR) * v, TURN * (SHEAR * v))
        self.assertEqual(TURN * SHEAR, mat(vec(0, 1), vec(-1, 1)))
        self.assertEqual(SHEAR * TURN, mat(vec(1, 1), vec(-1, 0)))
        down = mat(vec(1, 0), vec(0, 1), vec(0, 0))
        self.assertEqual(down * mat(vec(1, 0, 0), vec(0, 1, 0)), I)
        self.assertEqual(mat(2, 1) * TURN, mat(1, -2))

    def test_arithmetic(self):
        self.assertEqual(2 * I, mat(vec(2, 0), vec(0, 2)))
        self.assertEqual(I * 2, mat(vec(2, 0), vec(0, 2)))
        self.assertEqual(TURN / 2, mat(vec(0, 0.5), vec(-0.5, 0)))
        self.assertEqual(TURN + SHEAR, mat(vec(1, 1), vec(0, 1)))
        self.assertEqual(TURN - SHEAR, mat(vec(-1, 1), vec(-2, -1)))
        self.assertEqual(-TURN, mat(vec(0, -1), vec(1, 0)))

    def test_powers(self):
        self.assertEqual(TURN ** 0, I)
        self.assertEqual(TURN ** 2, -I)
        self.assertEqual(TURN ** -1, TURN ** 3)
        self.assertEqual(SHEAR ** 5, mat(vec(1, 0), vec(5, 1)))

    def test_det(self):
        self.assertEqual(mat(vec(3, 0), vec(0, 2)).det(), 6)
        self.assertEqual(mat(vec(0, 1), vec(1, 0)).det(), -1)
        self.assertEqual(mat(vec(1, 2), vec(2, 4)).det(), 0)
        self.assertEqual(mat(vec(0, 0, 1), vec(0, 1, 0), vec(1, 0, 0)).det(), -1)
        A = mat(vec(2, -1, 0, 3), vec(1, 4, -2, 0), vec(0, 5, 1, -1), vec(3, 0, 2, 1))
        B = mat(vec(1, 2, 0, 0), vec(0, 1, 3, 0), vec(0, 0, 1, 4), vec(5, 0, 0, 1))
        self.assertIsInstance(A.det(), int)
        self.assertEqual((A * B).det(), A.det() * B.det())

    def test_inverse(self):
        M = mat(vec(1, 1), vec(-1, 1))
        self.assertEqual(M.inverse(), mat(vec(0.5, -0.5), vec(0.5, 0.5)))
        self.assertClose(M.inverse() * (M * vec(7, -3)), (7, -3))
        A = mat(vec(2, 1, 0), vec(0, 1, 4), vec(1, 0, 1))
        self.assertClose(A * A.inverse(), mat(vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)))

    def test_transpose_trace_rank(self):
        self.assertEqual(mat(vec(1, 2, 3), vec(4, 5, 6)).transpose(),
                         mat(vec(1, 4), vec(2, 5), vec(3, 6)))
        self.assertEqual(mat(vec(3, 1), vec(1, 3)).trace(), 6)
        self.assertEqual(mat(vec(1, 2), vec(3, 4)).rank(), 2)
        self.assertEqual(mat(vec(1, 2), vec(2, 4)).rank(), 1)
        self.assertEqual(mat(vec(0, 0), vec(0, 0)).rank(), 0)
        self.assertEqual(mat(2, 1).rank(), 1)

    def test_rounding(self):
        c, s = math.cos(math.radians(10)), math.sin(math.radians(10))
        R = mat(vec(c, s), vec(-s, c))
        flat = mat(R * vec(1, 2), R * vec(2, 4))
        self.assertEqual(flat.rank(), 1)
        self.assertFails(ValueError, "inverse: this matrix squishes space flat (its determinant is 0), "
                         "so no matrix undoes it", flat.inverse)

    def test_printing(self):
        self.assertEqual(str(mat(vec(1, 1), vec(-1, 1))), "[1  -1]\n[1   1]")
        self.assertEqual(str(mat(vec(0.5, 10), vec(2, 3))), "[0.5  2]\n[ 10  3]")
        self.assertEqual(str(mat(2, 1)), "[2  1]")

    def test_errors(self):
        up = mat(vec(1, 0, 0), vec(0, 1, 0))
        self.assertFails(TypeError, "mat needs at least 1 column, like mat(vec(1, 0), vec(0, 1)), but got 0",
                         mat)
        self.assertFails(TypeError, 'mat: column 2 must be a vector or a number, got "x"',
                         lambda: mat(vec(1, 0), "x"))
        self.assertFails(ValueError, "mat: columns must all be the same size, but column 1 has 2 numbers "
                         "and column 2 has 3 numbers", lambda: mat(vec(1, 0), vec(0, 1, 0)))
        self.assertFails(ValueError, "*: a 3 by 2 matrix transforms 2D vectors, but got a 3D vector",
                         lambda: up * vec(1, 2, 3))
        self.assertFails(ValueError, "*: can't multiply a 3 by 2 matrix by a 3 by 2 matrix; "
                         "M * N needs as many columns in M as rows in N", lambda: up * up)
        self.assertFails(TypeError, "*: put the matrix first, like M * v, to transform a vector",
                         lambda: vec(1, 2) * TURN)
        self.assertFails(ValueError, "+: can't combine a 2 by 2 matrix and a 3 by 2 matrix",
                         lambda: TURN + up)
        self.assertFails(TypeError, "+: expected a matrix, got 1", lambda: 1 + TURN)
        self.assertFails(TypeError, "/: can't divide by a matrix; multiply by M.inverse() instead",
                         lambda: TURN / TURN)
        self.assertFails(TypeError, "**: the power must be a whole number, got 0.5", lambda: TURN ** 0.5)
        self.assertFails(ValueError, "det: needs a square matrix, but this one is 3 by 2", up.det)


if __name__ == "__main__":
    unittest.main()
