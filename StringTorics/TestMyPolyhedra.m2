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
