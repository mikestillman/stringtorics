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
      assert(H#"polarVertices" === Q#"facetNormals");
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

TEST /// -- ReflexivePolytope constructors: (V, W), polar, and facetNormals in dump
  debug StringTorics
  tope = KSEntry "4 9  M:22 9 N:14 8 H:10,18 [-16] id:0
         1   0   1   0   2   0  -2  -2  -2
         0   1   0   0  -1   1   1  -1   1
         0   0   2   0   1   1  -3  -1  -4
         0   0   0   1   1   1  -1  -1  -2";
  Q = reflexivePolytope tope;
  V0 = vertices Q;
  W0 = facetNormals Q;
  assert(W0 === sort entries transpose matrix tope)
  -- facetNormals is written by dump, and is required when reading it back
  str = dump Q;
  assert match("facetNormals", str)
  Q1 = reflexivePolytope str;
  assert(facetNormals Q1 === W0 and Q1 === Q)
  assert try (reflexivePolytope replace("  facetNormals:[^\n]*\n", "", str); false) else true
  assert(annotatedFaces Q1 === annotatedFaces Q)
  -- given both vertex lists, in orders chosen by the user (here: the Kreuzer-Skarke order for W)
  V = V0_{5, 2, 7, 0, 1, 6, 3, 4};
  W = entries transpose matrix tope;
  Q2 = reflexivePolytope(V, W, ID => 17);
  assert(vertices Q2 === V and facetNormals Q2 === W and Q2#"id" === 17)
  assert(take(latticePoints Q2, #V) === V) -- the vertices come first, in the given order
  assert(set latticePoints Q2 === set latticePoints Q)
  assert(facetNormals Q2 === W) -- computeFaceData keeps the given order
  assert(reflexivePolytope(transpose matrix V, transpose matrix W) === new ReflexivePolytope from {
          symbol cache => new CacheTable, "vertices" => V, "facetNormals" => W, "id" => 0})
  assert(Q2 =!= reflexivePolytope(V, W0, ID => 17)) -- the order of the facet normals is part of Q
  -- the polar swaps the two lists, keeping their orders
  P = polar Q2;
  assert(vertices P === W and facetNormals P === V)
  assert(vertices polar P === V)
  assert(vertices polar Q === W0 and facetNormals polar Q === V0)
  -- the same as polar using Polyhedra (sorted vertices); also for Q made from a Polyhedron
  assert(vertices polar Q === vertexList polar polytope Q)
  -- from a Polyhedron: the same as from its vertex list, with the Polyhedron kept in the cache.
  -- A Polyhedron has no label, so the id is 0 unless ID is given.
  PQ = polytope Q;
  Q3 = reflexivePolytope PQ;
  assert(vertices Q3 === V0 and facetNormals Q3 === W0 and Q3.cache#"N polytope" === PQ)
  assert(vertices polar Q3 === W0)
  Q5 = reflexivePolytope(V0, W0, ID => 5);
  assert(reflexivePolytope(polytope Q5, ID => 5) === Q5)
  assert(label reflexivePolytope polytope Q5 === 0)
  -- a lattice polygon with a facet at height 2 is not reflexive
  assert try (reflexivePolytope convexHull transpose matrix {{-1,-1},{3,-1},{-1,3}}; false) else true
  -- face data of the polar: the duality of annotated faces
  d = dim Q;
  assert(tally apply(select(annotatedFaces Q, a -> a#0 < d), a -> {d-1-a#0, a#4, a#3})
      === tally apply(select(annotatedFaces polar Q, a -> a#0 < d), a -> {a#0, a#3, a#4}))
  -- bad input: the shapes are checked at once; the rest when the face data is computed
  assert(try (reflexivePolytope(V, apply(W, w -> append(w, 0))); false) else true)
  assert(try (reflexivePolytope(V, append(W, first W)); false) else true)
  Q4 = reflexivePolytope(V, drop(W, 1));
  assert(try (latticePoints Q4; false) else true)
///

TEST /// -- latticePolytopeAutomorphisms, and automorphisms of a ReflexivePolytope
  debug StringTorics
  -- simplices (polars of the CY hypersurfaces of degree d+1 in P^d): the group is S_(d+1)
  for d from 2 to 9 do (
      V := apply(d+1, i -> apply(d, j -> if i == j+1 then d else -1));
      W := polarVerticesOfReflexive V;
      H := latticePolytopeAutomorphisms(V, W, toList(#W : 1));
      assert(H#"order" == (d+1)!);
      assert(#H#"generators" <= d+1);
      );
  -- the whole group, from the transversals; matrices map vertices to vertices as the permutations say
  V = apply(5, i -> apply(4, j -> if i == j+1 then 4 else -1));
  H = latticePolytopeAutomorphisms(V, polarVerticesOfReflexive V, toList(5 : 1));
  G = allAutomorphisms H;
  assert(#G == 120 and #unique G == 120)
  assert all(G, g -> (
          (M, t) := automorphismMatrix(H, g);
          t == 0 and all(5, i -> flatten entries(M * transpose matrix {V#i}) == V#(g#i))))
  -- the cube [-1,1]^4 and the cross-polytope: the hyperoctahedral group, of order 2^4 * 4! = 384
  V = apply(toList((4:0)..(4:1)), e -> apply(toList e, a -> 2*a-1));
  W = polarVerticesOfReflexive V;
  assert((latticePolytopeAutomorphisms(V, W, toList(#W : 1)))#"order" == 384)
  assert((latticePolytopeAutomorphisms(W, V, toList(#V : 1)))#"order" == 384)
  -- a polytope without the origin inside: the square [0,1]^2, facets x >= 0, y >= 0, -x >= -1, -y >= -1.
  -- The automorphisms are affine, x |-> M x + t.
  V = {{0,0},{1,0},{0,1},{1,1}};
  H = latticePolytopeAutomorphisms(V, {{1,0},{0,1},{-1,0},{0,-1}}, {0,0,1,1});
  assert(H#"order" == 8)
  assert all(allAutomorphisms H, g -> (
          (M, t) := automorphismMatrix(H, g);
          abs det M == 1 and all(4, i -> flatten entries(M * transpose matrix {V#i} + t) == V#(g#i))))
  assert(#unique apply(allAutomorphisms H, g -> last automorphismMatrix(H, g)) == 4) -- 4 translations
  -- Kreuzer-Skarke polytopes, h11 = 2: the same groups as the older code (isomorphisms of a
  -- Polyhedron, MyPolyhedra.m2), and the same after reordering the vertices and the polar vertices
  for tope in kreuzerSkarke 2 do (
      Q := reflexivePolytope tope;
      G := automorphisms Q;
      assert(all(G, A -> instance(A, Matrix)));
      assert(apply(G, entries) === sort apply(isomorphisms(polytope Q, polytope Q, annotatedFaces Q, annotatedFaces Q), entries));
      assert(automorphismGroupOrder Q == #G);
      Q2 := reflexivePolytope(reverse vertices Q, entries transpose matrix tope);
      assert(automorphisms Q2 === G);
      -- the generators generate G (closure under multiplication)
      gens := automorphismGroupGenerators Q;
      E := set {entries id_(ZZ^4)};
      new' := toList E;
      while #new' > 0 do (
          new' = unique flatten for m in new' list for g in gens list (
              e := entries(g * matrix m);
              if E#?e then continue else e);
          E = E + set new');
      assert(sort toList E === apply(G, entries));
      -- the permutations of the rays agree with the matrices
      R := rays Q;
      P := automorphismsAsPermutations Q;
      assert all(#G, j -> entries transpose(G#j * transpose matrix R) === R_(P#j));
      )
  -- h11 = 2, #1: the vertices span a sublattice of index 3.  12 permutations of the vertices
  -- preserve the pairing with the polar vertices, but only 6 of them come from lattice maps.
  Q = reflexivePolytope (kreuzerSkarke 2)#1;
  assert(automorphismGroupOrder Q == 6)
  -- the whole group is listed only if its order is at most Limit (default 10000)
  V = apply(8, i -> apply(7, j -> if i == j+1 then 7 else -1)); -- the polar has group S_8, of order 40320
  Q = polar reflexivePolytope V;
  assert(automorphismGroupOrder Q == 40320)
  assert(#automorphismGroupGenerators Q <= 8)
  assert(try (automorphisms Q; false) else true)
  assert(try (automorphismsAsPermutations Q; false) else true)
  assert(try (automorphisms(Q, Limit => 1000); false) else true)
  assert(not Q.cache#?"automorphisms")
  Q = polar reflexivePolytope apply(5, i -> apply(4, j -> if i == j+1 then 4 else -1)); -- S_5
  assert(try (automorphisms(Q, Limit => 100); false) else true)
  assert(#automorphisms(Q, Limit => 120) == 120)
  Q = reflexivePolytope (kreuzerSkarke 2)#1;
  assert(try (automorphisms(Q, Limit => 5); false) else true)
  assert(#automorphisms(Q, Limit => 6) == 6)
///

TEST /// -- latticePolytopeIsomorphism (FaceData.m2), and isomorphism, isIsomorphic of reflexive polytopes
  debug StringTorics
  -- Notation: for a reflexive polytope Q, latticePolytopeData Q = (vertices, polar vertices, all 1's).
  -- imageOf(Q, g): the reflexive polytope g Q, for g in GL(4, ZZ), with its vertices listed in
  -- reverse order (so the vertex orders of Q and g Q differ).  Its polar vertices get computed.
  imageOf = (Q, g) -> reflexivePolytope reverse entries transpose(g * transpose matrix vertices Q);
  -- maps(M, Q, Q'): does the matrix M map the vertices of Q onto those of Q'?
  maps = (M, Q, Q') -> set entries transpose(M * transpose matrix vertices Q) === set vertices Q';
  g = matrix {{1,2,0,0},{0,1,0,0},{0,3,1,0},{1,0,0,1}};
  Qs = apply(kreuzerSkarke 2, reflexivePolytope); -- 36 pairwise non-isomorphic polytopes

  -- 1. Each Q is isomorphic to g Q: an isomorphism is found, it is in GL(4, ZZ), has no
  --    translation, and maps each vertex where its vertex permutation says.
  --    (Qs#1 is a polytope whose vertices span a sublattice of index 3.)
  for Q in Qs do (
      Q' := imageOf(Q, g);
      H := latticePolytopeIsomorphism(latticePolytopeData Q, latticePolytopeData Q');
      assert(H =!= null);
      M := H#"matrix";
      assert(abs det M == 1 and H#"translation" == 0);
      assert(entries transpose(M * transpose matrix vertices Q) == (vertices Q')_(H#"permutation"));
      );

  -- 2. Distinct Kreuzer-Skarke polytopes are not isomorphic.
  for i from 0 to 14 do for j from i+1 to 14 do
      assert(latticePolytopeIsomorphism(latticePolytopeData Qs#i, latticePolytopeData Qs#j) === null);

  -- 3. A polytope without the origin inside, so the isomorphism has a translation: the unit
  --    square [0,1]^2, given by its vertices and its facets <u, x> >= -b, and its image under
  --    x |-> A x + t.  (Under that map the facet <u, x> >= -b becomes <u', x> >= -b' with
  --    u' = (A^-1)^T u and b' = b - <u', t>.)
  square = ({{0,0},{1,0},{0,1},{1,1}}, {{1,0},{0,1},{-1,0},{0,-1}}, {0,0,1,1});
  affineImageOf = (P, A, t) -> (
      (V, U, b) := P;
      V' := apply(V, v -> flatten entries(A * transpose matrix {v} + t));
      U' := apply(U, u -> flatten entries(transpose inverse(A ** QQ) * transpose matrix {u}));
      U' = apply(U', u -> apply(u, a -> lift(a, ZZ)));
      b' := apply(#U, k -> b#k - first flatten entries(matrix {U'#k} * t));
      (V', U', b'));
  A = matrix {{2,1},{1,1}};
  t = matrix {{3},{-2}};
  H = latticePolytopeIsomorphism(square, affineImageOf(square, A, t));
  assert(H =!= null and abs det H#"matrix" == 1 and H#"translation" != 0)
  -- the square and the rectangle [0,2] x [0,1] are not isomorphic
  rectangle = ({{0,0},{2,0},{0,1},{2,1}}, {{1,0},{0,1},{-1,0},{0,-1}}, {0,0,2,1});
  assert(latticePolytopeIsomorphism(square, rectangle) === null)

  -- 4. isomorphism and isIsomorphic of reflexive polytopes
  Q = Qs#5;
  Q' = imageOf(Q, g);
  M = isomorphism(Q, Q');
  assert(instance(M, Matrix) and abs det M == 1 and maps(M, Q, Q'))
  assert(isIsomorphic(Q, Q') and isIsomorphic(Q', Q))
  -- all the isomorphisms Q -> Q' are M * A, for A in automorphisms Q
  isos = apply(automorphisms Q, A -> M * A);
  assert(#unique isos == automorphismGroupOrder Q and all(isos, N -> maps(N, Q, Q')))
  -- isomorphism(Q, Q) is an automorphism of Q
  assert member(isomorphism(Q, Q), automorphisms Q)
  -- Q' made from a Polyhedron (its polar vertices are not known yet)
  assert isIsomorphic(Q, reflexivePolytope polytope Q')
  -- not isomorphic
  assert(isomorphism(Qs#0, Qs#1) === null and not isIsomorphic(Qs#0, Qs#1))
  assert not isIsomorphic(Qs#0, polar Qs#0)
///

TEST /// -- isWellDefined ReflexivePolytope, and isWellDefined(Q, CachedData)
  tope = KSEntry "4 9  M:22 9 N:14 8 H:10,18 [-16] id:0
         1   0   1   0   2   0  -2  -2  -2
         0   1   0   0  -1   1   1  -1   1
         0   0   2   0   1   1  -3  -1  -4
         0   0   0   1   1   1  -1  -1  -2";
  Q = reflexivePolytope tope;
  V = vertices Q;
  W = entries transpose matrix tope; -- the polar vertices
  assert isWellDefined Q
  assert isWellDefined(Q, CachedData)
  assert(keys Q.cache === {}) -- the checks leave the cache alone
  -- the vertices and the facet normals may be in any order
  assert isWellDefined reflexivePolytope(reverse V, W)
  assert isWellDefined polar Q
  assert isWellDefined reflexivePolytope polytope Q
  -- bad input data
  assert not isWellDefined reflexivePolytope(V, drop(W, 1)) -- a polar vertex is missing
  assert not isWellDefined reflexivePolytope(V, append(drop(W, 1), 2 * W#0)) -- a wrong polar vertex
  assert not isWellDefined reflexivePolytope(append(drop(V, 1), 2 * V#0), W) -- a wrong vertex
  assert not isWellDefined reflexivePolytope(V, ID => "a")
  assert not isWellDefined new ReflexivePolytope from {symbol cache => new CacheTable, "vertices" => V, "id" => 0} -- no facet normals
  assert not isWellDefined new ReflexivePolytope from {symbol cache => new CacheTable, "vertices" => V, "facetNormals" => W, "id" => 0, "h11" => 2}
  -- a non-vertex point among the vertices: the polygon with vertices (1,0), (0,1), (-1,-1)
  assert isWellDefined reflexivePolytope({{1,0},{0,1},{-1,-1}}, {{-1,-1},{2,-1},{-1,2}})
  assert not isWellDefined reflexivePolytope({{1,0},{0,1},{-1,-1},{0,0}}, {{-1,-1},{2,-1},{-1,2}})
  assert not isWellDefined reflexivePolytope({{2,0},{0,2},{-2,-2}}, {{-1,-1},{2,-1},{-1,2}}) -- not reflexive
  -- cached data: checked only with CachedData
  Q1 = reflexivePolytope dump Q;
  annotatedFaces Q1;
  assert isWellDefined(Q1, CachedData)
  Q1.cache#"faceDimensions" = reverse Q1.cache#"faceDimensions";
  assert isWellDefined Q1
  assert not isWellDefined(Q1, CachedData)
  Q2 = reflexivePolytope(V, W);
  latticePoints Q2;
  Q2.cache#"minimalFaces" = reverse Q2.cache#"minimalFaces";
  assert not isWellDefined(Q2, CachedData)
  -- only CachedData is accepted as the second argument
  assert try (isWellDefined(Q, Limit); false) else true
  -- isReflexive: whether vertices Q and facetNormals Q are the vertices and facet normals of a
  -- reflexive polytope, all facets having height 1 (no Polyhedra; the cache is not changed)
  -- mk(V, W): the object with vertices V and facet normals W, without any checks
  mk = (V, W) -> new ReflexivePolytope from {symbol cache => new CacheTable, "vertices" => V, "facetNormals" => W, "id" => 0};
  Q3 = mk(V, W);
  assert(isReflexive Q3 and keys Q3.cache === {})
  assert isReflexive reflexivePolytope polytope Q
  T = {{-1,-1},{2,-1},{-1,2}}; -- the facet normals of the triangle (1,0), (0,1), (-1,-1)
  assert isReflexive mk({{1,0},{0,1},{-1,-1}}, T)
  assert not isReflexive mk({{2,0},{0,2},{-2,-2}}, T) -- the right normals, but all heights are 2
  assert not isReflexive mk({{1,0},{0,1},{-1,-1}}, drop(T, 1)) -- a facet normal is missing
  assert not isReflexive mk({{1,0},{0,1},{1,1}}, T) -- the origin is not inside
  assert not isReflexive mk({{1,0},{0,1},{-1,-1},{0,0}}, T) -- a point that is not a vertex
  assert not isReflexive mk({{1,0,0},{0,1,0},{-1,-1,0}}, {{-1,-1,0},{2,-1,0},{-1,2,0}}) -- not full dimensional
///
