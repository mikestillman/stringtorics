-- Face data of a reflexive polytope, computed from two incidence matrices.
-- (2026-11-29) Intended to replace, after testing, the computations of latticePoints,
-- faceDimensions and annotatedFaces for a ReflexivePolytope (ReflexivePolytopes.m2,
-- MyPolyhedra.m2), which locate each lattice point and each face separately.
--
-- Notation: P (in N) is a reflexive polytope with vertices v_0..v_(r-1), and P* (in M) is its
-- polar, with vertices w_0..w_(s-1).  Since P is reflexive, the facets of P are exactly
--   {x in P | <w_k, x> = -1},  k = 0..s-1,
-- and the facets of P* are {m in P* | <m, v_i> = -1}.  A face of P is given by its sorted
-- list of vertex indices f; its "facet set" is the set of k with <w_k, v_i> = -1 for all i in f,
-- and its dual face (a face of P*) is that facet set, as a list of vertex indices of P*.
--
-- Design goals and plans (Mike, 2026-11-29):
--   * This file is to hold all of this code, and is NOT to use the Polyhedra package.
--     (For now reflexiveFaceData still calls convexHull and polar; to be replaced, below.)
--   * The results will be copied from the returned HashTable into the cache of a
--     ReflexivePolytope, e.g. Q.cache#"polar vertices", Q.cache#"lattice points", ...;
--     so the keys should be chosen with that in mind.
--   * Polar vertices without Polyhedra: for a reflexive P with vertices v_i, the vertices of
--     P* are w/c for the extreme rays (w, c) of {y | <y, (v_i, 1)> >= 0 for all i}, computed
--     by rawFourierMotzkin (libnormaliz) on the matrix with rows -(v_i, 1); P is reflexive
--     iff c > 0 and c divides w for every ray.  About 20 times faster than Polyhedra (2026-11-29;
--     a scratch version is polarVerticesFM in /tmp/glsmprof/polarfm.m2).  Add exact checks of
--     the result (w integral, <w, v_i> >= -1, the tight vertices of each facet of full rank,
--     maybe: each ridge in exactly 2 facets), since normaliz (without BigInt) can return wrong
--     extreme rays when intermediate values overflow 64 bits.
--   * A core function taking both vertex lists (V, W), so that known data is not recomputed:
--     reflexiveFaceData V computes W; a variant computes V from W (natural for Kreuzer-Skarke
--     entries, which give the vertices of the polar).  On the 15 polytopes topes400to491
--     (h11 404..491) this took 0.056 s each, vs. 0.42 s for reflexivePolytope + latticePoints
--     + faceDimensions + annotatedFaces, with identical results.
--   * Arbitrary orders of all the lattice points (not only of the vertices), probably as a
--     permutation applied to the returned data afterwards.
--   * Possible generalization to lattice polytopes that are not reflexive: describe P by its
--     facets <u_k, x> >= -b_k (u_k primitive, b_k integer; reflexive iff all b_k = 1), and test
--     incidence by <u_k, x> = -b_k.  Faces, face dimensions, lattice points on and interior to
--     faces all work as before (normaliz with right hand side b), even without the origin in
--     the interior.  If the origin is in the interior (the IP property), P* = {m | <m, v_i> >= -1}
--     is bounded with rational vertices u_k/b_k, and its facets still have right hand side 1,
--     so the dual face data is computed exactly as now (its meaning, e.g. genus, needs P reflexive).
--   * And to polytopes that are not full dimensional (then "interior" means relative interior):
--     with p a lattice point of P and B a ZZ-basis of the saturation of the lattice spanned by
--     the v_i - p, x = p + B y identifies P with a full dimensional lattice polytope P' in ZZ^k;
--     compute everything for P' and map lattice points back.  The polar needs the origin in the
--     relative interior (then p = 0, and the polar is taken in the dual of the lattice of the
--     linear span, i.e. it is the polar of P').  Return k, (p, B), the facet data (u_k, b_k),
--     and whether P is reflexive and has the (relative) IP property.

-- latticePointsOfReflexive(W): the lattice points of {x | <w, x> >= -1 for the rows w of W},
-- a list of lists, in no particular order.  W: a matrix over ZZ (rows: the vertices of P*).
latticePointsOfReflexive = W -> (
    -- normalizLatticePoints(A, b) gives the lattice points of A x <= b (as columns)
    entries transpose normalizLatticePoints(- W, matrix toList(numrows W : {1}))
    )

-- reflexiveFaceData(V): V is a list of the vertices of a reflexive polytope P (lists of
-- integers), in the order to be used for the vertex indices.  Returns a HashTable with keys
--   "vertices": V
--   "polar vertices": the vertices of P*, sorted (this order is used for facet sets)
--   "lattice points": the lattice points of P: first the vertices (in the order V), then the
--      others, sorted by the dimension of their minimal face, then lexicographically.
--      (With V sorted, this is the order of latticePoints ReflexivePolytope.)
--   "face dimensions": the dimension of the minimal face of each lattice point
--   "minimal faces": the minimal face (sorted vertex indices) of each lattice point
--   "annotated faces": the sorted list of {dim f, f, lattice points on f (indices),
--      #lattice points in the relative interior of f, #lattice points in the relative
--      interior of the dual face of f}, over all faces f of P, as in annotatedFaces.
reflexiveFaceData = method()
reflexiveFaceData List := HashTable => V -> (
    d := #V#0;
    r := #V;
    P := convexHull transpose matrix V;
    if dim P != d then error "reflexiveFaceData: expected a full dimensional polytope";
    W := matrix vertexList polar P; -- s x d, the facet normals of P
    s := numrows W;
    if not all(flatten entries W, a -> instance(a, ZZ)) then error "reflexiveFaceData: polytope is not reflexive";
    VM := transpose matrix V; -- d x r
    -- vertex/facet incidence: facetsOfVertex#i = {k : <w_k, v_i> = -1}
    WV := entries transpose(W * VM); -- r rows, s columns
    facetsOfVertex := apply(WV, row -> positions(row, a -> a == -1));
    -- the face with facet set S: the vertices in all those facets
    verticesOf := S -> select(r, i -> isSubset(S, facetsOfVertex#i));
    -- facet set of a face f (sorted vertex indices); for f = all vertices: {}
    facetsOf := f -> sort toList fold(apply(f, i -> set facetsOfVertex#i), (a,b) -> a * b);
    rankCache := new MutableHashTable;
    dimOfFacetSet := S -> (
        if not rankCache#?S then rankCache#S = d - (if #S == 0 then 0 else rank W^S);
        rankCache#S);
    -- all faces: the nonempty intersections of facets, plus P itself
    facetFaces := apply(s, k -> verticesOf {k});
    allFaces := set facetFaces;
    newFaces := allFaces;
    while #newFaces > 0 do (
        cand := set flatten for a in toList newFaces list for b in facetFaces list (
            c := sort toList(set a * set b);
            if #c == 0 then continue else c);
        newFaces = cand - allFaces;
        allFaces = allFaces + newFaces;
        );
    allFaces = append(toList allFaces, toList(0..r-1));
    -- lattice points of P, with their facet sets and minimal faces
    LP := latticePointsOfReflexive W;
    WL := entries transpose(W * transpose matrix LP); -- one row per lattice point
    lpFacets := apply(WL, row -> positions(row, a -> a == -1));
    lpDim := apply(lpFacets, S -> dimOfFacetSet S);
    -- order: the vertices in the order V, then the rest by (dim, point)
    vertexPos := hashTable apply(r, i -> V#i => i);
    order := apply(sort apply(#LP, j ->
            {if vertexPos#?(LP#j) then {-1, vertexPos#(LP#j)} else {lpDim#j, LP#j}, j}), last);
    LP = LP_order; lpFacets = lpFacets_order; lpDim = lpDim_order;
    lpFace := apply(lpFacets, S -> if #S == 0 then toList(0..r-1) else verticesOf S);
    interiorCount := tally lpFace; -- face => number of lattice points in its relative interior
    -- lattice points of P*, and for each, the set of facets of P* containing it, which is
    -- a set of vertex indices of P; m is in the relative interior of the dual face of f
    -- exactly when that set is f.
    LPM := latticePointsOfReflexive matrix V;
    dualInteriorCount := tally apply(entries(matrix LPM * VM), row -> positions(row, a -> a == -1));
    annotated := sort for f in allFaces list (
        S := facetsOf f;
        {dimOfFacetSet S, f,
         positions(lpFacets, T -> isSubset(S, T)),
         if interiorCount#?f then interiorCount#f else 0,
         if dualInteriorCount#?f then dualInteriorCount#f else 0}
        );
    hashTable {
        "vertices" => V,
        "polar vertices" => entries W,
        "lattice points" => LP,
        "face dimensions" => lpDim,
        "minimal faces" => lpFace,
        "annotated faces" => annotated
        }
    )
