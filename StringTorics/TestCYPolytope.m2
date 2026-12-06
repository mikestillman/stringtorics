-*
  restart
  needsPackage "StringTorics"
*-
/// -- MES: In process (chosen by opus 5.5) -- test of: simplexes and polar dual simplexes
  debug needsPackage "StringTorics"

  simplexVerts = d -> append(entries id_(ZZ^d), toList(d:-1));
  dualSimplexVerts = d -> entries transpose lift(vertices polar convexHull transpose matrix simplexVerts d, ZZ)

  -- Creation of CYPolytopeNew's for simplices and dual simplices.
  set1 = hashTable for d from 1 to 9 list elapsedTime d => simplexVerts d
  set2 = hashTable for d from 1 to 9 list elapsedTime d => dualSimplexVerts d

  simp1 = hashTable for d from 1 to 9 list elapsedTime d => cyPolytopeNew set1#d
  simp2 = hashTable for d from 1 to 9 list elapsedTime d => cyPolytopeNew set2#d

  for d from 1 to 9 list elapsedTime vertices simp1#d
  for d from 1 to 9 list elapsedTime vertices simp2#d

  for d from 1 to 9 list elapsedTime halfspaces simp1#d
  for d from 1 to 9 list elapsedTime halfspaces simp2#d

  for d from 1 to 9 list elapsedTime dim simp1#d
  for d from 1 to 9 list elapsedTime dim simp2#d
  
  
  -- the old `latticePoints` code is way slow: `# latticePoints set2#8` takes 225 sec.
  -- before changing old lattice point code.
  for d from 1 to 9 list elapsedTime numcols latticePoints simp1#d
  for d from 1 to 9 list elapsedTime numcols latticePoints simp2#d

  -- This one is pretty slow...
  for d from 8 to 8 list elapsedTime latticePointListNew simp1#d
  for d from 8 to 8 list elapsedTime latticePointListNew simp2#d;

  polyt1 = hashTable for d from 1 to 9 list d => elapsedTime polytope simp1#d
  polyt2 = hashTable for d from 1 to 9 list d => elapsedTime polytope simp2#d

  -- list of all faces isn't fast, but at d=9, still under a second (.83 sec simp1#9, .89 sec sim2#9))
  polyt1 = hashTable for d from 1 to 9 list d => elapsedTime faces polytope simp1#d;
  polyt2 = hashTable for d from 1 to 9 list d => elapsedTime faces polytope simp2#d;

  -- the main time in heere appears to be in `faces Polyhedron`.  Can we speed that up?
  -- TODO: I want this associated to the CYPolytopeNew, I think...  for example, for:
  -- BUG: these are not necessarily for the order of vertices in the CYPolytopeNew
  hashTable for d from 1 to 9 list d => elapsedTime faceDimensionHash polytope simp1#d;
  hashTable for d from 1 to 9 list d => elapsedTime faceDimensionHash polytope simp2#d;

  -- the following is just an indication for amount of time it takes to do `vertices` for Polyhedron.
  polytp1 = hashTable for d from 1 to 9 list d => elapsedTime polytope(simp1#d, "M")
  polytp2 = hashTable for d from 1 to 9 list d => elapsedTime polytope(simp2#d, "M")
  for d from 1 to 9 list elapsedTime vertices polytp1#d
  for d from 1 to 9 list elapsedTime vertices polytp2#d

  faceDimensions simp2#3
  latticePoints simp2#3
  -- The key thing to speed up, or determine exactly what we need: where the lattice points sit.
  -- This seems to take real time.

  -- automorphisms.  This is slow in higher dimension (simp1#6: 2.5 sec)
  -- TODO: speed this up?  Do we need it for larger dimensions?
  for d from 1 to 9 list print (elapsedTime # automorphisms simp1#d);
  for d from 1 to 6 list print (elapsedTime # automorphisms simp2#d); -- simp2#5: 2.7 sec

  -- elapsedTime boundedLatticePoints(A,b, Bound => max flatten entries vP, Limit => 10000000, NodeLimit => 10000000);

///


-*
  restart
  needsPackage "StringTorics"
*-
/// -- test of larger examples in KreuzerSkarke, dim=3
  debug needsPackage "StringTorics"

  eg1 = KSEntry "4 9  M:68 9 N:341 9 H:250,46 [408] id:96
    1    0    0    0  -21  -39  -43  -49  -63
    0    1    0    0  -13  -26  -28  -32  -42
    0    0    1    0   -6  -10  -12  -14  -18
    0    0    0    1   -1   -2   -2   -2   -2"
  eg2 = KSEntry "4 10  M:68 10 N:342 10 H:250,46 [408] id:97
    1    0    0    0  -19   -1   -3   -4   -4  -25
    0    1    0    0  -13    0   -1   -1   -2  -16
    0    0    1    0   -5    0   -1   -2   -1   -8
    0    0    0    1   -1    1    2    2    2    2"
  eg3 = KSEntry "4 11  M:68 11 N:346 11 H:250,46 [408] id:98
    1    0    0    0  -19   -1  -21   -3   -5   -8  -17
    0    1    0    0  -13    0  -14   -1   -2   -4  -10
    0    0    1    0   -5    0   -6   -1   -2   -3   -6
    0    0    0    1   -1    1    0    2    2    4    4"
  eg4 = KSEntry "4 11  M:68 11 N:346 11 H:250,46 [408] id:99
    1    0    0    0  -19   -1  -21   -3   -5   -6  -16
    0    1    0    0  -13    0  -14   -1   -2   -3   -9
    0    0    1    0   -5    0   -6   -1   -2   -2   -6
    0    0    0    1   -1    1    0    2    2    3    5"

  eg300a = KSEntry "4 9  M:26 9 N:415 10 H:300,14 [572] id:0
    1    0    0   -7    0  -23   -1   -3   -7
    0    1    0   -4    0  -15   -1   -2   -5
    0    0    1   -2    0   -6    0   -1   -2
    0    0    0    0    1   -1    1    1    1"
  eg300b = KSEntry "4 9  M:27 9 N:411 9 H:300,14 [572] id:1
    1    0    0   -3    0  -23   -1   -3   -7
    0    1    0   -1    0  -15   -1   -2   -5
    0    0    1   -1    0   -6    0   -1   -2
    0    0    0    0    1   -1    1    1    1"

  eg491 = KSEntry "4 5  M:26 5 N:680 5 H:491,11 [960] id:0
    1    0    0    0  -42
    0    1    0    0  -28
    0    0    1    0  -12
    0    0    0    1   -1"

  set1 = {eg1, eg2, eg3, eg4, eg300a, eg300b, eg491}

  polys = for ks in set1 list elapsedTime cyPolytopeNew ks;

  for p in polys list elapsedTime vertices p
  for p in polys list elapsedTime polar p;
  for p in polys list elapsedTime dim p;
  for p in polys list elapsedTime numcols latticePoints p
  for p in polys list elapsedTime faces polytope p; -- < .02 each, not so bad.
  for p in polys list elapsedTime faces polar polytope p; -- < .09 sec each
  for p in polys list elapsedTime annotatedFaces p; -- expensive: over .33 seconds each
  for p in polys list elapsedTime hh^(2,1) p -- not fast, almost all of cost is in annotatedFaces.
  for p in polys list elapsedTime # automorphisms p -- none have automorphisms, I guess.  When alot, it takes a lot longer.
  for p in polys list elapsedTime isFavorable p -- 
  for p in polys list elapsedTime isFavorable polar p -- 
  
///

-*
  restart
  needsPackage "StringTorics"
*-
"TEST" -- add back in when CYPolytopeNew is incorporated.
/// -- test of weight systems of larger dimension
  debug needsPackage "StringTorics"
  eg1 = {8,1,1,1,1,2,2}
  eg2 = {40,5,6,7,7,7,8}
  set5 = {eg1, eg2}

  polys5 = for ws in set5 list elapsedTime cyPolytopeNew palpNVertices ws;

  for p in polys5 list elapsedTime dim p
  for p in polys5 list elapsedTime vertices p
  for p in polys5 list elapsedTime polar p;

  for p in polys5 list elapsedTime numcols latticePoints p
  for p in polys5 list elapsedTime faces polytope p; -- < .09 each, not so bad yet
  for p in polys5 list elapsedTime faces polar polytope p; -- < .09 sec each
  for p in polys5 list elapsedTime annotatedFaces p; -- expensive: over .33 seconds each

  for p in polys5 list elapsedTime faceDimensionHash polytope p; -- < .09 each, not so bad yet
  for p in polys5 list elapsedTime faceDimensions p; 


  for p in polys5 list elapsedTime hh^(2,1) p -- not fast, almost all of cost is in annotatedFaces.
  for p in polys5 list elapsedTime # automorphisms p -- none have automorphisms, I guess.  When alot, it takes a lot longer.
  for p in polys5 list elapsedTime isFavorable p -- 
  for p in polys5 list elapsedTime isFavorable polar p -- 

  ws = weightSystem{50, 1, 1, 1, 2, 4, 16, 25}
  palpNefPartitions(ws, 3)
  elapsedTime wss = weightSystems(6, Degrees => 50, Reflexive => true); -- 3.3 sec, 874 of these.
  for w in wss list (
      elapsedTime n := palpNefPartitions(w, 3);
      if #n#"Partitions" > 0 then print n#"Partitions";
      w => n)
  Q = cyPolytopeNew palpNVertices ws

  elapsedTime dim Q
  elapsedTime vertices Q
  Q' = elapsedTime polar Q

  elapsedTime latticePointList polytope Q
  elapsedTime latticePointList polytope Q'; -- 62495 lattice points
  elapsedTime latticePoints Q';

  vQ = matrix vertices Q
  vQ' = transpose matrix vertices Q'  
  vQ * vQ'  
  elapsedTime annotatedFaces Q -- quite long, due to latticePoints...
  


  -- bench("ws 5D {1,1,1,1,2,2}", () -> reflexivePolytope palpNVertices {8,1,1,1,1,2,2});
  -- bench("ws 5D {40,5,6,7,7,7,8}", () -> reflexivePolytope palpNVertices {40,5,6,7,7,7,8});
///



-*
  restart
  needsPackage "StringTorics"
*-
/// -- test of: reflexivePolytope, polar.
  -- this example is from this:
  tope = KSEntry "4 6  M:57 6 N:9 8 H:4,52 [-96] id:40
    1   -1    1    1    1   -3
    0    0    2    2    2   -6
    0    0    0    4    0   -4
    0    0    0    0    4   -4
  "

  -- method #1 from a list
  verts = {{-1, 0, 0, 0}, {-1, 0, 0, 1}, {-1, 0, 1, 0},
      {-1, 2, -1, -1}, {1, -1, 0, 0}, {1, -1, 0, 1},
      {1, -1, 1, 0}, {1, 1, -1, -1}}
  Q = reflexivePolytope(verts, ID => 40) -- from h11=4, id=40 Kreuzer Skarke
  assert isReflexive polytope Q
  assert isWellDefined Q

  -- method #2 from a matrix
  Q2 = reflexivePolytope(transpose matrix verts, ID => 40)
  assert isWellDefined Q2
  assert(Q2 === Q)
  Q2.cache === Q.cache -- this should be false?  Here is the actual check:
  assert not (hashTable pairs Q2.cache === hashTable pairs Q.cache)
  assert(vertices Q === vertices Q2)

  -- method #3: using polar
  Q' = polar Q -- It should be that Q stashes Q' (and vice versa?)
  Q3 = polar Q'
  isWellDefined Q3
  assert(Q3 === Q)
  hashTable pairs Q.cache === hashTable pairs Q3.cache
  -- TODO: Q' only stashes the polytope object, not the ReflexivePolytope object.
  --   fix this.

  -- method #4: using a Polyhedron object
  P4 = convexHull transpose matrix verts
  Q4 = reflexivePolytope(P4, ID => 40)
  isWellDefined Q4
  assert(Q4 === Q)

  -- method #5: Using Kreuzer-Skarke database
  Q5 = reflexivePolytope tope -- takes ID from tope.
  isWellDefined Q5
  assert(Q5 === Q)
///

-*
  restart
  needsPackage "StringTorics"
*-
/// -- test of: dump, reflexivePolytope String (inverses of each other
  -- this example is from this:
  verts = {{-1, 0, 0, 0}, {-1, 0, 0, 1}, {-1, 0, 1, 0},
      {-1, 2, -1, -1}, {1, -1, 0, 0}, {1, -1, 0, 1},
      {1, -1, 1, 0}, {1, 1, -1, -1}}
  Q = reflexivePolytope(verts, ID => 40) -- from h11=4, id=40 Kreuzer Skarke
  assert isWellDefined Q

  computeBasics Q
  str = dump Q
  Q2 = reflexivePolytope str
  assert(Q === Q2)
  str2 = dump Q2
  assert(str === str2)
///  

-*
  restart
  needsPackage "StringTorics"
*-
/// -- test of: findAllFRVTs
  topes = kreuzerSkarke 5;
  tope = topes_101
  Q = reflexivePolytope tope
  tri = findOneFRST Q
  computeBasics Q
  elapsedTime # findAllFRSTs Q
  elapsedTime # findAllFRVTs Q
  tris = findAllFRVTs Q
  assert all(for t in tris list (
      V := normalToricVariety(rays Q, t);
      result := isWellDefined V;
      << result << endl;
      result
      ))
///

-*
  restart
  needsPackage "StringTorics"
*-
///
  --topes = kreuzerSkarke(5, Limit => 100)
  --tope = topes_55
  tope = KSEntry "4 11  M:48 11 N:10 8 H:5,41 [-72] id:55
   1   0   0   0  -3   3   1  -3  -4  -1  -4
   0   1   0   1   2  -4   0   2   3   0   3
   0   0   1   0  -1   2   0  -2  -2  -2  -2
   0   0   0   3   3  -6   2   2   4   2   5
  "
  Q = reflexivePolytope tope

  tri = findOneFRST Q

  --findOneFRVT Q -- WRONG!!

  elapsedTime ptris = findAllFRSTs Q; -- relatively expensive
  assert(#ptris == 18)
  for tri in ptris list (
      V := normalToricVariety(rays Q, tri);
      isWellDefined V and isProjective V
      )
  assert all(oo, x  -> x)
  
  vtris = sort findAllFRVTs Q;
  for tri in vtris list (
      V := normalToricVariety(rays Q, tri);
      isWellDefined V and isProjective V
      )
  tally oo -- 18 false, 121 true.
  assert all(oo, x  -> x)
  assert(#vtris == 103)
  assert(#ptris == 18)

  ---------------------------------------------------------
  -- Testing with vector triangulations
  -- Now let's try to maneuver in the space of triangulations
  -- starting with tri above.
  cQ = chirotope(transpose matrix rays Q, Homogenize => false)
  "topcomfoo.in" << toString cQ << endl << close
  ctris = for L in lines get ("!chiro2finetriangs <topcomfoo.in") list (
      matches := regex("\\{\\{[0-9,\\{\\}]*", L);
      if matches === null or #matches != 1 then error "my logic is wrong";
      value substring(matches_0, L)
      );
  ctris = sort for x in ctris list (x/sort//sort);
  #ctris == 139
  toList(set vtris + set ptris - set ctris) -- every one in vtris and ptris is in ctris.
  extras = toList (set ctris - (set vtris + set ptris))
  for tri in extras list (
      V := normalToricVariety(rays Q, tri);
      isWellDefined V and isProjective V
      )

  get "!chiro2circuits <topcomfoo.in"
  circuits cQ
  circs = flipCandidates(transpose matrix rays Q, tri)

  bistellarFlip(tri, circs_3)
  T = triangulation(transpose matrix rays Q, tri)
  flipCandidates(transpose matrix rays Q, tri)
  debugLevel = 1
  newtris = generateTriangulations(T, Limit => 200, Homogenize => false)
  newtris = generateTriangulations(transpose matrix rays Q, tri, Limit => 200, Homogenize => false)
  T = triangulation(transpose matrix rays Q, vtris_0)
  newtris = generateTriangulations(T, Homogenize => false)
  set(newtris/max) - set ptris
  set(newtris/max) - (set vtris + set ptris)
  set(newtris/max) - set ctris
  -- why do the others not show up?
  o28 - vtris
  
  for c in circs list (
      newtri := bistellarFlip(tri, c);
      if newtri === null then continue;
      {c, newtri}
      )
  #ptris
  vtris
  ctris
  -- end of testing with vector triangulations, etc
  ----------------------------------------------------------

  
  vtris = findAllSimplicialFans(transpose matrix rays Q);
  #vtris == 121
  ptris = sort for t in vtris list if isTriangulationOfPolytope(Q,t) then max t else continue;
  assert(tris1 === ptris)

  alltris = findAllSimplicialFans(transpose matrix rays Q, Fine => false);
  #alltris == 369
  allptris = sort for t in alltris list if isTriangulationOfPolytope(Q,t) then max t else continue; -- 30
  
  -- findAllFRSTs works as follows currently:
  -- 1. find all fine regular triangulations of the point set, including origin
  -- 2. take those that are star.  In this case, these are the ones that
  --    all subsets contain the last index.
  -- 3. remove the origin from each simplex.

  -- Another way: compute all vector triangulations
  tris = topcomAllTriangulations(transpose matrix rays Q, Homogenize => false, Fine => true); -- 121 of these
  #tris == 121
  
  topcomAllTriangulations(A1, Fine => true)

  elapsedTime findAllFRSTs Q;
  options  allTriangulations
  options topcomAllTriangulations
  A = transpose matrix rays Q
  topcomAllTriangulations A 
  topcomAllTriangulations(A, Fine => true)
  topcomAllTriangulations(A, Homogenize => false, Fine => true)

  dump Q
  
///


-*
  restart
  needsPackage "StringTorics"
*-
TEST ///
  --topes = kreuzerSkarke(10, Limit => 1000);
  -- this is topes_57 (which has interior facet lattice points).
  tope = KSEntry "4 11  M:29 11 N:17 10 H:10,22 [-24] id:57
     1   0   0   0   0   3   3  -1  -2  -3  -4
     0   1   0   0   1  -2  -3   2   2   0   1
     0   0   1   0   0  -1  -1  -1  -1   0   0
     0   0   0   1   1  -1  -1  -1  -1   1   1
  "  

  Q = reflexivePolytope tope

  -- we need to exert some care that
  -- vertices, latticePoints, rays, annotatedFaces all refer to the same indices!
  elapsedTime assert(
      latticePoints Q
      ===
      {{-1, -1, -1, 0}, {-1, -1, -1, 1}, {-1, -1, 0, 0}, {-1, 0, -1, -1},
          {0, -1, -1, 0}, {0, 0, -1, -1}, {0, 0, -1, 2}, {0, 0, 2, -1},
          {0, 1, -1, -1}, {1, 1, -1, 2}, {0, 0, 0, -1}, {0, 0, 0, 1},
          {0, 0, 1, -1}, {0, 0, 1, 0}, {0, 0, -1, 0}, {0, 0, -1, 1},
          {0, 0, 0, 0}}
      )
  elapsedTime assert(
      rays Q
      ===
      (latticePoints Q)_{0..13}
      )
  elapsedTime assert(
      vertices Q
      ===
      (latticePoints Q)_{0..9}
      )
  assert(faceDimensions Q
      ===
      {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 3, 3, 4}
      )
  assert(faceDimension(Q, 10) == 1)

  -- the following are cached and computed together
  -- degrees, basisIndices, toricBasisIndices
  elapsedTime degrees Q -- currently a bit expensive
  elapsedTime transpose matrix degrees Q
  assert(
      basisIndices Q
      ===
      {0, 2, 3, 6, 7, 8, 9, 11, 12, 13} -- depends on the search in computeGLSM (changed 2026-11-29)
      )

  -- the following are cached and computed together
  elapsedTime assert(hh^(1,1) Q == 10)
  assert(hh^(1,2) Q == 22)
  assert isFavorable Q

  -- the following are cached and computed together
  -- automorphisms, autPermutations
  -- TODO: add these back in
  elapsedTime automorphisms Q -- in this case, just the identity
  debug StringTorics
  elapsedTime automorphismsAsPermutations Q

  -- point and vector configurations
  -- TODO.
  -- elapsedTime findAllFRSTs Q; -- too many for this h11=9 example??
  -- options  allTriangulations
  -- options topcomAllTriangulations
  -- A = transpose matrix rays Q
  -- topcomAllTriangulations A -- 105
  -- topcomAllTriangulations(A, Fine => true) -- 75
  -- topcomAllTriangulations(A, Homogenize => false, Fine => true) -- 121
  -- dump Q
///

TEST /// -- computeGLSM (degrees Q).  See also the benchmarks after end, below.
  debug StringTorics
  checkGLSM = Q -> (
      -- properties that hold for any valid choice of the basis B = toricBasisIndices Q
      G := transpose matrix degrees Q; -- the GLSM charge matrix
      R := rays Q;
      F := faceDimensions Q;
      keep := for j from 0 to #R-1 list if F#j <= dim Q - 2 then j else continue;
      B := Q.cache#"toricBasisIndices";
      nonfavs := (findTwoFaceInteriorDivisors Q)/first;
      assert(G * matrix R_keep == 0);            -- rows of G are relations among the rays
      assert(rank G == numcols G - dim Q);       -- ... all of them
      assert(G_B == id_(ZZ^(numrows G)));        -- identity block on B (so G is a ZZ-basis)
      assert isSubset(nonfavs, B);               -- B contains the non-favorable divisors
      assert(#basisIndices Q == hh^(1,1) Q);
      true)
  -- h11 = 2: the rays span a sublattice of index 3; here |det D_B| = 1 means that
  -- the 4 rays not in B have |det| = 3
  Q = reflexivePolytope KSEntry "4 5  M:49 5 N:7 5 H:2,38 [-72] id:1
       1   0   2   5 -10
       0   1   2   8 -13
       0   0   3   3  -6
       0   0   0   9  -9"
  assert checkGLSM Q
  Q = reflexivePolytope KSEntry "4 9  M:22 9 N:14 8 H:10,18 [-16] id:0
       1   0   1   0   2   0  -2  -2  -2
       0   1   0   0  -1   1   1  -1   1
       0   0   2   0   1   1  -3  -1  -4
       0   0   0   1   1   1  -1  -1  -2"
  assert checkGLSM Q
  Q = reflexivePolytope KSEntry "4 6  M:11 6 N:31 7 H:30,6 [48] id:0
        1    0    0    0   -2    1
        0    1    0    0   -2    2
        0    0    1    1   -3    2
        0    0    0    2   -2    0" -- 5 non-favorable divisors
  assert checkGLSM Q
  -- h11 = 200: here the inverse (D_good)^-1 * D, used before 2026-11-29, took 30 s
  Q = reflexivePolytope KSEntry "4 9  M:25 9 N:265 9 H:200,14 [372] id:35
         1    0    0   -2    0   -8    0   -2  -10
         0    1    0   -2    0   -4    1    0   -4
         0    0    1   -1    0    2    1    2    4
         0    0    0    0    1   -1    1    1   -1"
  assert checkGLSM Q
  -- h11 = 10, non-favorable (divisors 10 and 11, each of genus 1): D_10 + D_11 is divisible
  -- by 2 in the class group, so no basis of it contains both, and basisIndices cannot be
  -- formed.  (The code before 2026-11-29 also gave an error here.)
  Q = reflexivePolytope KSEntry "4 7  M:23 7 N:13 6 H:10,22 [-24] id:6
         1   0   1   3  -2  -4  -5
         0   1   0   2  -1  -3  -2
         0   0   2   2  -2  -2  -4
         0   0   0   4   0  -4  -4"
  assert(try (degrees Q; false) else true)
  assert not Q.cache#?"glsm"
///

TEST ///
  ws = weightSystem{{40, 1, 1, 2, 3, 9, 12, 12}} -- is reflexive
  assert isWellDefined ws
  assert palpIsReflexive ws
  V = palpNVertices ws
  Q = reflexivePolytope(V, ID => 0)
  assert(dim Q === 6)
  assert isWellDefined Q
  Q' = polar Q -- TODO: ability to name it?
  assert isWellDefined Q'
  assert(Q'#"facetNormals" === vertices Q)
  assert(Q#"facetNormals" === vertices Q')
  assert(faceDimensions Q === splice{10:0, 3:1, 6})
  assert(#vertices Q === 10)
  assert(# latticePoints Q == 14)
  elapsedTime latticePoints Q'; -- not cheap!  Almost all of it goes to latticepoints:
  assert(# latticePoints Q' === 7256)
  assert(# vertices Q' === 25)

  faceDimension(Q, 10) -- TODO: do we really need this?
  Q1 = reflexivePolytope dump Q;
  assert(Q1 === Q)
  assert(sort keys Q1.cache === sort keys Q.cache)
  assert isWellDefined(Q1, CachedData)
  
  -- check some of this using Polyhedra
  -- P = polytope Q'
  -- numColumns vertices P == 25
  -- # vertices Q' === numColumns vertices P
  -- elapsedTime latticePoints P; -- 18 times slower than with Q', has same number 7256
///

TEST /// -- test of: findAllSimplicialFans (fans with the rays of a reflexive polytope)
  Q = reflexivePolytope KSEntry "4 12  M:69 12 N:8 7 H:3,57 [-108] id:7
   1   0   0   0   3  -3   3  -3  -1  -3   3  -3
   0   1   0   0   2   0   0  -2  -2  -3   0  -3
   0   0   1   0  -6   3  -3   6   4   7  -6   3
   0   0   0   1   2  -2   1  -3  -2  -3   4   1
  ";
  A = transpose matrix rays Q -- 7 rays in ZZ^4
  -- all simplicial fans, regular or not; with Fine => false some rays may be unused
  allFine = findAllSimplicialFans(A, RegularOnly => false);
  allFans = findAllSimplicialFans(A, Fine => false, RegularOnly => false);
  assert(#allFine == 12 and #allFans == 19)
  assert all(allFine, T -> sort unique flatten T == toList(0 .. numcols A - 1))
  assert isSubset(allFine/sort, allFans/sort)
  -- the regular ones (default: RegularOnly => true)
  regFine = findAllSimplicialFans A;
  regFans = findAllSimplicialFans(A, Fine => false);
  assert(#regFine == 10 and #regFans == 17)
  -- cross-check with TOPCOM's regularity test (an independent implementation)
  isReg = T -> topcomIsRegularTriangulation(A, T, Homogenize => false);
  assert(sort(regFans/sort) == sort select(allFans/sort, isReg))
  assert(sort(regFine/sort) == sort select(allFine/sort, isReg))
  -- each regular fan is a complete, projective toric variety
  assert all(regFine, T -> (X := normalToricVariety(rays Q, T); isWellDefined X and isComplete X))
///

TEST /// -- test of: normalToricVariety CalabiYauInToric when the class group has torsion
  debug StringTorics -- for classMapFromGLSM
  -- h11 = 3, id 0: the rays do not span the lattice, so the class group is ZZ/2 + ZZ^3
  Q = reflexivePolytope KSEntry "4 5  M:53 5 N:9 5 H:3,43 [-80] id:0
   1   0   2   4 -10
   0   1   3   5  -9
   0   0   4   0  -4
   0   0   0   8  -8
  ";
  T = first findAllFRSTs Q;
  X = calabiYau(Q, T);
  V = ambient X; -- used to fail: the GLSM alone was passed as the class map
  assert isWellDefined V
  assert(prune classGroup V == cokernel matrix{{2},{0},{0},{0}})
  -- the class map: kernel = span of the coordinate rows of the rays; free part = the GLSM
  W = matrix fromWDivToCl V;
  R = transpose matrix rays Q;
  assert(image transpose R == image gens ker map(classGroup V, ZZ^(numcols R), W))
  assert(W^{1,2,3} == transpose matrix degrees Q) -- row 0 is the torsion coordinate
  assert(hh^(1,1) X == 3 and hh^(1,2) X == 43)
  -- free class group: classMapFromGLSM is the GLSM itself
  Q1 = reflexivePolytope KSEntry "4 5  M:48 5 N:8 5 H:3,45 [-84] id:1
   1   0   2   4  -8
   0   1   5   3  -9
   0   0   6   0  -6
   0   0   0   6  -6
  ";
  G1 = transpose matrix degrees Q1;
  assert(classMapFromGLSM(rays Q1, G1) === G1)
///
TEST /// -- test of: raysMatrix, allPointsMatrix, triangulation CalabiYauInToric
  debug StringTorics -- for raysMatrix, allPointsMatrix
  -- h11 = 3: 7 rays, and one lattice point interior to a facet
  Q = reflexivePolytope {{-1, -1, 1, 1}, {-1, -1, 1, 2}, {-1, -1, 3, 1}, {-1, 7, -5, -4}, {1, -1, 0, 0}};
  A = raysMatrix Q;
  B = allPointsMatrix Q;
  assert(A === raysMatrix Q and B === allPointsMatrix Q) -- made once
  assert(A == transpose matrix rays Q)
  assert(B == transpose matrix rays(Q, InteriorFacets => true))
  assert(numcols A == 7 and numcols B == 8)
  assert(B_{0..6} == A) -- the rays come first: cone lists mean the same on both
  -- triangulation X: the fan of X, on raysMatrix Q (used to fail)
  T = findOneFRST Q;
  assert(instance(T, Triangulation) and matrix T === A)
  X = calabiYau(Q, T);
  TX = triangulation X;
  assert(TX === T and max X == max T) -- calabiYau(Q, T) keeps T
  X1 = calabiYau(Q, max T); -- the List version: triangulation X1 is made on demand
  TX1 = triangulation X1;
  assert(matrix TX1 === A and max TX1 == max T)
  assert(TX1 === triangulation X1) -- cached
  T2 = triangulation(transpose matrix rays Q, max T); -- an equal, but different, matrix
  assert(matrix triangulation calabiYau(Q, T2) === A)
  assert(try (calabiYau(Q, triangulation(B, max T)); false) else true) -- wrong configuration
  assert(max triangulation makeCY Q == max T)
  -- findAllFRSTs Q: Triangulations on raysMatrix Q, cached in Q, not written by dump
  Ts = findAllFRSTs Q;
  assert(Ts === findAllFRSTs Q)
  assert all(Ts, T -> matrix T === A)
  assert(apply(Ts, max) == sort apply(Ts, max))
  assert(member(max T, apply(Ts, max)))
  assert(not match("FRST|triangulations", dump Q))
  Q2 = reflexivePolytope dump Q;
  assert(apply(findAllFRSTs Q2, max) == apply(Ts, max))
  -- older records with triangulations still read (those lines are ignored)
  Q3 = reflexivePolytope(dump Q | "  allFRSTs:true\n  ptriangulations:{{{0,1,2,3}}}\n");
  assert(Q3 === Q and not Q3.cache#?"FRSTs")
  assert isWellDefined TX
  assert refinesFaceFan TX
  -- the same fan on all points: not fine there (the facet point is unused), same answers
  TB = triangulation(B, max X);
  assert(isWellDefined TB and refinesFaceFan TB and isRegularTriangulation TB and not isFine TB)
  -- no points interior to facets: the two matrices are the same object
  Q1 = reflexivePolytope KSEntry "4 5  M:48 5 N:8 5 H:3,45 [-84] id:1
   1   0   2   4  -8
   0   1   5   3  -9
   0   0   6   0  -6
   0   0   0   6  -6
  ";
  assert(allPointsMatrix Q1 === raysMatrix Q1)
///
end--

---------------------------------------------------------------------------
-- Benchmarks for computeGLSM, i.e. degrees Q (which also sets basisIndices and
-- toricBasisIndices), on Kreuzer-Skarke polytopes (#0, #1, ... of kreuzerSkarke(h11)).
-- rays Q is timed separately first (it is a separate item to speed up).
-- Times with M2 1.26.11.  Before 2026-11-29, the search for B in computeGLSM dominated;
-- now it uses 4x4 determinants (findUnimodularComplement), and a 4x4 inverse for the GLSM.
-- Move cases into TEST blocks once they are fast.
-- The times for degrees Q are after rays Q (so they do not include it).
-- Run by hand:
restart
needsPackage "StringTorics"
debug StringTorics
checkGLSM = Q -> (
      -- properties that hold for any valid choice of the basis B = toricBasisIndices Q
      G := transpose matrix degrees Q; -- the GLSM charge matrix
      R := rays Q;
      F := faceDimensions Q;
      keep := for j from 0 to #R-1 list if F#j <= dim Q - 2 then j else continue;
      B := Q.cache#"toricBasisIndices";
      nonfavs := (findTwoFaceInteriorDivisors Q)/first;
      assert(G * matrix R_keep == 0);            -- rows of G are relations among the rays
      assert(rank G == numcols G - dim Q);       -- ... all of them
      assert(G_B == id_(ZZ^(numrows G)));        -- identity block on B (so G is a ZZ-basis)
      assert isSubset(nonfavs, B);               -- B contains the non-favorable divisors
      assert(#basisIndices Q == hh^(1,1) Q);
      true)

-- h11 = 10, #0: degrees Q now takes 0.07 s; before 2026-11-29: 0.14 s
Q = reflexivePolytope KSEntry "4 9  M:22 9 N:14 8 H:10,18 [-16] id:0
       1   0   1   0   2   0  -2  -2  -2
       0   1   0   0  -1   1   1  -1   1
       0   0   2   0   1   1  -3  -1  -4
       0   0   0   1   1   1  -1  -1  -2"
elapsedTime rays Q;
elapsedTime degrees Q;
checkGLSM Q

-- h11 = 30, #0: degrees Q now takes 0.05 s; before 2026-11-29: 0.14 s; 5 non-favorable divisors
Q = reflexivePolytope KSEntry "4 6  M:11 6 N:31 7 H:30,6 [48] id:0
        1    0    0    0   -2    1
        0    1    0    0   -2    2
        0    0    1    1   -3    2
        0    0    0    2   -2    0"
elapsedTime rays Q;
elapsedTime degrees Q;
checkGLSM Q

-- h11 = 50, #0: degrees Q now takes 0.09 s; before 2026-11-29: 2.4 s
Q = reflexivePolytope KSEntry "4 7  M:9 7 N:58 11 H:50,4 [92] id:0
        1    0   -1    0   -2    0    1
        0    1    1    0    0    0   -2
        0    0    0    1   -1    0   -1
        0    0    0    0    0    1   -1"
elapsedTime rays Q;
elapsedTime degrees Q;
checkGLSM Q

-- h11 = 50, #2: degrees Q now takes 0.11 s; before 2026-11-29: 5.7 s
Q = reflexivePolytope KSEntry "4 7  M:10 7 N:57 13 H:50,5 [90] id:2
        1    0    0    0    0   -1   -1
        0    1    0    0    0   -1   -1
        0    0    1    0   -1   -1    2
        0    0    0    1   -1    0    0"
elapsedTime rays Q;
elapsedTime degrees Q;
checkGLSM Q

-- h11 = 75, #1: degrees Q now takes 0.05 s; before 2026-11-29: 68 s
Q = reflexivePolytope KSEntry "4 5  M:9 5 N:101 5 H:75,3 [144] id:1
        1    0    0    1   -9
        0    1    0    1   -5
        0    0    1    1   -3
        0    0    0    2   -2"
elapsedTime rays Q;
elapsedTime degrees Q;
checkGLSM Q

-- h11 = 100, #0: degrees Q now takes 0.09 s; before 2026-11-29: over 100 s
Q = reflexivePolytope KSEntry "4 6  M:9 6 N:129 9 H:100,4 [192] id:0
        1    0    0    0   -3   -1
        0    1    0    0   -1   -1
        0    0    1    0   -1    1
        0    0    0    1   -1    1"
elapsedTime rays Q;
elapsedTime degrees Q;
checkGLSM Q

-- h11 = 150, #0: degrees Q now takes 0.09 s; before 2026-11-29: not timed (over 100 s expected); 14 non-favorable divisors
Q = reflexivePolytope KSEntry "4 6  M:15 6 N:185 6 H:150,6 [288] id:0
        1    0    0    0    6  -15
        0    1    0    0    4  -10
        0    0    1    0    2   -2
        0    0    0    1    1   -2"
elapsedTime rays Q;
elapsedTime degrees Q;
checkGLSM Q

-- h11 = 200, #0: degrees Q now takes 0.16 s; before 2026-11-29: not timed (over 100 s expected)
Q = reflexivePolytope KSEntry "4 8  M:22 8 N:272 9 H:200,12 [376] id:0
        1    0    0   -8    0  -12   -5   -3
        0    1    0   -5    0   -8   -3   -2
        0    0    1   -2    0   -2   -2   -2
        0    0    0    0    1   -1    1    2"
elapsedTime rays Q;
elapsedTime degrees Q;
checkGLSM Q

-- h11 = 200, id:35: degrees Q now takes 0.17 s; with (D_good)^-1 * D it took 34 s
Q = reflexivePolytope KSEntry "4 9  M:25 9 N:265 9 H:200,14 [372] id:35
           1    0    0   -2    0   -8    0   -2  -10
           0    1    0   -2    0   -4    1    0   -4
           0    0    1   -1    0    2    1    2    4
           0    0    0    0    1   -1    1    1   -1"
elapsedTime rays Q;
elapsedTime degrees Q;
checkGLSM Q

-- h11 = 300, #0: degrees Q now takes 0.24 s; before 2026-11-29: not timed (over 100 s expected)
Q = reflexivePolytope KSEntry "4 9  M:26 9 N:415 10 H:300,14 [572] id:0
        1    0    0   -7    0  -23   -1   -3   -7
        0    1    0   -4    0  -15   -1   -2   -5
        0    0    1   -2    0   -6    0   -1   -2
        0    0    0    0    1   -1    1    1    1"
elapsedTime rays Q;
elapsedTime degrees Q;
checkGLSM Q

-- h11 = 491, #0: degrees Q now takes 0.20 s; before 2026-11-29: not timed (over 100 s expected); rays Q takes about 0.33 s
Q = reflexivePolytope KSEntry "4 5  M:26 5 N:680 5 H:491,11 [960] id:0
        1    0    0    0  -42
        0    1    0    0  -28
        0    0    1    0  -12
        0    0    0    1   -1"
elapsedTime rays Q;
elapsedTime degrees Q;
checkGLSM Q
---------------------------------------------------------------------------
-- We want ReflexivePolytope's to be easy to construct in dimensions up to 6, 7, 8...
Q = reflexive KSEntry "4 8  M:10 8 N:55 15 H:50,5 [90]
    1    0    0   -1    1   -1    0    2
    0    1    0    0   -1    0    0   -1
    0    0    1   -1    1    1    0    0
    0    0    0    0    0    0    1   -1"
degrees Q

Q = reflexive KSEntry"4 6  M:11 6 N:119 7 H:100,4 [192]
    1    0    0   -3    0   -4
    0    1    0   -2    0    0
    0    0    1    0    0   -2
    0    0    0    0    1   -1"
elapsedTime degrees Q -- 133 sec.  90 x 94...  IMPROVE!

-- TODO: reflexive should take a WeightSystem...

methods weightSystems
ws5 = weightSystems(5, Degrees => 40, Reflexive => true);
Q = reflexive palpNVertices {40, 5, 6, 7, 7, 7, 8}
dim Q
vertices Q
latticePoints Q
faceDimensions Q
degrees Q
basisIndices Q
