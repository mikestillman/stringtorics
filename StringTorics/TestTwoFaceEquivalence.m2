-- Tests for TwoFaceEquivalence.m2 (2-face inequivalent FRSTs)

-*
  restart
  debug needsPackage "StringTorics"
*-

TEST /// -- test of: twoFaceTriangulations, planarCoordinates (private)
  debug StringTorics -- for twoFaceTriangulations, planarCoordinates
  -- The example in CYTools' ntfe_frsts docstring: 12 rays, 25 2-faces; 7111 FRSTs, but only 30
  -- 2-face classes.  CYTools (triangface_ineqs) gives 1 FRT on 21 of the 2-faces, and 3, 3, 2, 2
  -- on the other four.  No FRSTs are computed here.
  Q = reflexivePolytope transpose matrix {{1,-1,-2,1},{1,-1,0,-1},{-1,0,1,1},{-1,2,1,-1},{1,0,0,0},
      {-1,0,0,0},{0,0,0,1},{0,0,1,0},{0,1,0,0},{0,1,1,-1}};
  TF = twoFaceTriangulations Q;
  assert(#TF == 25 and #TF == #select(annotatedFaces Q, x -> x#0 == 2))
  assert(tally apply(TF, x -> #x#1) === tally splice {21:1, 2, 2, 3, 3})
  assert(product apply(TF, x -> #x#1) == 36) -- candidate choices; 30 of them come from FRSTs
  assert(twoFaceTriangulations Q === TF) -- cached
  -- each entry: the points of the face (indices into rays Q) and its FRTs, as triangles on them
  assert all(TF, x -> x#0 === sort x#0 and max x#0 < #rays Q)
  assert all(TF, x -> all(x#1, t -> t === sort t and all(t, s -> #s == 3 and isSubset(s, x#0))))
  assert all(TF, x -> all(x#1, t -> sort unique flatten t === x#0)) -- fine
  -- a 2-face with 4 FRTs: compare with the restrictions of all FRSTs (only 4 FRSTs here)
  Q = reflexivePolytope transpose matrix {{-1,0,-1,-1},{-1,0,-1,0},{-1,0,0,-1},{-1,1,-1,2},
      {1,-1,2,-1},{1,0,-1,1},{1,0,1,-1}};
  TF = twoFaceTriangulations Q;
  assert(tally apply(TF, x -> #x#1) === tally splice {23:1, 4})
  restrictToFace = (T, pts) -> sort unique for c in max T list (
      b := sort toList(set c * set pts); if #b == 3 then b else continue);
  Ts = findAllFRSTs Q;
  assert(#Ts == 4)
  assert all(TF, x -> set apply(Ts, T -> restrictToFace(T, x#0)) === set x#1)
  -- planarCoordinates: an injective linear image of the plane of the points
  B = planarCoordinates {{1,0,0,0},{0,1,0,0},{0,0,1,0},{1,1,-1,0}};
  assert(numRows B == 2 and rank B == 2 and numColumns B == 4)
  assert try (planarCoordinates {{1,0,0},{2,0,0},{3,0,0}}; false) else true -- collinear
///

TEST /// -- test of: twoFaceInequalities (private)
  debug StringTorics -- for twoFaceTriangulations, twoFaceInequalities, raysMatrix
  -- The CYTools ntfe_frsts example (see the previous test): 4 of the 25 2-faces have 2 or 3 FRTs.
  Q = reflexivePolytope transpose matrix {{1,-1,-2,1},{1,-1,0,-1},{-1,0,1,1},{-1,2,1,-1},{1,0,0,0},
      {-1,0,0,0},{0,0,0,1},{0,0,1,0},{0,1,0,0},{0,1,1,-1}};
  n = #rays Q;
  TF = twoFaceTriangulations Q;
  for x in TF do for t in x#1 do (
      M = twoFaceInequalities(Q, t);
      assert(ring M === ZZ and numColumns M == n);
      -- one row per pair of triangles sharing an edge
      assert(numRows M == #select(subsets(t, 2), st -> #(set st#0 * set st#1) == 2));
      assert(M * transpose matrix {toList(n : 1)} == 0); -- affine dependencies
      assert all(positions(entries transpose M, col -> any(col, a -> a != 0)), j -> member(j, x#0));
      -- the open cone {h : M h > 0} is nonempty (coneInteriorLatticePoint wants A x < 0)
      assert((coneInteriorLatticePoint(- M))#0 === true);
      );
  -- different FRTs of the same face have disjoint open cones
  for x in TF do for st in subsets(x#1, 2) do (
      M = twoFaceInequalities(Q, st#0) || twoFaceInequalities(Q, st#1);
      assert((coneInteriorLatticePoint(- M))#0 === false));
  assert(numRows twoFaceInequalities(Q, {{0, 1, 7}}) == 0) -- a single triangle
  -- regularity weights of each FRST (as a triangulation of rays Q and the origin), restricted to
  -- the rays, satisfy exactly the inequalities of its own restrictions to the 2-faces
  Q = reflexivePolytope transpose matrix {{-1,0,-1,-1},{-1,0,-1,0},{-1,0,0,-1},{-1,1,-1,2},
      {1,-1,2,-1},{1,0,-1,1},{1,0,1,-1}};
  n = #rays Q;
  A = raysMatrix Q;
  A0 = A | matrix(ZZ, toList(numRows A : {0}));
  restrictToFace = (T, pts) -> sort unique for c in max T list (
      b := sort toList(set c * set pts); if #b == 3 then b else continue);
  for T in findAllFRSTs Q do (
      w = regularTriangulationWeights triangulation(A0, apply(max T, c -> append(c, n)));
      h = transpose matrix {take(w, n)};
      for x in twoFaceTriangulations Q do for t in x#1 do (
          M = twoFaceInequalities(Q, t);
          satisfied = all(flatten entries(M * h), a -> a > 0);
          assert(satisfied === (t === restrictToFace(T, x#0)))));
///

TEST /// -- test of: frstFromHeights, lowerCells (private)
  debug StringTorics -- for lowerCells, frstFromHeights, twoFaceTriangulations, twoFaceInequalities, raysMatrix
  -- lowerCells: the vertices of a cube, on the hyperplane x_4 = 1
  P = apply(subsets 3 / (s -> apply(3, i -> if member(i, s) then 1 else 0)), p -> append(p, 1));
  assert(lowerCells(P, toList(8 : 0)) === {toList(0..7)}) -- constant heights: one cell
  assert(lowerCells(P, apply(P, p -> 2*p#0 - p#1 + 5)) === {toList(0..7)}) -- affine heights
  C = lowerCells(P, apply(P, p -> p#0 * p#1)); -- cut by the plane x_0 = x_1: two prisms
  assert(#C == 2 and all(C, c -> #c == 6))
  C = lowerCells(P, {0, 3, 5, 1, 7, 2, 4, 13}); -- generic: 5 tetrahedra
  assert(#C == 5 and all(C, c -> #c == 4) and sort unique flatten C == toList(0..7))
  -- round trip: the regularity weights of each FRST give back that FRST
  restrictToFace = (T, pts) -> sort unique for c in max T list (
      b := sort toList(set c * set pts); if #b == 3 then b else continue);
  Q = reflexivePolytope transpose matrix {{-1,0,-1,-1},{-1,0,-1,0},{-1,0,0,-1},{-1,1,-1,2},
      {1,-1,2,-1},{1,0,-1,1},{1,0,1,-1}};
  n = #rays Q;
  A0 = raysMatrix Q | matrix(ZZ, toList(4 : {0}));
  Ts = findAllFRSTs Q;
  assert(#Ts == 4)
  for T in Ts do (
      w = regularTriangulationWeights triangulation(A0, apply(max T, c -> append(c, n)));
      assert(max frstFromHeights(Q, take(w, n)) === max T));
  assert try (frstFromHeights(Q, {1, 2}); false) else true -- wrong number of heights
  -- The CYTools ntfe_frsts example: for each of the 36 choices of one FRT per 2-face whose cones
  -- meet (30 of them, as CYTools finds), heights from coneInteriorLatticePoint give an FRST with
  -- the chosen restrictions.  Most of these heights give some non-simplicial cells, so the
  -- refinement by random heights is used.  (All 7111 FRSTs are not computed.)
  Q = reflexivePolytope transpose matrix {{1,-1,-2,1},{1,-1,0,-1},{-1,0,1,1},{-1,2,1,-1},{1,0,0,0},
      {-1,0,0,0},{0,0,0,1},{0,0,1,0},{0,1,0,0},{0,1,1,-1}};
  TF = twoFaceTriangulations Q;
  choices = {{}};
  scan(TF, x -> choices = flatten apply(choices, c -> apply(x#1, t -> append(c, t))));
  assert(#choices == 36)
  frsts = for ch in choices list (
      M := matrix apply(ch, t -> {twoFaceInequalities(Q, t)});
      r := coneInteriorLatticePoint(- M);
      if r#0 =!= true then continue;
      T := frstFromHeights(Q, r#1);
      assert(isFine T and isRegularTriangulation T and refinesFaceFan T);
      assert all(#TF, i -> restrictToFace(T, TF#i#0) === ch#i);
      T);
  assert(#frsts == 30 and #unique apply(frsts, max) == 30)
///

TEST /// -- test of: findTwoFaceInequivalentFRSTs
  debug StringTorics -- for raysMatrix, restrictTriangulation
  -- The CYTools ntfe_frsts example: 7111 FRSTs, but 30 2-face classes, 12 up to automorphisms
  -- (as CYTools finds).  All FRSTs are not computed.
  Q = reflexivePolytope transpose matrix {{1,-1,-2,1},{1,-1,0,-1},{-1,0,1,1},{-1,2,1,-1},{1,0,0,0},
      {-1,0,0,0},{0,0,0,1},{0,0,1,0},{0,1,0,0},{0,1,1,-1}};
  Ts = findTwoFaceInequivalentFRSTs Q;
  assert(#Ts == 30)
  assert all(Ts, T -> instance(T, Triangulation) and matrix T === raysMatrix Q)
  assert all(Ts, T -> isFine T and refinesFaceFan T) -- regular: by construction, tested above
  assert(#unique apply(Ts, T -> restrictTriangulation(2, Q, T)) == 30) -- pairwise inequivalent
  assert(findTwoFaceInequivalentFRSTs Q === Ts) -- cached
  Ts2 = findTwoFaceInequivalentFRSTs(Q, Automorphisms => true);
  assert(#Ts2 == 12 and isSubset(Ts2, Ts))
  -- compare with all FRSTs, sorted into 2-face classes, on small examples (h11 = 6 with 6 FRSTs, and
  -- the polytope with 4 FRSTs of the tests above)
  for V in {
      {{-1,-1,-1,1},{-1,-1,-1,2},{-1,-1,2,-1},{-1,2,-1,1},{1,-1,2,-2},{1,2,-1,0}},
      {{-1,0,-1,-1},{-1,0,-1,0},{-1,0,0,-1},{-1,1,-1,2},{1,-1,2,-1},{1,0,-1,1},{1,0,1,-1}}
      } do (
      Q = reflexivePolytope V;
      Ts = findTwoFaceInequivalentFRSTs Q;
      H = partitionFRSTsByDFaceEquivalence(2, Q, Automorphisms => false);
      assert(set apply(Ts, T -> restrictTriangulation(2, Q, T)) === set keys H);
      assert(#Ts == #keys H);
      assert(#findTwoFaceInequivalentFRSTs(Q, Automorphisms => true) == #keys partitionFRSTsByDFaceEquivalence(2, Q));
      )
///
