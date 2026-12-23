TEST ///
-*
  restart
  needsPackage "StringTorics"
*-
  vs = {{-1, -1, -1, 0}, {-1, -1, 0, 0}, {-1, -1, 1, -1}, {-1, 0, -1, 0}, {0, -1, 2, -1}, {0, 0, -1, 0}, {0, 1, -1, 0}, {1, 1, -1, 1}, {1, 1, 0, 1}}
  cones4 = {{0, 1, 2, 3}, {0, 1, 2, 4}, {0, 1, 3, 7}, {0, 1, 4, 7}, {0, 2, 3, 5}, {0, 2, 4, 5}, {0, 3, 5, 7}, {0, 4, 5, 7}, {1, 2, 3, 8}, {1, 2, 4, 8}, {1, 3, 7, 8}, {1, 4, 7, 8}, {2, 3, 5, 6}, {2, 3, 6, 8}, {2, 4, 5, 6}, {2, 4, 6, 8}, {3, 5, 6, 7}, {3, 6, 7, 8}, {4, 5, 6, 7}, {4, 6, 7, 8}}
  Q = reflexivePolytope(vs, ID => 1000)
  rays Q == vs
  X = calabiYau(Q, cones4, ID => 0)
  assert(rays X == vs)
  assert(max X == cones4)

  debug needsPackage "StringTorics" -- for toRingElement??  TODO: export that?
  elapsedTime intersectionNumbers X
  toRingElement(oo, picardRing X)
  elapsedTime toricIntersectionNumbers X
  assert(intersectionNumbers X === intersectionNumbers(X, Strategy => "Schubert2"))
  elapsedTime c2 X
  assert(c2 X === c2(X, Strategy => "Schubert2"))
  c2Form X
  cubicForm X

  elapsedTime intersectionNumbers X
  elapsedTime intersectionNumbers(X, Strategy => "Schubert2")

  elapsedTime topologicalData X
///

TEST ///
-- test of the (currently internal) routines: exponentsToProduct,
-- productToExponents, multinomial, toCOO, toRingElement.
  debug StringTorics
  assert(exponentToProduct {} == {})
  assert(exponentToProduct {3} == {0, 0, 0})
  assert(exponentToProduct {0, 3, 1} == {1, 1, 1, 2})
  assert(exponentToProduct {1, 2, 1, 0, 1, 0, 0, 0} == {0, 1, 1, 2, 4})
  assert(exponentToProduct {1, 1, 1, 1, 1} == {0, 1, 2, 3, 4})

  assert(productToExponents({}, 0) == {})
  assert(productToExponents({}, 3) == {0, 0, 0})
  assert(productToExponents({0, 0, 0}, 1) == {3})
  assert(productToExponents({1, 1, 1, 2}, 3) == {0, 3, 1})
  assert(productToExponents({0, 1, 2, 3, 4}, 5) == {1, 1, 1, 1, 1})
  assert(productToExponents({0, 1, 1, 2, 4}, 8) == {1, 2, 1, 0, 1, 0, 0, 0})

  assert(multinomial {3, 0, 0} == 1)
  assert(multinomial {1,0,2} == 3)
  assert(multinomial {1, 1, 1} == 6)

  RZ = ZZ[a,b,c]
  F = (a+2*b+3*c)^3
  G = toCOO F
  F' = toRingElement(G, RZ)
  assert(F == F')
  G' = toCOO F'
  assert(G === G')

  L = 3*a+c
  toCOO L
  assert(toRingElement(toCOO L, RZ) == L)

  L = 1_RZ
  toCOO L
  assert(toRingElement(toCOO L, RZ) == L)

  L = 0_RZ
  toCOO L
  assert(toRingElement(toCOO L, RZ) == L)
///

TEST ///
-- As it turns out, 'monoms' is much faster than first creating the basis,
-- and applying exponentToProduct to (the exponent vector of) every monomial
-- e.g. on MES's Apple M1 Max, 2022, doing nv = 81 the latter way gives .32 + 1.6 seconds
-- instead of .25 seconds.
  debug StringTorics
  elapsedTime assert(# monoms(3, 0, 10) == binomial(13,3))
  elapsedTime assert(# monoms(3, 0, 12) == binomial(15,3))
  elapsedTime assert(# monoms(3, 0, 20) == binomial(23,3))
  elapsedTime assert(# monoms(3, 0, 50) == binomial(53,3))
  elapsedTime assert(# monoms(3, 0, 80) == binomial(83,3)) -- .25 seconds
  elapsedTime assert(# monoms(3, 0, 200) == binomial(203,3)) -- 1.5 seconds

  -- commented out so 'check' doesn't take too long
  --elapsedTime assert(# monoms(3, 0, 300) == binomial(303,3)) -- 5.2 seconds
  --elapsedTime assert(# monoms(3, 0, 400) == binomial(403,3)) -- 14.2 seconds
  --elapsedTime assert(# monoms(3, 0, 495) == binomial(498,3)) -- 31 seconds
  --elapsedTime assert(# monoms(3, 0, 490) == binomial(493,3)) -- 36 seconds, why longer?

  RZ = ZZ[t_1..t_20]
  elapsedTime B = flatten entries basis(3, RZ);
  #B
  mons1 = B/(b -> exponentToProduct first exponents b)
  mons2 = monoms(3, 0, 19)
  mons1 === mons2 -- in the same order

  -- nv = 81 gives the timing above.
  -- the order should be the same,  For testing, we use a smaller value of nv.
  nv = 10
  RZ = ZZ[t_1..t_nv]
  elapsedTime B = flatten entries basis(3, RZ);
  assert(#B == binomial(nv+2, 3))
  elapsedTime mons1 = B/(b -> exponentToProduct first exponents b);
  elapsedTime mons2 = monoms(3, 0, nv-1);
  assert(mons1 === mons2) -- in the same order
///

TEST ///
  -- Let's test the basis intersection numbers code at slightly higher h11...
  -- TODO: This fails, as it uses old naming...
-*
  restart
  needsPackage "StringTorics"
*-
  -- ks was obtained via:
  --  topes = kreuzerSkarke(7, Limit => 50);
  --  assert(#topes == 50)
  --  ks = topes_30
  -- but this requires a network connection, so we don't do that here.
  -- Here it is:
  ks = KSEntry "4 10  M:33 10 N:12 8 H:7,29 [-44] id:30
   1   0   0   1  -1   1  -1  -1  -2   0
   0   1   1   0  -2   0  -2   2  -1   1
   0   0   2   0  -4   2  -2   2  -2   2
   0   0   0   2  -2   2  -2   0  -2   2
   "
  Q = cyPolytope ks
  X = makeCY Q

  -- TODO: reinstate these?
  --toricMoriConeCap X
  --classifyExtremalCurves X

  V = ambient X
  assert isWellDefined V
  assert isProjective V
  assert isSimplicial V

  debug StringTorics
  coo = intersectionNumbers X
  RZ = ZZ[t_0..t_6]
  F = toRingElement(coo, RZ)
  assert(sort coo === sort toCOO F)
///

TEST ///
  -- Let's see how high we can go with this simplistic routine.
-*
  restart
  debug needsPackage "StringTorics"
*-
  debug needsPackage "StringTorics" -- for toRingElement
  --  h11 = 20
  --  topes = kreuzerSkarke(h11, Limit => 50);
  --  assert(#topes == 50)
  --  ks = topes_25
  ks = KSEntry "4 8  M:16 8 N:27 11 H:20,12 [16] id:25
    1    0    0    2    0    0   -1   -2
    0    1    0    0    2    0   -1   -2
    0    0    1    1    1    0   -2   -1
    0    0    0    0    0    1   -1    0
  "

  A = matrix ks
  P1 = convexHull A
  P2 = polar P1
  annotatedFaces P2
  elapsedTime P = reflexivePolytope ks -- reflexivePolytope A
  assert isFavorable P
  assert(hh^(1,1) P == 20)
  assert(hh^(1,2) P == 12)

  elapsedTime X = makeCY P
  elapsedTime coo = intersectionNumbers X; -- now quite fast.  Previously: 4 seconds at h11=20.  3.2 seconds of this is computing the intersection ring.
  #coo -- depends on the FRST of X: 157 before 2026-12-13 (175 before 2026-11-29), now 168

  RZ = ZZ[t_0..t_(hh^(1,1) P - 1)]
  F = toRingElement(coo, RZ)
  assert(sort coo === sort toCOO F)
///

TEST /// -- toricIntersectionNumbers(NormalToricVariety, List): against Schubert2, on small varieties
  -- (smooth ones, and weighted projective spaces, whose numbers are not all integers)
  debug StringTorics -- for monoms
  schubert2Numbers = (V, Es) -> (
      IV := intersectionRing abstractVariety(V, base());
      n := #rays V;
      e := product apply(Es, E -> sum(n, l -> E#l * IV_l));
      sort for mon in monoms(dim V - #Es, 0, n - 1) list (
          q := lift(integral(product(mon, l -> IV_l) * e), QQ);
          if q == 0 then continue;
          mon => (if denominator q == 1 then numerator q else q)));
  for VE in {(toricProjectiveSpace 2, {}), (toricProjectiveSpace 4, {{1,1,1,1,1}}), (hirzebruchSurface 3, {}),
      (toricProjectiveSpace 1 ** toricProjectiveSpace 1 ** toricProjectiveSpace 2, {}),
      (weightedProjectiveSpace {1,1,2}, {}), (weightedProjectiveSpace {1,2,3,5}, {}),
      (weightedProjectiveSpace {1,1,2,2,3}, {{1,0,0,0,0},{0,0,1,1,0}})} do (
      (V, Es) := VE;
      assert(toricIntersectionNumbers(V, Es) === schubert2Numbers(V, Es)));
  V = toricProjectiveSpace 4;
  assert(toricIntersectionNumbers(V, {}) === toricIntersectionNumbers(V, {}));
  assert(toricIntersectionNumbers(V, {V_0, V_1, V_2, V_3}) === {{} => 1}); -- the degree of a point
  assert(toricIntersectionNumbers(V, {-toricDivisor V}) === toricIntersectionNumbers(V, {{1,1,1,1,1}}));
  assert((toricIntersectionNumbers(weightedProjectiveSpace {1,1,2}, {}))#0 === ({0,0} => 1/2));
///

TEST /// -- toricIntersectionNumbers(Triangulation, List): the linear relations, and the anticanonical
  -- hypersurface against toricIntersectionNumbers X (the 2-face algorithm), favorable and not
  for vs in {
      {{-1,-1,-1,-1},{-1,-1,-1,0},{-1,-1,0,2},{-1,0,-1,-1},{0,-1,-1,-1},{1,-1,0,-1},{1,2,2,2}},
      {{1,0,0,0},{0,1,0,0},{0,0,1,0},{0,0,0,1},{-1,-1,-1,-1}}} do (
      Q := reflexivePolytope vs;
      X := makeCY Q;
      T := triangulation X;
      n := numColumns matrix T;
      assert(toricIntersectionNumbers(T, {toList(n : 1)}) === toricIntersectionNumbers X);
      -- linear relations: sum_j <m, v_j> D_j . (any product of 3) = 0, for the standard basis vectors m
      H := hashTable toricIntersectionNumbers(T, {});
      A := matrix T;
      for mon in keys H do for t in subsets(mon, 3) do for m from 0 to 3 do
          assert(sum(n, j -> A_(m, j) * (H#(sort append(t, j)) ?? 0)) == 0));
  -- errors: not complete, not simplicial, wrong number of coefficients
  A = matrix {{1, 0, -1}, {0, 1, -1}};
  assert try (toricIntersectionNumbers(triangulation(A, {{0, 1}, {1, 2}}, Homogenize => false), {}); false) else true;
  assert try (toricIntersectionNumbers(triangulation(A, {{0, 1}, {1, 2}, {0, 2}}, Homogenize => false), {{1, 1}}); false) else true;
  T = triangulation(A, {{0, 1}, {1, 2}, {0, 2}}, Homogenize => false);
  assert(toricIntersectionNumbers(T, {{1, 1, 1}}) === {{0} => 3, {1} => 3, {2} => 3}); -- P^2: D_i . (-K) = 3
///

TEST /// -- toricC2: the quintic, an FRST CY3 against c2 X, and all fine regular fans (FRST and vex)
  -- of a polytope with h11 = 3: integers, and Riemann-Roch D^3/6 + c2.D/12 in ZZ
  assert(toricC2 toricProjectiveSpace 4 === {50, 50, 50, 50, 50}); -- the quintic: c2 . H = 50
  Q = reflexivePolytope {{-1,-1,-1,-1},{-1,-1,-1,0},{-1,-1,0,2},{-1,0,-1,-1},{0,-1,-1,-1},{1,-1,0,-1},{1,2,2,2}};
  X = makeCY Q;
  assert(isFavorable Q);
  assert((toricC2 triangulation X)_(basisIndices Q) === c2 X);
  Q = reflexivePolytope {{-1,0,0,-1},{-1,0,1,-1},{-1,1,0,-1},{-1,1,1,2},{1,-1,-1,-1},{1,-1,0,0},{1,0,-1,0}};
  A = transpose matrix rays Q;
  fans = findAllSimplicialFans A;
  assert(#fans == 10 and #findAllFRVTs Q == 8); -- 8 of the 10 are vex
  setRandomSeed 0;
  for F in fans do (
      V := normalToricVariety(rays Q, F);
      n := #rays V;
      H := hashTable toricIntersectionNumbers(V, {toList(n : 1)});
      c := toricC2 V;
      assert(all(values H | c, a -> instance(a, ZZ)));
      for s from 1 to 20 do (
          D := apply(n, j -> random(-3, 3));
          D3 := sum(pairs H, (t, v) -> (
                  m := (3!) // product(values tally t, e -> e!); -- the multinomial coefficient
                  m * v * product(t, i -> D#i)));
          assert(denominator(D3 / 6 + sum(n, j -> D#j * c#j) / 12) == 1)));
///

-*
  restart
  needsPackage "StringTorics"
*-

TEST ///
  -- MES test about intersection numbers (new code as of December 2026).
  -- 1. Simple example: Hirzebruch surface
  F5 = hirzebruchSurface 5
  aF5 = abstractVariety(F5)
  IF5 = intersectionRing aF5
  intnums1 = hashTable toricIntersectionNumbers(triangulation(transpose matrix rays F5, max F5), {})
  intnums = hashTable toricIntersectionNumbers(F5, {})
  assert(intnums1 === intnums)
  mons = flatten for i from 0 to 3 list for j from i to 3 list {i,j}
  for mon in mons do assert((intnums#mon ?? 0) == (integral product(mon, i -> IF5_i)))
  assert(all(values intnums, a -> instance(a, ZZ)))
  -- 1a. Curve on a hirzebruch surface
  intnums = hashTable toricIntersectionNumbers(F5, {{1,1,1,1}})
  for i from 0 to 3 do assert(integral(t_i * sum gens IF5) == intnums#{i})

  -- 2. A benchmark for CY3's at large h11.

  -- 3. Checking the parts of the computation.
  tope = first kreuzerSkarke 491
  Q = reflexive tope
  elapsedTime X = makeCY Q
  elapsedTime intnums = hashTable toricIntersectionNumbers(triangulation(transpose matrix rays X, max X), {splice{495:1}}); -- 8.2 sec
  elapsedTime intnums0 = hashTable toricIntersectionNumbers(triangulation(transpose matrix rays X, max X), {}); -- 8.3 sec
  elapsedTime isFavorable Q
  elapsedTime annotatedFaces Q;
  debug StringTorics
  elapsedTime computeIntersectionNumbers X; -- not good: 131 sec
  elapsedTime schubert2IntersectionNumbers X;
  
  -- 4. Consider all h11=6 examples. We can't yet!!
  Q = reflexive KSEntry "4 19  M:54 19 N:11 10 H:6,47 [-82] id:1500
     1   0   0   0   0   0   2  -1  -2  -2   1  -3   2   2   0   1  -2  -2  -3
     0   1   0   0   0  -1   0   0   2   1  -2   2  -1  -2  -1  -2   2   1   2
     0   0   1   0   0   2  -2   2   1   2   0   2  -3  -2   0  -1   0  -1   0
     0   0   0   1  -1  -1   1  -2   0  -2   0  -1   1   1   1   1   1   1   1"
  assert(isFavorable Q)
  assert(hh^(1,2) Q == 47)
  X = makeCY Q;
  T = triangulation(rays Q, max X)
  isWellDefined T
  isRegularTriangulation T
  elapsedTime intnums = toricIntersectionNumbers(T, {toList((#rays Q): 1)});
  toricC2 T
  c2Form X
  basisIndices Q

  elapsedTime findAllFRVTs Q;
  cubicForm X
  elapsedTime for t in findAllFRVTs Q list elapsedTime toricIntersectionNumbers(t, {toList((#rays Q): 1)});
  elapsedTime for t in findAllFRSTs Q list elapsedTime toricIntersectionNumbers(t, {toList((#rays Q): 1)});
  
 
  
  
  -- Other tests to be written:

  viewHelp kreuzerSkarke
  topes = kreuzerSkarke(21, Limit => 100)
  Q = reflexive topes_0
  elapsedTime X = makeCY Q
  max X
  # rays X
  faceDimensions Q

  A = transpose matrix rays Q
  t = oneStarFan A
  assert isWellDefined t
  wts = regularTriangulationWeights t
  V = normalToricVariety X
  assert(max X === max V)
  assert(rays X === rays V)
  assert(rays X === rays Q)

  degs = for i from 0 to #rays V - 1 list degree V_i
  elapsedTime toricIntersectionNumbers(V, {});
  elapsedTime cubicForm X
  elapsedTime c2 X

  -- simpler example for fanIntersectionNumbers
  tope = (kreuzerSkarke 3)_20
  Q = reflexive tope
  X = makeCY Q
  A = transpose matrix rays Q
  tri = max X
  for sigma in tri list det(A_sigma)
  rays Q
  toricIntersectionNumbers(A, tri, {})
  T = triangulation(rays Q, tri)
  isWellDefined T
  isRegularTriangulation T
  toricIntersectionNumbers(T, {})

  
  ///
