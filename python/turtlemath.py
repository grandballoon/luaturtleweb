"""Vectors, matrices and degree trigonometry for Python turtle programs.

The Python twin of Lua Turtle's vec(), mat(), sin() and cos()
(public/turtle/vector.lua, matrix.lua and degrees.lua), so a lesson's
program reads the same in either language:

    from turtlemath import vec, mat, sin, cos

    M = mat(vec(1, 1), vec(-1, 1))   # i-hat lands on (1, 1), j-hat on (-1, 1)
    M * vec(3, 2)                    # 3 * M[0] + 2 * M[1], the vector transformed
    M * N                            # N first, then M: composition
    M.det()                          # how much M scales area (volume in 3D)

Where Python's conventions differ, this module follows Python: columns and
components count from 0 (M[0] is where i-hat lands), powers are M ** n
(^ is Python's exclusive or), and errors are exceptions: TypeError for a
wrong kind of value, ValueError for sizes that don't fit, ZeroDivisionError
for dividing by 0. The messages are the Lua ones.

Vectors and matrices are tuples, so nothing changes one; every operation
returns a new value. A 2D vector is a pair, so turtle.goto(v) takes one.

Standard library only: copy this file next to a program to use it.
"""

import math

__all__ = ["vec", "mat", "sin", "cos", "Vector", "Matrix"]


# ---------------------------------------------------------------------------
# Numbers
# ---------------------------------------------------------------------------

def _is_number(k):
    return (isinstance(k, (int, float)) and not isinstance(k, bool)
            and math.isfinite(k))


def _describe(value):
    """How a value reads after "got": 12, "red", a list."""
    if isinstance(value, str):
        return '"%s"' % (value if len(value) <= 24 else value[:24] + "…")
    if value is None or isinstance(value, (bool, int, float)):
        return repr(value)
    return "a " + type(value).__name__


def _show(x):
    """Whole numbers bare; others to 4 decimals at most. Rounding can leave a
    whole number (0.99999 reads 1.0000) or a negative zero: those print as 1
    and 0."""
    if x == math.floor(x) and abs(x) < 1e15:
        return "%d" % x
    shown = ("%.4f" % x).rstrip("0").rstrip(".")
    return "0" if shown == "-0" else shown


# ---------------------------------------------------------------------------
# Trigonometry in degrees
# ---------------------------------------------------------------------------

# sin at the multiples of 30 degrees in [0, 360): exact, not the near misses
# floating point gives, so sin(180) prints 0.
_EXACT_SIN = {0: 0, 30: 0.5, 90: 1, 150: 0.5, 180: 0, 210: -0.5, 270: -1, 330: -0.5}


def sin(degrees):
    """Sine of an angle in degrees, the unit turtles turn in."""
    exact = _EXACT_SIN.get(degrees % 360)
    if exact is not None:
        return exact
    return math.sin(math.radians(degrees))


def cos(degrees):
    """Cosine of an angle in degrees."""
    return sin(degrees + 90)


# ---------------------------------------------------------------------------
# Vectors
# ---------------------------------------------------------------------------

def _check_vector(op, v):
    if not isinstance(v, Vector):
        raise TypeError("%s: expected a vector, got %s" % (op, _describe(v)))


def _check_number(op, k):
    if not _is_number(k):
        raise TypeError("%s: expected a number, got %s" % (op, _describe(k)))


def _check_same_size(op, v, w):
    if len(v) != len(w):
        raise ValueError("%s: can't combine a %dD vector and a %dD vector" % (op, len(v), len(w)))


class Vector(tuple):
    """An arrow you can add, scale and turn; make one with vec(x, y, ...)."""

    __slots__ = ()

    # Components ------------------------------------------------------------

    def _component(self, i, name):
        if i >= len(self):
            raise AttributeError("a %dD vector has no %s" % (len(self), name))
        return self[i]

    @property
    def x(self):
        return self[0]

    @property
    def y(self):
        return self[1]

    @property
    def z(self):
        return self._component(2, "z")

    # Operators -------------------------------------------------------------

    def __add__(self, other):
        _check_vector("+", other)
        _check_same_size("+", self, other)
        return Vector(a + b for a, b in zip(self, other))

    # Reached only when the left side isn't a vector: say so.
    def __radd__(self, other):
        _check_vector("+", other)

    def __sub__(self, other):
        _check_vector("-", other)
        _check_same_size("-", self, other)
        return Vector(a - b for a, b in zip(self, other))

    # Reached only when the left side isn't a vector: say so.
    def __rsub__(self, other):
        _check_vector("-", other)

    def __neg__(self):
        return Vector(-a for a in self)

    # k * v or v * k. Two vectors don't multiply: v.dot(w) or v.cross(w)
    # says which product. A matrix decides what v * M means.
    def __mul__(self, k):
        if isinstance(k, Vector):
            raise TypeError("*: can't multiply two vectors; use v.dot(w) or v.cross(w)")
        if isinstance(k, Matrix):
            return NotImplemented
        _check_number("*", k)
        return Vector(k * a for a in self)

    def __rmul__(self, k):
        return self * k

    def __truediv__(self, k):
        _check_number("/", k)
        if k == 0:
            raise ZeroDivisionError("/: can't divide a vector by 0")
        return Vector(a / k for a in self)

    def __eq__(self, other):
        return isinstance(other, Vector) and tuple.__eq__(self, other)

    def __ne__(self, other):
        return not self == other

    __hash__ = tuple.__hash__

    def __str__(self):
        return "(" + ", ".join(_show(a) for a in self) + ")"

    def __repr__(self):
        return "vec(" + ", ".join(repr(a) for a in self) + ")"

    # Methods ---------------------------------------------------------------

    def dot(self, w):
        _check_vector("dot", w)
        _check_same_size("dot", self, w)
        return sum(a * b for a, b in zip(self, w))

    def cross(self, w):
        """In 3D, the vector perpendicular to v and w, as long as the
        parallelogram they span is big, pointing by the right-hand rule. In
        2D, that parallelogram's signed area: positive when w is
        counterclockwise of v."""
        _check_vector("cross", w)
        _check_same_size("cross", self, w)
        if len(self) == 2:
            return self[0] * w[1] - self[1] * w[0]
        if len(self) != 3:
            raise ValueError("cross: works on 2D and 3D vectors, not %dD" % len(self))
        return Vector((
            self[1] * w[2] - self[2] * w[1],
            self[2] * w[0] - self[0] * w[2],
            self[0] * w[1] - self[1] * w[0],
        ))

    def length(self):
        return math.sqrt(self.dot(self))

    def unit(self):
        length = self.length()
        if length == 0:
            raise ValueError("unit: the zero vector has no direction")
        return self / length

    def perp(self):
        """Turned 90 degrees counterclockwise: Perp(x, y) = (-y, x)."""
        if len(self) != 2:
            raise ValueError("perp: works on 2D vectors; in %dD use v.rotate(angle, toward)" % len(self))
        return Vector((-self[1], self[0]))

    def rotate(self, angle, toward=None):
        """(cos a) v + (sin a) toward, with toward = Perp(v) in 2D."""
        _check_number("rotate", angle)
        if toward is None:
            if len(self) != 2:
                raise ValueError("rotate: a %dD vector needs the vector to turn toward, "
                                 "like v.rotate(30, w)" % len(self))
            toward = self.perp()
        else:
            _check_vector("rotate", toward)
            _check_same_size("rotate", self, toward)
        return cos(angle) * self + sin(angle) * toward


def vec(*components):
    """A vector from at least two finite numbers: vec(3, 4), vec(1, 2, 3)."""
    if len(components) < 2:
        raise TypeError("vec needs at least 2 numbers, like vec(3, 4), but got %d" % len(components))
    for i, c in enumerate(components):
        if not _is_number(c):
            kind = "a finite number" if isinstance(c, (int, float)) and not isinstance(c, bool) \
                else "a number"
            raise TypeError("vec: component %d must be %s, got %s" % (i + 1, kind, _describe(c)))
    return Vector(components)


# ---------------------------------------------------------------------------
# Matrices
# ---------------------------------------------------------------------------

def _identity_grid(n):
    return [[1 if i == j else 0 for j in range(n)] for i in range(n)]


def _zero_tolerance(g):
    """Below this, an entry left after elimination counts as zero: a
    rounding error's worth, measured against the matrix's biggest entry."""
    return max((abs(x) for row in g for x in row), default=0) * 1e-10


def _pivot_row(g, start, j):
    """The row from `start` down with the biggest entry in column j."""
    return max(range(start, len(g)), key=lambda i: abs(g[i][j]))


def _check_matrix(op, m):
    if not isinstance(m, Matrix):
        raise TypeError("%s: expected a matrix, got %s" % (op, _describe(m)))


def _column_size(column):
    return "1 number" if _is_number(column) else "%d numbers" % len(column)


class Matrix(tuple):
    """A linear transformation, as the columns where each basis vector lands;
    make one with mat(i, j, ...)."""

    __slots__ = ()

    # Shape and entries -----------------------------------------------------

    @property
    def _rows(self):
        return 1 if _is_number(self[0]) else len(self[0])

    def _shape(self):
        return "%d by %d" % (self._rows, len(self))

    def _grid(self):
        """g[i][j]: row i, column j, as fresh lists."""
        if self._rows == 1:
            return [list(self)]
        return [[column[i] for column in self] for i in range(self._rows)]

    @staticmethod
    def _from_grid(g):
        rows, columns = len(g), len(g[0])
        if rows == 1:
            return Matrix(g[0])
        return Matrix(Vector(g[i][j] for i in range(rows)) for j in range(columns))

    def _check_square(self, op):
        if self._rows != len(self):
            raise ValueError("%s: needs a square matrix, but this one is %s" % (op, self._shape()))

    def _map(self, f):
        return Matrix._from_grid([[f(x) for x in row] for row in self._grid()])

    # Operators -------------------------------------------------------------

    def _transform(self, v):
        """M * v: v's components weight M's columns, v.x * M[0] + v.y * M[1] + ..."""
        if len(v) != len(self):
            raise ValueError("*: a %s matrix transforms %dD vectors, but got a %dD vector"
                             % (self._shape(), len(self), len(v)))
        result = [sum(a * b for a, b in zip(row, v)) for row in self._grid()]
        return result[0] if self._rows == 1 else Vector(result)

    def _compose(self, n):
        """M * N: N first, then M."""
        if len(self) != n._rows:
            raise ValueError("*: can't multiply a %s matrix by a %s matrix; "
                             "M * N needs as many columns in M as rows in N"
                             % (self._shape(), n._shape()))
        a, b = self._grid(), n._grid()
        return Matrix._from_grid([[sum(a[i][k] * b[k][j] for k in range(len(self)))
                                   for j in range(len(n))] for i in range(self._rows)])

    def __mul__(self, other):
        if isinstance(other, Matrix):
            return self._compose(other)
        if isinstance(other, Vector):
            return self._transform(other)
        if not _is_number(other):
            raise TypeError("*: expected a number, a vector or a matrix, got %s" % _describe(other))
        return self._map(lambda x: other * x)

    def __rmul__(self, other):
        if isinstance(other, Vector):
            raise TypeError("*: put the matrix first, like M * v, to transform a vector")
        return self * other

    def _combine(self, op, other, f):
        _check_matrix(op, other)
        if self._rows != other._rows or len(self) != len(other):
            raise ValueError("%s: can't combine a %s matrix and a %s matrix"
                             % (op, self._shape(), other._shape()))
        b = other._grid()
        return Matrix._from_grid([[f(x, b[i][j]) for j, x in enumerate(row)]
                                  for i, row in enumerate(self._grid())])

    def __add__(self, other):
        return self._combine("+", other, lambda x, y: x + y)

    # Reached only when the left side isn't a matrix: say so.
    def __radd__(self, other):
        _check_matrix("+", other)

    def __sub__(self, other):
        return self._combine("-", other, lambda x, y: x - y)

    # Reached only when the left side isn't a matrix: say so.
    def __rsub__(self, other):
        _check_matrix("-", other)

    def __neg__(self):
        return self._map(lambda x: -x)

    def __truediv__(self, k):
        if isinstance(k, Matrix):
            raise TypeError("/: can't divide by a matrix; multiply by M.inverse() instead")
        _check_number("/", k)
        if k == 0:
            raise ZeroDivisionError("/: can't divide a matrix by 0")
        return self._map(lambda x: x / k)

    def __pow__(self, n):
        """M ** n: M applied n times; a negative n applies the inverse."""
        if not (isinstance(n, int) and not isinstance(n, bool)):
            raise TypeError("**: the power must be a whole number, got %s" % _describe(n))
        self._check_square("**")
        base = self.inverse() if n < 0 else self
        n = abs(n)
        result = Matrix._from_grid(_identity_grid(len(self)))
        while n > 0:
            if n % 2 == 1:
                result = result * base
            base, n = base * base, n // 2
        return result

    def __eq__(self, other):
        return isinstance(other, Matrix) and tuple.__eq__(self, other)

    def __ne__(self, other):
        return not self == other

    __hash__ = tuple.__hash__

    def __str__(self):
        """Each row on its own line, its entries lined up in columns:
            [1  -1]
            [1   1]
        """
        cells = [[_show(x) for x in row] for row in self._grid()]
        widths = [max(len(row[j]) for row in cells) for j in range(len(self))]
        return "\n".join("[" + "  ".join(c.rjust(w) for c, w in zip(row, widths)) + "]"
                         for row in cells)

    def __repr__(self):
        return "mat(" + ", ".join(repr(c) for c in self) + ")"

    # Methods ---------------------------------------------------------------

    def det(self):
        """Fraction-free (Bareiss) elimination: every division is exact for
        whole numbers, so a matrix of whole numbers has a whole determinant."""
        self._check_square("det")
        a, n, sign, previous = self._grid(), len(self), 1, 1
        whole = all(isinstance(x, int) for row in a for x in row)
        for k in range(n - 1):
            p = _pivot_row(a, k, k)
            if a[p][k] == 0:
                return 0
            if p != k:
                a[p], a[k], sign = a[k], a[p], -sign
            for i in range(k + 1, n):
                for j in range(k + 1, n):
                    top = a[i][j] * a[k][k] - a[i][k] * a[k][j]
                    a[i][j] = top // previous if whole else top / previous
            previous = a[k][k]
        return sign * a[n - 1][n - 1]

    def inverse(self):
        """Gauss-Jordan elimination on [M | I], which leaves [I | M's inverse]."""
        self._check_square("inverse")
        a, n = self._grid(), len(self)
        tolerance = _zero_tolerance(a)
        inverse = _identity_grid(n)
        for k in range(n):
            p = _pivot_row(a, k, k)
            if abs(a[p][k]) <= tolerance:
                raise ValueError("inverse: this matrix squishes space flat (its determinant is 0), "
                                 "so no matrix undoes it")
            a[p], a[k] = a[k], a[p]
            inverse[p], inverse[k] = inverse[k], inverse[p]
            pivot = a[k][k]
            a[k] = [x / pivot for x in a[k]]
            inverse[k] = [x / pivot for x in inverse[k]]
            for i in range(n):
                factor = a[i][k]
                if i != k and factor != 0:
                    a[i] = [x - factor * y for x, y in zip(a[i], a[k])]
                    inverse[i] = [x - factor * y for x, y in zip(inverse[i], inverse[k])]
        return Matrix._from_grid(inverse)

    def transpose(self):
        """Rows become columns: the matrix flipped over its diagonal."""
        g = self._grid()
        return Matrix._from_grid([[g[i][j] for i in range(len(g))] for j in range(len(self))])

    def trace(self):
        """The sum of the diagonal entries; in 2D, the sum of the eigenvalues."""
        self._check_square("trace")
        g = self._grid()
        return sum(g[i][i] for i in range(len(self)))

    def rank(self):
        """How many dimensions the output has: 2 if M keeps the plane a
        plane, 1 if it squishes it onto a line, 0 if onto a point."""
        a = self._grid()
        tolerance, rank = _zero_tolerance(a), 0
        for j in range(len(self)):
            if rank == len(a):
                break
            p = _pivot_row(a, rank, j)
            if abs(a[p][j]) > tolerance:
                a[p], a[rank] = a[rank], a[p]
                for i in range(rank + 1, len(a)):
                    factor = a[i][j] / a[rank][j]
                    a[i] = [x - factor * y for x, y in zip(a[i], a[rank])]
                rank += 1
        return rank


def mat(*columns):
    """A matrix from its columns: where each basis vector lands. Columns are
    vectors of one size, or numbers for a matrix with one row: mat(2, 1)
    turns a 2D vector into a number."""
    if not columns:
        raise TypeError("mat needs at least 1 column, like mat(vec(1, 0), vec(0, 1)), but got 0")
    first = columns[0]
    for j, column in enumerate(columns, start=1):
        if not (isinstance(column, Vector) or _is_number(column)):
            raise TypeError("mat: column %d must be a vector or a number, got %s"
                            % (j, _describe(column)))
        if (isinstance(column, Vector) != isinstance(first, Vector)
                or (isinstance(column, Vector) and len(column) != len(first))):
            raise ValueError("mat: columns must all be the same size, but column 1 has %s "
                             "and column %d has %s" % (_column_size(first), j, _column_size(column)))
    return Matrix(columns)
