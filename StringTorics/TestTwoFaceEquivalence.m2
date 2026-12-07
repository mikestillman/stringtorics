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
