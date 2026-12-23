-- Tests for the polytope/cone utility functions in MyPolyhedra.m2

-*
  restart
  needsPackage "StringTorics"
*-
TEST /// -- coneInteriorLatticePoint: full dimensional cones, interior point is verified
  -- checkInterior: v is a lattice point with A v < 0 in every row
  checkInterior = (A, v) -> all(flatten entries(A * transpose matrix{v}), a -> a < 0);
  A = matrix{{-1,0,0},{0,-1,0},{0,0,-1}};
  r = coneInteriorLatticePoint A;
  assert(r#0 === true and checkInterior(A, r#1));
  assert(gcd r#1 == 1)
  -- a thin cone: (N-1)y < x < N y
  N = 1000;
  A = matrix{{1,-N},{-1,N-1}};
  r = coneInteriorLatticePoint A;
  assert(r#0 === true and checkInterior(A, r#1));
  -- input over QQ: same cone as the scaled integer matrix
  A = matrix{{1/2,-1/3},{-1,0}};
  r = coneInteriorLatticePoint A;
  assert(r#0 === true and checkInterior(lift(6*A, ZZ), r#1));
  -- one variable: the interior point is negative (gcd {-1} is -1, so dividing by it
  -- must not flip the sign)
  assert(coneInteriorLatticePoint matrix{{2}} === {true, {-1}})
  assert(coneInteriorLatticePoint matrix{{2},{3}} === {true, {-1}})
  assert(coneInteriorLatticePoint matrix{{-2}} === {true, {1}})
  -- no inequalities: the whole space
  assert(coneInteriorLatticePoint map(ZZ^0, ZZ^3, 0) === {true, {0,0,0}})
///

TEST /// -- coneInteriorLatticePoint: no interior point, Gordan certificate is verified
  -- checkCert: y >= 0, y != 0, y^T A == 0
  checkCert = (A, y) -> all(y, a -> a >= 0) and any(y, a -> a > 0) and matrix{y} * A == 0;
  for A in {
      matrix{{1,0},{-1,0},{0,-1}},              -- a ray
      matrix{{1,2,3},{-1,-2,-3},{0,0,-1},{0,-1,0}}, -- lies in a hyperplane
      matrix{{0,0},{1,1}},                      -- a zero row: no strict solution
      matrix{{3,5},{-5,-3},{1,0},{0,1}},        -- only the origin
      map(ZZ^2, ZZ^0, 0)                        -- ambient dimension 0
      } do (
      r := coneInteriorLatticePoint A;
      assert(r#0 === false and checkCert(A, r#1))
      )
///

TEST /// -- coneInteriorLatticePoint: random cones, every answer is certified
  setRandomSeed 7;
  for i from 1 to 50 do (
      m := 3 + random 15;
      n := 2 + random 8;
      A := random(ZZ^m, ZZ^n, Height => 20);
      if odd i then A = A || (- A^{0}); -- forces A x < 0 to be infeasible
      r := coneInteriorLatticePoint A;
      assert(r#0 =!= null);
      if r#0 then
          assert all(flatten entries(A * transpose matrix{r#1}), a -> a < 0)
      else
          assert(all(r#1, a -> a >= 0) and matrix{r#1} * A == 0 and any(r#1, a -> a > 0));
      if odd i then assert(r#0 === false)
      )
///

TEST /// -- coneInteriorLatticePoint: heft vector of a multigrading
  degs = {{1,0,0},{0,1,0},{0,0,1},{1,-1,0},{0,1,-1},{-1,0,2}};
  r = coneInteriorLatticePoint matrix degs;
  assert(r#0 === true);
  h = - r#1;
  assert all(degs, d -> sum(d, h, times) > 0);
  S = ZZ/101[x_0..x_5, Degrees => degs, Heft => h];
  assert(heft S == h)
  -- degrees d and -d: no heft vector exists
  r = coneInteriorLatticePoint matrix{{1,2},{-1,-2},{0,1}};
  assert(r#0 === false)
///

TEST /// -- findHeft (the StringTorics replacement for Core's findHeft)
  -- checks and quick cases, as in Core's version
  assert(findHeft({}, DegreeRank => 3) == {1,1,1})
  assert(findHeft {{1,2},{3,4}} == {1,0})
  assert(findHeft {{-1,2},{-3,1}} == {-1,0})
  assert(findHeft {{2},{3}} == {1})
  assert(findHeft {{1},{-1}} === null)
  assert(try (findHeft {{1},{1,2}}; false) else true)
  -- cases that need the LP
  degs = {{1,-1},{0,1},{2,1}};
  h = findHeft degs;
  assert all(degs, d -> sum(d, h, times) > 0)
  assert(findHeft {{1,2},{-1,-2}} === null) -- d and -d
  assert(findHeft {{1,0},{0,0}} === null)   -- a zero degree
  -- entries too large for the LP (C int): Fourier-Motzkin is used instead
  degs = {{-2^40,1},{1,1},{3,5}};
  h = findHeft degs;
  assert(h =!= null and all(degs, d -> sum(d, h, times) > 0))
  -- Fourier-Motzkin cannot certify that there is no heft vector: an error, not null
  assert(try (findHeft {{2^40,1},{-2^40,-1}}; false) else true)
  -- rawFourierMotzkin gives a wrong extreme ray here (normaliz without BigInt), so
  -- Core's findHeft returns null, although {0,1} is a heft vector; we give an error.
  -- When rawFourierMotzkin is fixed, findHeft should return a heft vector here.
  degs = {{-2^40,1},{1,1},{3,2^35}};
  h = try findHeft degs else "error";
  assert(h === "error" or all(degs, d -> sum(d, h, times) > 0))
  assert(try (coneInteriorLatticePoint matrix {{2^40,1}}; false) else true)
  -- ring creation uses this findHeft
  degs = {{1,0,0},{0,1,0},{-1,1,2},{1,-1,0},{0,1,-1},{-1,0,2}};
  S = ZZ/101[x_0..x_5, Degrees => degs];
  assert(heft S === findHeft degs)
  assert all(degs, d -> sum(d, heft S, times) > 0)
///

TEST /// -- findHeft with torsion in the degree group: heft entries at torsion positions are 0
  G = coker matrix {{0}, {0}, {2}}; -- ZZ + ZZ + ZZ/2
  degs = {{-1,1,1}, {1,0,1}, {-1,3,1}}; -- mixed first entries: uses the LP
  h = findHeft(degs, DegreeGroup => G);
  assert(h#2 == 0 and gcd h == 1)
  assert all(degs, d -> d#0 * h#0 + d#1 * h#1 > 0)
  R = QQ[a,b,c, Degrees => degs, DegreeGroup => G];
  assert(heft R == h)
  -- torsion in the first coordinate
  G = coker matrix {{2}, {0}, {0}};
  degs = {{1,-1,2}, {1,1,-1}, {0,1,1}, {1,0,1}};
  h = findHeft(degs, DegreeGroup => G);
  assert(h#0 == 0 and gcd h == 1)
  assert all(degs, d -> d#1 * h#1 + d#2 * h#2 > 0)
  -- the free part of a degree is zero: no heft vector
  assert(findHeft({{1,0}, {0,1}}, DegreeGroup => coker matrix {{0}, {2}}) === null)
  -- a heft vector exists only because the torsion part is ignored
  assert(findHeft({{1,1}, {1,-1}}, DegreeGroup => coker matrix {{0}, {2}}) == {1,0})
  -- no degrees: 1 at the free positions, 0 at the torsion ones
  assert(findHeft({}, DegreeRank => 3, DegreeGroup => coker matrix {{0}, {0}, {2}}) == {1,1,0})
///

TEST /// -- findHeft: cones that are not pointed have no heft vector
  assert(findHeft {{1,0}, {-1,0}, {0,1}} === null)         -- contains a line
  assert(findHeft {{1,0}, {0,1}, {-1,-1}} === null)        -- all of RR^2
  assert(findHeft {{1,0,0}, {0,1,0}, {0,0,1}, {-1,-1,-1}} === null)
  assert(findHeft {{1,2,0}, {0,1,1}, {-1,-3,-1}, {5,0,7}} === null) -- (1,2,0)+(0,1,1) = -(-1,-3,-1)
  assert(findHeft({}, DegreeRank => 0) === {})
  assert(findHeft({{}, {}}, DegreeRank => 0) === null)
  R = QQ[x,y,z, Degrees => {{1,0}, {0,1}, {-1,-1}}];
  assert(heft R === null)
///

TEST /// -- findHeft: random degrees in an open half space, and with -d added
  setRandomSeed 11;
  r = 25;
  for i from 1 to 10 do (
      h0 := apply(r, j -> random(-5, 5));
      if all(h0, a -> a == 0) then continue;
      degs := select(apply(150, k -> apply(r, j -> random(-9, 9))), d -> sum(d, h0, times) > 0);
      h := findHeft degs;
      assert(h =!= null and gcd h == 1);
      assert all(degs, d -> sum(d, h, times) > 0);
      -- adding the negative of a degree kills every heft vector
      assert(findHeft append(degs, - degs#0) === null)
      )
///

-- Tests moved here from MyPolyhedra.m2 (2026-11-30)

-*
restart
needsPackage "StringTorics"
*-
TEST /// -- lattice points of a polytope, Nate MacFadden's code.
  H = matrix{{1, 1}, {-1, 0}, {0, -1}}
  rhs = transpose matrix {{1,1,1}}
  LP0 = boundedLatticePoints(H, rhs, Bound => 10, Limit => 10000)

  -- check this against Polyhedra
  P = polyhedronFromHData(H, rhs)
  LPofP = matrix{latticePoints P}
  assert(set entries transpose LP0 === set entries transpose LPofP)
///  

-*
restart
needsPackage "StringTorics"
*-
TEST ///
  ks = KSEntry "4 15  M:41 15 N:11 9 H:6,36 [-60] id:100
         1   0   0   0   0   0   2  -1  -1  -2   2   1  -2  -2   0
         0   1   0   0   0   0  -1   2  -1   2  -2  -2   1   0  -2
         0   0   1   1  -1  -1  -1  -1   2  -1  -1   0   0   1   1
         0   0   0   2  -2   0  -1  -1   2   0  -2  -2   2   2   0
         "
  Q = reflexivePolytope ks
  transpose matrix vertices Q
  Q' = polar Q

  -- objects to test and compare:
  -- Player #1: polytope polar to ks, with 11 vertices, 15 halfplane constraints
  P1 = polytope Q
  (first facets P1) * (vertices P1)
    assert(max flatten entries oo == 1)
  assert(numrows first facets P1 == 15)

  -- the following is tested against Polyhedra below.
  (A, b) = facets P1
  A = lift(A, ZZ)
  rhs = lift(b, ZZ)
  LP0 = boundedLatticePoints(A, rhs, Bound => 10, Limit => 10000)
  
  -- Player #2: A polytope constructed from facets directly.
  (A, b) = facets P1
  A = lift(A, ZZ)
  b = lift(b, ZZ)
  P2 = polyhedronFromHData(A, b)
  P1 == P2
  assert(vertices P2 === vertices P1)
  LP2 = entries transpose matrix{latticePoints P2}
  LP1 = entries transpose matrix{latticePoints P1}
  assert(LP2 === LP1)

  -- Now let's check that the lattice points of P2 match the new code.
  A * matrix LP0
    assert(max flatten entries(A * LP0) == 1)
  LP2 = matrix {latticePoints P1}
  assert(set entries transpose LP0 == set entries transpose LP2)

  -- d=4 dilation
  LP2d4 = matrix{latticePoints(4*P1)}
  LP0d4 = boundedLatticePoints(A, 4*rhs, Bound => 20, Limit => 10000)
  numcols LP0d4
  assert(set entries transpose LP2d4 === set entries transpose LP0d4)
  assert(numcols LP0d4 == 611)
///

-*
restart
needsPackage "StringTorics"
*-
TEST ///
  ks = KSEntry "4 9  M:11 9 N:58 14 H:50,6 [88] id:300
    1   -1    0    0    0    1    0   -1    2
    0    0    1    0   -1   -1    0    0   -1
    0    0    0    1   -1    0    0    1   -1
    0    0    0    0    0    0    1   -1    0
    "

  Q = reflexivePolytope ks
  P1 = polytope Q
  (first facets P1) * (vertices P1)
    assert(max flatten entries oo == 1)
  assert(numrows first facets P1 == 9)
  elapsedTime latticePoints Q

  -- Construct Ax <= b directly from P1.
  (A, b) = facets P1
  A = lift(A, ZZ)
  b = lift(b, ZZ)
  P2 = polyhedronFromHData(A, b)
  assert(P1 == P2)
  assert(vertices P2 === vertices P1)
  LP2 = entries transpose matrix{latticePoints P2}
  LP1 = entries transpose matrix{latticePoints P1}
  assert(LP2 === LP1)

  LP0 = boundedLatticePoints(A, b, Bound => 10, Limit => 10000)
  assert(max flatten entries(A * LP0) == 1)
  LP2 = matrix {latticePoints P1}
  assert(set entries transpose LP0 == set entries transpose LP2)

  elapsedTime LP1d = boundedLatticePoints(A, 5*b, Bound => 31*3, Limit => 100000);
  assert(numcols LP1d === 10026) -- the number is what the following line gives.
  -- elapsedTime matrix{latticePoints(5*P1)}; -- 11.7 sec too long! (2 June 2026).
///

-*
restart
needsPackage "StringTorics"
*-
TEST /// -- of rawFourierMotzkin, vs FourierMotzkin package.
  debug Core -- for rawFourierMotzkin, raw.
  needsPackage "FourierMotzkin"

  ks = KSEntry "4 9  M:11 9 N:58 14 H:50,6 [88] id:300
    1   -1    0    0    0    1    0   -1    2
    0    0    1    0   -1   -1    0    0   -1
    0    0    0    1   -1    0    0    1   -1
    0    0    0    0    0    0    1   -1    0
    "
  A = matrix ks
  A1 = A || matrix{{9:1}}

  B1 = rays dualCone posHull A1 -- dualCone is B1 s.t. (transpose A1) * A1 >= 0
  assert all(flatten entries ((transpose A1) * B1), a -> a >= 0)

  B1' = - first fourierMotzkin A1 -- columns of B1' are the same as columns of B1 (up to order)
  assert(set entries transpose B1 === set entries transpose B1')

  B1'' = - transpose map(ZZ, rawFourierMotzkin raw transpose A1)
  assert(set entries transpose B1 === set entries transpose B1'')

  A = matrix ks
  A1 = (A | A) || matrix{{18:1}}

  B1 = rays dualCone posHull A1 -- dualCone is B1 s.t. (transpose A1) * A1 >= 0
  (transpose A1) * B1

  B1' = - first fourierMotzkin A1 -- columns of B1' are the same as columns of B1 (up to order)
  assert(set entries transpose B1 === set entries transpose B1')

  B1'' = - transpose map(ZZ, rawFourierMotzkin raw transpose A1)
  assert(set entries transpose B1 === set entries transpose B1'')
///

TEST /// -- annotatedFaces, given a list of points.
 -- Idea: given a set of rays, we consider the first lattice point on each ray
 --  and we take the convex hull of these points.
 -- Then we compute P = convHull (these points).
 -- Then we find the annotated faces of P.
 -- Then we match the indices of vertices and lattice points of P with the given rays.
 -- However, I'm not quite sure what the answer means when the polytope isn't reflexive...
 -- So: each set of rays (i.e. all triangulations using these rays)
 --   gives its own annotatedFaces.
 needsPackage "StringTorics"
 tope = (kreuzerSkarke 3)_75
 Q = reflexive tope
 rys = rays Q
 rys = shuffle rys -- now let's say we want to use these directly...
 Q = reflexive transpose matrix rys
 rays Q -- different than rys
 P = convexHull transpose matrix rys
 vertices P
 latticePoints P

 P = polytope(Q, "N") 
 
 netList annotatedFaces Q

 transpose matrix rays Q
 matrix{latticePoints P}
 transpose matrix latticePointList P
 transpose matrix latticePoints Q
 transpose matrix rays Q
 ///

"TEST"
/// -- testing regularTriangulation code in the engine
restart
  needsPackage "StringTorics"
  debug Core
  tope = KSEntry "4 6  M:29 6 N:557 6 H:404,14 [780] id:0
    1    0    0    0  -33   -9
    0    1    0    0  -22   -6
    0    0    1    0   -9   -3
    0    0    0    1   -1    1"
  Q = reflexive tope;
  M = transpose matrix rays Q
  M = M || matrix{{406:1}}
  H = map(ZZ^0, ZZ^(numcols M), {})
  elapsedTime rawRegularTriangulation(raw M, raw H);

  M = (transpose matrix rays Q) | transpose matrix{{4:0}}
  M = M || matrix{{407:1}}
  H = map(ZZ^1, ZZ^(numcols M), {{406:0, -1000}})
  elapsedTime rawRegularTriangulation(raw M, raw H); -- .2 seconds
  T = entries transpose map(ZZ, oo);
  T = T/(x -> drop(x, -1))
  
  needsPackage "Triangulations"
  tri = triangulation(rays Q, T);
  elapsedTime isWellDefined tri -- 2.5 sec
///
