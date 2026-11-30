-- Tests for FaceData.m2 (reflexiveFaceData)

-*
  restart
  debug needsPackage "StringTorics"
*-

TEST /// -- reflexiveFaceData agrees with the older Polyhedra code, and with latticePoints etc of a ReflexivePolytope
  debug StringTorics
  for tope in {
      -- h11 = 2: the rays span a sublattice of index 3
      KSEntry "4 5  M:49 5 N:7 5 H:2,38 [-72] id:1
         1   0   2   5 -10
         0   1   2   8 -13
         0   0   3   3  -6
         0   0   0   9  -9",
      KSEntry "4 9  M:22 9 N:14 8 H:10,18 [-16] id:0
         1   0   1   0   2   0  -2  -2  -2
         0   1   0   0  -1   1   1  -1   1
         0   0   2   0   1   1  -3  -1  -4
         0   0   0   1   1   1  -1  -1  -2",
      -- non-favorable: two 2-faces with interior points and genus 1
      KSEntry "4 7  M:23 7 N:13 6 H:10,22 [-24] id:6
         1   0   1   3  -2  -4  -5
         0   1   0   2  -1  -3  -2
         0   0   2   2  -2  -2  -4
         0   0   0   4   0  -4  -4",
      KSEntry "4 6  M:11 6 N:31 7 H:30,6 [48] id:0
          1    0    0    0   -2    1
          0    1    0    0   -2    2
          0    0    1    1   -3    2
          0    0    0    2   -2    0"
      } do (
      Q := reflexivePolytope tope;
      H := reflexiveFaceData vertices Q;
      assert(H#"vertices" === vertices Q);
      assert(H#"polarVertices" === sort entries transpose matrix tope);
      -- from the polar vertices, in the order of the Kreuzer-Skarke entry
      W := entries transpose matrix tope;
      H2 := reflexiveFaceDataFromPolar W;
      assert(H2#"polarVertices" === W);
      assert all({"vertices", "latticePoints", "faceDimensions", "minimalFaces", "annotatedFaces"}, k -> H2#k === H#k);
      -- the same as the older code, using the Polyhedra package
      (LP, LPdim) := latticePointsAndDimensions polytope Q;
      assert(H#"latticePoints" === LP);
      assert(H#"faceDimensions" === LPdim);
      assert(H#"annotatedFaces" === annotatedFaces polytope Q);
      -- and the same as the ReflexivePolytope functions, which use reflexiveFaceData
      assert(H#"latticePoints" === latticePoints Q);
      assert(H#"faceDimensions" === faceDimensions Q);
      assert(H#"annotatedFaces" === annotatedFaces Q);
      assert(H#"polarVertices" === Q.cache#"polarVertices");
      -- each lattice point lies in the relative interior of its minimal face
      A := hashTable apply(H#"annotatedFaces", a -> a#1 => a);
      assert all(#H#"latticePoints", j -> (a := A#(H#"minimalFaces"#j); a#0 == H#"faceDimensions"#j and member(j, a#2)));
      )
///

TEST /// -- reflexiveFaceData with the vertices in another order
  debug StringTorics
  Q = reflexivePolytope KSEntry "4 9  M:22 9 N:14 8 H:10,18 [-16] id:0
         1   0   1   0   2   0  -2  -2  -2
         0   1   0   0  -1   1   1  -1   1
         0   0   2   0   1   1  -3  -1  -4
         0   0   0   1   1   1  -1  -1  -2"
  H0 = reflexiveFaceData vertices Q;
  V = (vertices Q)_{5, 2, 7, 0, 1, 6, 3, 4}
  assert(#V == #vertices Q)
  H = reflexiveFaceData V;
  LP0 = H0#"latticePoints"; LP = H#"latticePoints";
  assert(take(LP, #V) === V) -- the vertices come first, in the given order
  assert(set LP === set LP0)
  assert(drop(LP, #V) === drop(LP0, #V)) -- the other points are in the same order
  -- relabel the default face data, and compare
  -- vmap: index in vertices Q => index in V
  vmap = hashTable apply(#V, i -> i => position(V, v -> v == (vertices Q)#i));
  lpPos = hashTable apply(#LP, j -> LP#j => j);
  lmap = j -> lpPos#(LP0#j);
  relabeled = sort apply(H0#"annotatedFaces", a -> {a#0, sort apply(a#1, i -> vmap#i), sort apply(a#2, lmap), a#3, a#4});
  assert(H#"annotatedFaces" === relabeled)
  assert(H#"faceDimensions" === apply(LP, p -> (H0#"faceDimensions")#(position(LP0, q -> q == p))))
///

TEST /// -- reflexiveFaceData: small cases, and errors
  debug StringTorics
  -- dimension 1: the segment [-1, 1]
  H = reflexiveFaceData {{-1}, {1}}
  assert(H#"polarVertices" === {{-1}, {1}})
  assert(H#"latticePoints" === {{-1}, {1}, {0}})
  assert(H#"faceDimensions" === {0, 0, 1})
  assert(H#"annotatedFaces" === {{0, {0}, {0}, 1, 1}, {0, {1}, {1}, 1, 1}, {1, {0, 1}, {0, 1, 2}, 1, 0}}) -- the dual face of P is empty
  -- dimension 2: the hexagon, which is self-dual
  V = {{1,0},{0,1},{-1,1},{-1,0},{0,-1},{1,-1}};
  H = reflexiveFaceData V
  assert(H#"vertices" === V)
  assert(#H#"polarVertices" == 6)
  assert(H#"latticePoints" === append(V, {0,0}))
  assert(H#"faceDimensions" === {0,0,0,0,0,0,2})
  assert(#H#"annotatedFaces" == 13) -- 6 vertices, 6 edges, the hexagon
  -- dimension 3: the octahedron, whose polar is the cube
  V = {{1,0,0},{-1,0,0},{0,1,0},{0,-1,0},{0,0,1},{0,0,-1}};
  W = polarVerticesOfReflexive V
  assert(W === sort toList apply((0,0,0)..(1,1,1), e -> apply(toList e, a -> 2*a-1)))
  H = reflexiveFaceData(V, W)
  assert(tally apply(H#"annotatedFaces", first) === tally {0,0,0,0,0,0, 1,1,1,1,1,1,1,1,1,1,1,1, 2,2,2,2,2,2,2,2, 3})
  -- the dual counts of the cube: each vertex of P has a 2-face of the cube with 1 interior point
  assert(all(select(H#"annotatedFaces", a -> a#0 == 0), a -> a#4 == 1))
  -- errors
  assert(try (polarVerticesOfReflexive {{1,0},{0,1},{1,1}}; false) else true) -- origin not interior
  assert(try (polarVerticesOfReflexive {{2,0},{0,2},{-2,-2}}; false) else true) -- not reflexive
  assert(try (reflexiveFaceData {{1,0},{0,1}}; false) else true) -- not a polytope with 0 inside
  assert(try (reflexiveFaceData {{1,0,0},{0,1,0},{-1,-1,0}}; false) else true) -- not full dimensional
  assert(try (reflexiveFaceData {{1,0},{1,0},{0,1},{-1,-1}}; false) else true) -- repeated
  assert(try (reflexiveFaceData {{1,0},{0,1},{-1,-1},{0,0}}; false) else true) -- {0,0} is not a vertex
  assert(try (reflexiveFaceData(V, drop(W, 1)); false) else true) -- a facet missing: check (d)
  assert(try (reflexiveFaceData(V, append(drop(W, 1), 2 * first W)); false) else true) -- check (a)
  assert(try (reflexiveFaceData(V, append(W, {0,0,1})); false) else true) -- not a vertex of P*: check (c)
///

TEST /// -- reflexiveFaceData in dimensions 5 to 8, on polytopes of weight systems
  -- The vertices are weightSystemVertices q (PALPInterface), the polytope Delta(q) in M, and
  -- the numbers of lattice points of Delta(q) and its polar are from palpMPoints, palpNPoints.
  debug StringTorics
  -- checks on the face data H of P, given the numbers of lattice points of P and of P*
  checkCounts = (H, nP, nPstar) -> (
      A := H#"annotatedFaces";
      assert(#H#"latticePoints" == nP);
      assert(sum(A, a -> a#3) == nP); -- each point is interior to exactly one face
      assert(sum(A, a -> a#4) == nPstar - 1); -- the origin of M is interior to P*, dual to the empty face
      assert(sum(A, a -> (-1)^(a#0)) == 1); -- Euler: the empty face, with (-1)^(-1), is missing
      );
  -- the face data of P and of P* are dual: a face of dimension j with (i, i') interior points
  -- in it and in its dual corresponds to a face of P* of dimension d-1-j with (i', i)
  checkDual = (H, Hstar) -> (
      d := #first H#"vertices";
      assert(tally apply(select(H#"annotatedFaces", a -> a#0 < d), a -> {d-1-a#0, a#4, a#3})
          === tally apply(select(Hstar#"annotatedFaces", a -> a#0 < d), a -> {a#0, a#3, a#4})));
  -- d = 5: q = {9,1,1,1,2,2,2}; also compared with annotatedFaces of the ReflexivePolytope
  V = {{-1, -1, -1, -1, -1}, {8, -1, -1, -1, -1}, {-1, 8, -1, -1, -1}, {-1, -1, 3, -1, -1},
      {0, -1, 3, -1, -1}, {-1, 0, 3, -1, -1}, {-1, -1, -1, 3, -1}, {0, -1, -1, 3, -1},
      {-1, 0, -1, 3, -1}, {-1, -1, -1, -1, 3}, {0, -1, -1, -1, 3}, {-1, 0, -1, -1, 3}};
  H = reflexiveFaceData V;
  checkCounts(H, 434, 8)
  H' = reflexiveFaceDataFromPolar V; -- P* is the polar, with V as its polar vertices
  assert(H'#"polarVertices" === V and H'#"vertices" === sort H#"polarVertices")
  checkCounts(H', 8, 434)
  checkDual(H, H')
  Q = reflexivePolytope sort V;
  assert((reflexiveFaceData sort V)#"annotatedFaces" === annotatedFaces polytope Q)
  -- d = 6: P3 x P3, q = {{4,1,1,1,1,0,0,0,0},{4,0,0,0,0,1,1,1,1}}: 16 vertices, 8 facets
  V = {{-1, -1, -1, -1, -1, -1}, {3, -1, -1, -1, -1, -1}, {-1, 3, -1, -1, -1, -1},
      {-1, -1, 3, -1, -1, -1}, {-1, -1, -1, 3, -1, -1}, {3, -1, -1, 3, -1, -1},
      {-1, 3, -1, 3, -1, -1}, {-1, -1, 3, 3, -1, -1}, {-1, -1, -1, -1, 3, -1},
      {3, -1, -1, -1, 3, -1}, {-1, 3, -1, -1, 3, -1}, {-1, -1, 3, -1, 3, -1},
      {-1, -1, -1, -1, -1, 3}, {3, -1, -1, -1, -1, 3}, {-1, 3, -1, -1, -1, 3}, {-1, -1, 3, -1, -1, 3}};
  H = reflexiveFaceData V; -- computes the faces from the 8 facets of P
  checkCounts(H, 1225, 9)
  H' = reflexiveFaceDataFromPolar V; -- here P has 8 vertices and 16 facets: computes them on P*
  checkCounts(H', 9, 1225)
  checkDual(H, H')
  -- d = 6: q = {10,1,1,1,1,1,1,4}
  V = {{-1, -1, -1, -1, -1, -1}, {9, -1, -1, -1, -1, -1}, {-1, 9, -1, -1, -1, -1},
      {-1, -1, 9, -1, -1, -1}, {-1, -1, -1, 9, -1, -1}, {-1, -1, -1, -1, 9, -1},
      {-1, -1, -1, -1, -1, 1}, {1, -1, -1, -1, -1, 1}, {-1, 1, -1, -1, -1, 1},
      {-1, -1, 1, -1, -1, 1}, {-1, -1, -1, 1, -1, 1}, {-1, -1, -1, -1, 1, 1}};
  H = reflexiveFaceData V;
  checkCounts(H, 3486, 9)
  -- the f-vector, as given by fVector convexHull transpose matrix V (Polyhedra)
  assert(apply(7, j -> #select(H#"annotatedFaces", a -> a#0 == j)) == {12, 36, 55, 50, 27, 8, 1})
  -- d = 7, 8: the polars of the simplices of q = {d+1,1,...,1}, as for the CY hypersurfaces
  -- of degree d+1 in P^d.  (P* is the big simplex: binomial(2d+1, d) lattice points.)
  for d in {7, 8} do (
      V := apply(d+1, i -> apply(d, j -> if i == j+1 then d else -1));
      H := reflexiveFaceDataFromPolar V;
      checkCounts(H, d + 2, binomial(2*d+1, d));
      -- P is the simplex with vertices e_1, ..., e_d, -(e_1 + ... + e_d): all its faces are simplices
      assert(#H#"annotatedFaces" == 2^(d+1) - 1);
      assert(all(H#"annotatedFaces", a -> #a#1 == a#0 + 1));
      )
  -- d = 6: the cube [-1,1]^6 (the polytope of (P1)^6), and the cross-polytope
  V = apply(toList((6:0)..(6:1)), e -> apply(toList e, a -> 2*a-1));
  H = reflexiveFaceData V;
  checkCounts(H, 3^6, 13)
  assert(#H#"annotatedFaces" == 3^6)
  H' = reflexiveFaceDataFromPolar V;
  checkCounts(H', 13, 3^6)
  checkDual(H, H')
///
