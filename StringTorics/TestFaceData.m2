-- Tests for FaceData.m2 (reflexiveFaceData)

-*
  restart
  debug needsPackage "StringTorics"
*-

TEST /// -- reflexiveFaceData agrees with latticePoints, faceDimensions, annotatedFaces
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
      assert(H#"lattice points" === latticePoints Q);
      assert(H#"face dimensions" === faceDimensions Q);
      assert(H#"annotated faces" === annotatedFaces Q);
      -- each lattice point lies in the relative interior of its minimal face
      A := hashTable apply(H#"annotated faces", a -> a#1 => a);
      assert all(#H#"lattice points", j -> (a := A#(H#"minimal faces"#j); a#0 == H#"face dimensions"#j and member(j, a#2)));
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
  LP0 = H0#"lattice points"; LP = H#"lattice points";
  assert(take(LP, #V) === V) -- the vertices come first, in the given order
  assert(set LP === set LP0)
  assert(drop(LP, #V) === drop(LP0, #V)) -- the other points are in the same order
  -- relabel the default face data, and compare
  -- vmap: index in vertices Q => index in V
  vmap = hashTable apply(#V, i -> i => position(V, v -> v == (vertices Q)#i));
  lpPos = hashTable apply(#LP, j -> LP#j => j);
  lmap = j -> lpPos#(LP0#j);
  relabeled = sort apply(H0#"annotated faces", a -> {a#0, sort apply(a#1, i -> vmap#i), sort apply(a#2, lmap), a#3, a#4});
  assert(H#"annotated faces" === relabeled)
  assert(H#"face dimensions" === apply(LP, p -> (H0#"face dimensions")#(position(LP0, q -> q == p))))
///
