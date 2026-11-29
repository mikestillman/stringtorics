-- Documentation for polytope utility functions (MyPolyhedra.m2)

doc ///
  Key
    vertexList
    (vertexList, Polyhedron)
  Headline
    sorted list of vertices of a polytope
  Usage
    L = vertexList P
  Inputs
    P:Polyhedron
  Outputs
    L:List
      of lists of integers, the vertices of $P$ sorted lexicographically
  Description
    Text
      Returns the vertices of a polytope as a sorted list of lists of integers.
      This provides a canonical ordering of the vertices, unlike the @TO (vertices, Polyhedron)@
      function from the Polyhedra package which returns a matrix whose column order may vary.
    Example
      P = convexHull transpose matrix {{-1, -1, -1}, {-1, 3, -1}, {0, -1, 2}, {1, 1, -1}, {2, -1, -1}}
      vertexList P
      vertexMatrix P
  SeeAlso
    vertexMatrix
    (vertices, Polyhedron)
///

doc ///
  Key
    vertexMatrix
    (vertexMatrix, Polyhedron)
  Headline
    matrix whose columns are the sorted vertices of a polytope
  Usage
    M = vertexMatrix P
  Inputs
    P:Polyhedron
  Outputs
    M:Matrix
      whose columns are the vertices of $P$, in the order given by @TO vertexList@
  Description
    Text
      Returns the matrix whose columns are the vertices of $P$, sorted in the
      canonical order given by @TO vertexList@.  This is the transpose of
      @TT "matrix vertexList P"@.
    Example
      P = convexHull transpose matrix {{-1, -1, -1}, {-1, 3, -1}, {0, -1, 2}, {1, 1, -1}, {2, -1, -1}}
      vertexList P
      vertexMatrix P
  SeeAlso
    vertexList
///

doc ///
  Key
    faceDimensionHash
    (faceDimensionHash, Polyhedron)
  Headline
    hash table of faces and their dimensions
  Usage
    H = faceDimensionHash P
  Inputs
    P:Polyhedron
  Outputs
    H:HashTable
      whose keys are faces (as sorted lists of vertex indices) and values are their dimensions
  Description
    Text
      Returns a hash table mapping each face of $P$ (given as a sorted list of
      indices into @TO vertexList@) to its dimension.
    Example
      P = convexHull transpose matrix {{-1, -1, -1}, {-1, 3, -1}, {0, -1, 2}, {1, 1, -1}, {2, -1, -1}}
      H = faceDimensionHash P
  SeeAlso
    faceList
    vertexList
///

doc ///
  Key
    faceList
    (faceList, Polyhedron)
    (faceList, ZZ, Polyhedron)
  Headline
    list of faces of a polytope
  Usage
    L = faceList P
    L = faceList(d, P)
  Inputs
    d:ZZ
      the dimension of faces to return (optional)
    P:Polyhedron
  Outputs
    L:List
      of faces, each given as a sorted list of vertex indices
  Description
    Text
      With one argument, returns all faces of $P$ sorted by dimension.
      With two arguments, returns only the faces of dimension $d$.
      Each face is represented as a sorted list of indices into @TO vertexList@.
    Example
      P = convexHull transpose matrix {{-1, -1, -1}, {-1, 3, -1}, {0, -1, 2}, {1, 1, -1}, {2, -1, -1}}
      faceList P
      faceList(0, P)
      faceList(1, P)
  SeeAlso
    faceDimensionHash
    annotatedFaces
///

doc ///
  Key
    dualFace
    (dualFace, Polyhedron, List)
  Headline
    the dual face in the polar polytope
  Usage
    g = dualFace(P, f)
  Inputs
    P:Polyhedron
      a reflexive polytope
    f:List
      a sorted list of vertex indices giving a face of $P$
  Outputs
    g:List
      a sorted list of vertex indices giving the dual face of @TT "polar P"@
  Description
    Text
      Given a face $f$ of $P$ (as a sorted list of vertex indices),
      returns the dual face of the polar polytope.
      For a reflexive polytope, if $f$ has dimension $d$, the dual face has
      dimension $n - 1 - d$, where $n = $ @TT "dim P"@.
    Example
      P = convexHull transpose matrix {{-1, -1, -1}, {-1, 3, -1}, {0, -1, 2}, {1, 1, -1}, {2, -1, -1}}
      vertexList P
      vertexList polar P
      f = {0,1,2}
      dualFace(P, f)
  SeeAlso
    minimalFace
    annotatedFaces
///

doc ///
  Key
    minimalFace
    (minimalFace, Polyhedron, List)
  Headline
    the smallest face of a polytope containing given points
  Usage
    f = minimalFace(P, pts)
  Inputs
    P:Polyhedron
    pts:List
      either a single lattice point (list of integers) or a list of lattice points
  Outputs
    f:List
      a sorted list of vertex indices giving the minimal face containing @TT "pts"@
  Description
    Text
      Returns the minimal face of $P$ that contains the given lattice point(s).
      The face is returned as a sorted list of indices into @TO vertexList@.
    Example
      P = convexHull transpose matrix {{-1, -1, -1}, {-1, 3, -1}, {0, -1, 2}, {1, 1, -1}, {2, -1, -1}}
      vertexList P
      minimalFace(P, {-1,-1,-1}) 
      minimalFace(P, {0,0,-1}) -- WRONG?!
      minimalFace(P, {0,0,0})
  SeeAlso
    dualFace
    latticePointList
///

doc ///
  Key
    latticePointList
    (latticePointList, Polyhedron)
    (latticePointList, Polyhedron, List)
  Headline
    lattice points of a polytope, ordered by face dimension
  Usage
    L = latticePointList P
    L = latticePointList(P, f)
  Inputs
    P:Polyhedron
    f:List
      a sorted list of vertex indices giving a face of $P$ (optional)
  Outputs
    L:List
      of lattice points (if no face given) or of indices into the lattice point list
  Description
    Text
      With one argument, returns all lattice points of $P$ as a list of lists of integers,
      sorted first by the dimension of the smallest face containing the point.
      Vertices come first, then points on edges, then points on 2-faces, etc.

      With a face $f$ given, returns the list of indices (into @TT "latticePointList P"@)
      of lattice points lying on that face.
    Example
      P = convexHull transpose matrix {{-1, -1, -1}, {-1, 3, -1}, {0, -1, 2}, {1, 1, -1}, {2, -1, -1}}
      latticePointList P
      f = {0,1,3,4}  -- a 2-face,
      latticePointList(P, f)
      f = {0,1,4} -- contained in a 2-face
      latticePointList(P, f)
  SeeAlso
    latticePointHash
    interiorLatticePointList
    (latticePoints, Polyhedron)
///

doc ///
  Key
    latticePointHash
    (latticePointHash, Polyhedron)
  Headline
    hash table from lattice points to their indices
  Usage
    H = latticePointHash P
  Inputs
    P:Polyhedron
  Outputs
    H:HashTable
      mapping each lattice point (as a list of integers) to its index in @TO latticePointList@
  Description
    Text
      Returns a hash table that maps each lattice point of $P$ to its index in
      the list returned by @TO latticePointList@.  This is useful for quickly
      looking up the index of a given lattice point.
    Example
      P = convexHull transpose matrix {{-1, -1, -1}, {-1, 3, -1}, {0, -1, 2}, {1, 1, -1}, {2, -1, -1}}
      latticePointList P
      latticePointHash P
  SeeAlso
    latticePointList
///

doc ///
  Key
    interiorLatticePointList
    (interiorLatticePointList, Polyhedron, List)
  Headline
    lattice points in the relative interior of a face
  Usage
    L = interiorLatticePointList(P, f)
  Inputs
    P:Polyhedron
    f:List
      a sorted list of vertex indices giving a face of $P$
  Outputs
    L:List
      of indices into @TO latticePointList@ of points in the relative interior of $f$
  Description
    Text
      Returns the list of indices (into @TT "latticePointList P"@)
      of lattice points lying in the relative interior of the given face $f$.
    Example
      P = convexHull transpose matrix {{-1, -1, -1}, {-1, 3, -1}, {0, -1, 2}, {1, 1, -1}, {2, -1, -1}}
      faceList(3, P)
      interiorLatticePointList(P, {0,1,3,4})
  SeeAlso
    latticePointList
    annotatedFaces
///

doc ///
  Key
    latticePointsAndDimensions
    (latticePointsAndDimensions, Polyhedron)
  Headline
    lattice points paired with their minimal face dimensions
  Usage
    (LP, dims) = latticePointsAndDimensions P
  Inputs
    P:Polyhedron
  Outputs
    LP:List
      the lattice points of $P$ (same as @TO latticePointList@)
    dims:List
      the dimension of the minimal face containing each lattice point
  Description
    Text
      Returns a pair: the lattice points of $P$ (as from @TO latticePointList@)
      and a parallel list of integers giving the dimension of the smallest face
      containing each lattice point.
    Example
      P = convexHull transpose matrix {{-1, -1, -1}, {-1, 3, -1}, {0, -1, 2}, {1, 1, -1}, {2, -1, -1}}
      (LP, dims) = latticePointsAndDimensions P
      netList(prepend({"point", "face dimension"}, transpose {LP, dims}))
  SeeAlso
    latticePointList
    minimalFace
///

doc ///
  Key
    (annotatedFaces, Polyhedron)
  Headline
    annotated face data for a polytope
  Usage
    L = annotatedFaces P
  Inputs
    P:Polyhedron
      a reflexive polytope
  Outputs
    L:List
      each entry is a list $\{d, f, lps, nint, ndualint\}$
  Description
    Text
      Returns a sorted list of all faces of $P$, each annotated with:
      the dimension $d$ of the face, the vertex indices $f$, the lattice point
      indices $lps$, the number of interior lattice points $nint$, and the
      number of interior lattice points of the dual face in @TT "polar P"@.

      This is the @TO Polyhedron@ version.  See also @TO (annotatedFaces, ReflexivePolytope)@.
    Example
      P = convexHull transpose matrix {{-1, -1, -1}, {-1, 3, -1}, {0, -1, 2}, {1, 1, -1}, {2, -1, -1}}
      netList annotatedFaces P
  SeeAlso
    (annotatedFaces, ReflexivePolytope)
    (annotatedFaces, ZZ, Polyhedron)
    faceList
    interiorLatticePointList
///

doc ///
  Key
    (annotatedFaces, ZZ, Polyhedron)
  Headline
    annotated face data for faces of a given dimension
  Usage
    L = annotatedFaces(d, P)
  Inputs
    d:ZZ
      the dimension of faces to annotate
    P:Polyhedron
      a reflexive polytope
  Outputs
    L:List
      each entry is a list $\{f, lps, nint, ndualint\}$
  Description
    Text
      Returns a sorted list of faces of dimension $d$ in $P$, each annotated with:
      the vertex indices $f$, the lattice point indices $lps$, the number of
      interior lattice points $nint$, and the number of interior lattice points
      of the dual face in @TT "polar P"@.

      Note: the dimension entry is omitted since it is given as input.
    Example
      P = convexHull transpose matrix {{-1, -1, -1}, {-1, 3, -1}, {0, -1, 2}, {1, 1, -1}, {2, -1, -1}}
      netList annotatedFaces(1, P) -- edges
      netList annotatedFaces(2, P) -- facets
  SeeAlso
    (annotatedFaces, Polyhedron)
    faceList
    interiorLatticePointList
///

doc ///
  Key
    (automorphisms, Polyhedron)
  Headline
    lattice automorphisms of a polytope
  Usage
    L = automorphisms P
  Inputs
    P:Polyhedron
  Outputs
    L:List
      of matrices, each an integer matrix giving a lattice automorphism of $P$
  Description
    Text
      Returns the list of all integer matrices $M$ such that $M$ maps the
      vertex set of $P$ to itself (i.e., lattice isomorphisms from $P$ to $P$).
    Example
      P = convexHull matrix {{1, -1, -1, -1, -1, -1, -1},
          {-1, 3, 3, 3, -1, -1, -1},
          {0, -1, 0, -1, 0, 1, 1},
          {0, -2, -1, -1, 1, 1, 2}}
      (dim P, isReflexive P) -- a reflexive polytope of dimension 4
      automorphisms P
      # automorphisms P -- 48 automorphisms.
  SeeAlso
    (automorphisms, ReflexivePolytope)
    automorphismsAsPermutations
///

doc ///
  Key
    coneInteriorLatticePoint
    (coneInteriorLatticePoint, Matrix)
  Headline
    find a lattice point v with A v < 0, or a certificate that there is none
  Usage
    r = coneInteriorLatticePoint A
  Inputs
    A:Matrix
      an $m \times n$ matrix over $\ZZ$ or $\QQ$, whose rows $A_1, \ldots, A_m$ are the
      inequalities $A_i x \leq 0$ of a cone $C = \{x \in \RR^n \mid A x \leq 0\}$
  Outputs
    r:List
      either $\{$@TO "true"@$, v\}$, $\{$@TO "false"@$, y\}$, or $\{$@TO "null"@$, L\}$, see below
  Description
    Text
      This function decides whether the system $A x < 0$ has a solution $x \in \RR^n$,
      i.e., a point satisfying every inequality $A_i x \leq 0$ strictly.  If $A$ has no
      zero row, this means that $C$ is full dimensional, and the solutions are the points
      in the interior of $C$.  A zero row ($0 < 0$) has no solution, so then the answer is
      always @TO "false"@.

      The answer is one of the following.

      $\{$@TO "true"@$, v\}$: $v$ is a list of $n$ integers with $A_i v < 0$ for every $i$.
      If $m > 0$, then the entries of $v$ have gcd 1.

      $\{$@TO "false"@$, y\}$: $y$ is a list of $m$ nonnegative integers, not all zero,
      with $y_1 A_1 + \cdots + y_m A_m = 0$.  By Gordan's theorem, such a $y$ exists exactly
      when $A x < 0$ has no solution.

      $\{$@TO "null"@$, L\}$: the linear program could not be made exact (see below).
      $L$ is the floating point answer of the LP solver.  Only this answer is not certified.
    Example
      A = matrix {{1,-1000}, {-1,999}}
      r = coneInteriorLatticePoint A
      A * transpose matrix {r#1}
    Text
      If $C$ is not full dimensional, the answer is $\{$@TO "false"@$, y\}$.  Then
      $\sum_i y_i A_i x = 0$ for every $x \in C$, and since each $A_i x \leq 0$, every
      inequality with $y_i > 0$ is an equality on all of $C$.  Here $C$ lies in the plane
      $x_1 + 2 x_2 + 3 x_3 = 0$, given by the first two rows.
    Example
      coneInteriorLatticePoint matrix {{1,2,3}, {-1,-2,-3}, {0,0,-1}, {0,-1,0}}
    Text
      A matrix over $\QQ$ is allowed.  Each row is multiplied by a positive integer to clear
      denominators, which does not change the cone.
    Example
      coneInteriorLatticePoint matrix {{1/2,-1/3}, {-1,0}}
    Text
      With no inequalities ($m = 0$), the answer is @TO "true"@, with $v$ the zero vector.
      If $n = 0$ and $m > 0$, every row is zero, so the answer is @TO "false"@.

      {\bf The linear program.}  The function solves, with the LP solver {\tt glpk}, in
      floating point, the linear program: maximize $t$ subject to $A_i x \leq -t$ for every
      $i$, $-1 \leq x_j \leq 1$ for every $j$, and $t \geq 0$.  If the optimal value $t^*$ is
      positive (more than $10^{-8}$), the solution $x$ is a floating point solution of $A x < 0$.
      Then $v = x/t^*$ satisfies $A v \leq -1$, and the function rounds $s v$ to a lattice
      point, for several scales $s$, until $A$ times the rounded point is negative in every
      row, checked exactly.  Otherwise, the dual solution of the linear program is a
      floating point vector $y$ as above, and the function finds an exact one: from the
      kernel of the rows $A_i$ with $y_i$ not too small, or else by rationalizing $y$.  The
      result is again checked exactly.

      If neither check succeeds, the answer is $\{$@TO "null"@$, L\}$, where
      $L = \{f, t^*, \ldots\}$: $f$ is $1$ if $t^* > 10^{-8}$, and then $L$ ends with the
      floating point $x$, and otherwise $f$ is $0$, and $L$ ends with the floating point $y$.
      This can happen if rounding fails at every scale tried, if $y$ cannot be
      rationalized, or if the LP solver {\tt glpk} stops without solving the problem
      (its status is not checked, but any wrong answer fails the exact checks).  It can also
      happen when the cone is very thin.  Here the cone $\{(x_1,x_2) \mid (N-1) x_2 \leq x_1 \leq N x_2\}$
      with $N = 10^9$ is full dimensional, but $t^*$ is at most about $1/(2N)$, below the tolerance,
      and there is no $y$, since $A$ is invertible.
    Example
      N = 10^9;
      A = matrix {{1,-N}, {-1,N-1}}
      coneInteriorLatticePoint A
    Text
      A heft vector for a list of degrees @TT "degs"@ is $-v$, if
      @TT "coneInteriorLatticePoint matrix degs"@ is $\{$@TO "true"@$, v\}$.  This is how the new
      version of @TO "findHeft (LP version)"@ works.  That function falls back to the
      Fourier-Motzkin algorithm when the answer is $\{$@TO "null"@$, L\}$.
  Caveat
    The entries of $A$ (after clearing denominators, for a matrix over $\QQ$) must fit in a
    32-bit integer, i.e. have absolute value less than $2^{31}$, or an error is given.
  SeeAlso
    "findHeft (LP version)"
    "Macaulay2Doc::heft vectors"
///

-- This documents the new findHeft in MyPolyhedra.m2, which replaces Core's version
-- while StringTorics is loaded.  It has a string key, since Core's findHeft is already
-- documented in Macaulay2Doc (and help findHeft would show that node).  Plan: when the
-- code moves into Core, replace Core's findHeft node (Macaulay2Doc/functions/heft-doc.m2)
-- with this text, with keys findHeft, (findHeft, List), [findHeft, DegreeRank],
-- [findHeft, DegreeGroup].
doc ///
  Key
    "findHeft (LP version)"
  Headline
    find a heft vector for a list of degrees, using linear programming
  Usage
    h = findHeft degs
    h = findHeft(degs, DegreeRank => r, DegreeGroup => G)
  Inputs
    degs:List
      of degrees, each a list of $r$ integers
  Outputs
    h:List
      a heft vector: a primitive list of $r$ integers, or @TO "null"@ if no heft vector
      exists.  An error is given if neither can be certified (see below).
  Description
    Text
      A {\em heft vector} for a list of degrees $d_1, \ldots, d_m \in \ZZ^r$ is an integer
      vector $h \in \ZZ^r$ with $h \cdot d_i > 0$ for every $i$.  The heft vector of a
      ring is used by @TO "Macaulay2Doc::basis"@, @TO "Macaulay2Doc::hilbertSeries"@ and other
      functions; see @TO "Macaulay2Doc::heft vectors"@.
    Example
      degs = {{1,0}, {0,1}, {1,-1}, {-1,2}};
      h = findHeft degs
      apply(degs, d -> sum(d, h, times))
    Text
      A heft vector exists exactly when the degrees lie in an open half space of $\RR^r$,
      i.e., when no degree is zero and the cone generated by the degrees is pointed.
      By Gordan's theorem, this fails exactly when there are $y_1, \ldots, y_m \geq 0$,
      not all zero, with $\sum_i y_i d_i = 0$.  In that case @TT "findHeft"@ returns
      @TO "null"@.  Here the cone contains a line, then is all of $\RR^2$, and then
      a degree is zero.
    Example
      findHeft {{1,0}, {-1,0}, {0,1}}
      findHeft {{1,0}, {0,1}, {-1,-1}}
      findHeft {{1,1}, {0,0}}
      R = QQ[x,y,z, Degrees => {{1,0}, {0,1}, {-1,-1}}];
      heft R
    Text
      The option {\tt DegreeRank => r} gives the length $r$ of the degrees.  It is only
      needed when {\tt degs} is empty, and then the answer is the list $\{1, \ldots, 1\}$
      (with $0$ at the torsion positions, if {\tt DegreeGroup} is given; see below).
      Without it, an empty {\tt degs} is an error.  When {\tt degs} is not empty, the option is not needed:
      $r$ is then the length of the first degree.  If it is given anyway, it is only checked:
      every degree must have length $r$.
    Example
      findHeft({}, DegreeRank => 3)
    Text
      The option {\tt DegreeGroup => G} gives the group of degrees as a $\ZZ$-module $G$
      with $r$ generators.  A generator of $G$ that is zero over $\QQ$, i.e. a torsion
      generator, does not count: the corresponding entry of each degree is treated as
      $0$, and the corresponding entry of $h$ is $0$.  So $h \cdot d_i > 0$ is a
      condition on the free part of $d_i$ only.  Here the third coordinate is torsion
      ($\ZZ/2$).
    Example
      G = coker matrix {{0}, {0}, {2}}
      degs = {{-1,1,1}, {1,0,1}, {-1,3,1}};
      h = findHeft(degs, DegreeGroup => G)
      findHeft({}, DegreeRank => 3, DegreeGroup => G)
    Text
      A degree whose free part is zero, like $\{0,1\}$ below, has no heft vector,
      even though it is nonzero.
    Example
      findHeft({{1,0}, {0,1}}, DegreeGroup => coker matrix {{0}, {2}})
    Text
      If every degree has positive (or every degree has negative) first entry, the answer
      is $\{1,0,\ldots,0\}$ (or $\{-1,0,\ldots,0\}$).  Otherwise, @TT "findHeft"@ solves a
      linear program with the LP solver {\tt glpk}, in floating point (using
      @TO coneInteriorLatticePoint@).  Its answer is used
      only after it has been checked exactly: a rounded interior point $v$ must satisfy
      $d_i \cdot v < 0$ for every $i$ (and then $h = -v$), or, if there is no heft vector,
      a rounded vector $y \geq 0$, not zero, must satisfy $\sum_i y_i d_i = 0$.

      If the answer of the LP solver cannot be made exact in this way (for example, if
      rounding fails at every scale tried, if the vector $y$ cannot be rationalized, or if
      the LP solver {\tt glpk} stops without solving the problem), then the linear program is
      inconclusive,
      and @TT "findHeft"@ falls back to the Fourier-Motzkin algorithm, as in Core's version.
      That algorithm can take a very long time and much memory when $r$ is large (more than 8
      minutes and 2 GB for one Kreuzer-Skarke example with $r = 300$).  A heft vector it finds
      is checked exactly, and returned.  If it does not find one, that is not a proof that
      there is none (see the Caveat), so @TT "findHeft"@ gives an error rather than returning
      @TO "null"@.  With @TO "debugLevel"@ $> 0$, a message reports the fallback.

      Here the cone of degrees is so thin that the linear program is inconclusive; see
      @TO coneInteriorLatticePoint@.
    Example
      N = 10^9;
      findHeft {{1,-N}, {-1,N-1}}
    Text
      The LP code needs the entries of the degrees to fit in a 32-bit integer.  If some entry
      has absolute value $2^{31}$ or more, the linear program is skipped, and the
      Fourier-Motzkin algorithm is used directly.
    Example
      findHeft {{-2^31,1}, {1,1}}
    Text
      This is much faster than the Fourier-Motzkin method of Core's @TO "Macaulay2Doc::findHeft"@
      when $r$ is large, and gives heft vectors with much smaller entries.  For the degrees
      of toric varieties from the Kreuzer-Skarke list with $r = 100$ to $200$, Fourier-Motzkin
      takes 8 to 30 seconds, with heft entries in the millions, while the linear program
      takes well under a second, with entries in the hundreds or thousands.
  Caveat
    Loading StringTorics replaces Core's method for {\tt findHeft(List)} by this one,
    so rings created afterwards use it too.  When both find a heft vector, the two versions
    usually return different ones.  This version is temporary: the plan is to move it into Core.

    The Fourier-Motzkin computation in the engine (via libnormaliz) can give wrong extreme
    rays, when the rays or intermediate values do not fit in 64 bits; this can happen even
    when all entries of the degrees are less than $2^{30}$.  For example, for the degrees
    $\{\{-2^{40},1\}, \{1,1\}, \{3,2^{35}\}\}$, Core's version returns @TO "null"@, although
    $\{0,1\}$ is a heft vector.  This version gives an error instead, whenever the
    Fourier-Motzkin fallback finds no heft vector, even if in fact none exists.  So
    @TO "null"@ is returned only when it is certified (by the linear program, or by the
    quick checks).

  SeeAlso
    "Macaulay2Doc::findHeft"
    coneInteriorLatticePoint
    "Macaulay2Doc::heft vectors"
    "Macaulay2Doc::heft"
///
