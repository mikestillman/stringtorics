-- Face data of a reflexive polytope, computed from two incidence matrices.
-- (2026-11-30) Used by computeFaceData (ReflexivePolytopes.m2) for latticePoints,
-- faceDimensions and annotatedFaces of a ReflexivePolytope.  It replaces the computations
-- with the Polyhedra package (latticePointsAndDimensions and annotatedFaces of a Polyhedron,
-- MyPolyhedra.m2), which locate each lattice point and each face separately.
-- This file does not use the Polyhedra package.
--
-- Notation: P (in N) is a reflexive polytope with vertices v_0..v_(r-1), and P* (in M) is its
-- polar, with vertices w_0..w_(s-1).  Since P is reflexive, the facets of P are exactly
--   {x in P | <w_k, x> = -1},  k = 0..s-1,
-- and the facets of P* are {m in P* | <m, v_i> = -1}.  A face of P is given by its sorted
-- list of vertex indices f; its "facet set" is the set of k with <w_k, v_i> = -1 for all i in f,
-- and its dual face (a face of P*) is that facet set, as a list of vertex indices of P*.
--
-- Functions (not exported yet):
--   polarVerticesOfReflexive V      the vertices of P*, sorted
--   reflexiveFaceData V             face data, computing the polar vertices
--   reflexiveFaceData(V, W)         face data, given both vertex lists (in any order)
--   reflexiveFaceDataFromPolar W    face data, given the vertices of P* (e.g. a Kreuzer-Skarke entry)
-- and the helpers faceDataSort, faceDataCheckPoints, latticePointsOfReflexive, faceDataLattice.
--
-- Method.  The faces of P are the nonempty intersections of its facets (faceDataLattice); this
-- costs about (number of faces) * s set intersections.  Since the faces of P* are the facet sets
-- of the faces of P, they can be computed instead as the intersections of the facets of P*,
-- for about (number of faces) * r; reflexiveFaceData uses whichever of s, r is smaller.  The
-- lattice points of P and P* are computed by normaliz, and each is located by the facets
-- containing it.  The code is meant to work in any dimension; it is tested up to dimension 8
-- (TestFaceData.m2).  Timings (2026-11-29, M2 1.26.11, each in a fresh M2): Kreuzer-Skarke
-- polytopes 0.01-0.04 s (20-50 times faster than latticePoints + faceDimensions +
-- annotatedFaces of a ReflexivePolytope); the polytope of the weight system {9,1,...,1}
-- (dimension 8, 24310 lattice points) 3 s, and of {12,1,1,1,1,1,1,1,1,4} (57154 points) 8 s;
-- the cube [-1,1]^8 (6561 faces) 5 s, the cross-polytope 3 s.  Most of the time in large
-- cases goes into the lists of lattice points on each face in "annotatedFaces".
--
-- Design goals and plans (Mike, 2026-11-29):
--   * This file is to hold all of this code, and is NOT to use the Polyhedra package.
--   * The results will be copied from the returned HashTable into the cache of a
--     ReflexivePolytope.  The keys "latticePoints", "faceDimensions", "annotatedFaces" are
--     the keys already used in Q.cache; the others ("vertices", "polarVertices",
--     "minimalFaces") are new.
--   * Polar vertices (done): for a reflexive P with vertices v_i, the vertices of P* are w/c
--     for the extreme rays (w, c) of the cone {y | <y, (v_i, 1)> >= 0 for all i}, computed by
--     rawFourierMotzkin (libnormaliz); P is reflexive iff c > 0 and c divides w for every ray.
--     About 20 times faster than Polyhedra.  Since normaliz (without BigInt) can return wrong
--     extreme rays when intermediate values overflow 64 bits, reflexiveFaceData checks the
--     result exactly; see "Checks" below.
--   * A core function taking both vertex lists (done): reflexiveFaceData(V, W), so known data
--     is not recomputed.  On the 15 polytopes topes400to491 (h11 404..491) the face data (from
--     the polar vertices) takes 0.04 s each, vs. 0.71 s for latticePoints + faceDimensions +
--     annotatedFaces, with identical results.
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
--
-- Checks.  reflexiveFaceData(V, W) does not trust W (or V).  It checks exactly that
--   (a) <w_k, v_i> >= -1 for all k, i (so each w_k is in P*, and each v_i is in the polar of conv W),
--   (b) the w_k with <w_k, v_i> = -1 have rank d, for each i (so v_i is a vertex of {x | <w_k, x> >= -1}),
--   (c) the (v_i, 1) with <w_k, v_i> = -1 have rank d, for each k (so w_k is a vertex of P*),
--   (d) the faces (intersections of the facets) satisfy: a face of dimension j >= 1 has at least
--       j+1 faces of dimension j-1 (its facets), an edge has exactly 2 vertices, and each
--       interval of length 2 in the face lattice has exactly 2 faces in the middle (in particular
--       each ridge lies in exactly 2 facets).  This fails if a facet of P is missing from W.
--   (e) the lattice points found by normaliz satisfy the inequalities, and include the vertices.

-- faceDataSort(L): sort L, a list of distinct elements.
-- TODO: replace by sort once sort is fixed.  In M2 1.26.11 (and development, 2026-11-29),
-- randomint() always returns 0, as system_randomint (e/interface/random.cpp) calls
-- rawRandomInt((int32_t)~0 >> 1) = rawRandomInt(-1); so the quicksort in d/actors3.d always
-- takes the first element as pivot, and sort is quadratic on (nearly) sorted lists, which is
-- what normaliz and toList of a set of small integers produce: sorting the 24310 lattice
-- points of an 8 dimensional simplex took 95 seconds.  We first shuffle L, by a fixed
-- permutation (from a linear congruential generator, so as not to change the state of random).
faceDataSort = L -> (
    n := #L;
    if n < 100 then return sort L;
    perm := new MutableList from toList(0..n-1);
    x := 12345;
    for i from 1 to n-1 do (
        j := n - i;
        x = (1103515245 * x + 12345) % 2147483648;
        k := (x // 16) % (j + 1);
        (perm#j, perm#k) = (perm#k, perm#j));
    sort L_(toList perm)
    )

-- faceDataCheckPoints(L, fcn, what): L should be a nonempty list of distinct lists of integers,
-- all of the same length d >= 1, spanning QQ^d.  Returns d, or gives an error, naming the
-- function fcn and describing L as what.
faceDataCheckPoints = (L, fcn, what) -> (
    if not instance(L, List) or #L == 0
       or not all(L, v -> instance(v, List) and all(v, a -> instance(a, ZZ)))
    then error(fcn, ": expected ", what, " to be a nonempty list of lists of integers");
    d := #L#0;
    if d == 0 or any(L, v -> #v != d) then
        error(fcn, ": expected ", what, " to be lists of the same length, at least 1");
    if #unique L != #L then error(fcn, ": ", what, " contain repetitions");
    if rank matrix L != d then
        error(fcn, ": expected ", what, " to span QQ^", d, " (a full dimensional polytope)");
    d
    )

-- latticePointsOfReflexive(W): the lattice points of {x | <w, x> >= -1 for the rows w of W},
-- a list of lists, in no particular order.  W: a matrix over ZZ (rows: the vertices of P*).
latticePointsOfReflexive = W -> (
    -- normalizLatticePoints(A, b) gives the lattice points of A x <= b (as columns)
    entries transpose normalizLatticePoints(- W, matrix toList(numrows W : {1}))
    )

-- polarVerticesOfReflexive(V): V is a list of lattice points (lists of integers) whose convex
-- hull P is reflexive (V may contain points other than the vertices).  Returns the vertices of
-- the polar P*, as a sorted list of lists.  Gives an error if P is not full dimensional, if the
-- origin is not in its interior, or if P is not reflexive.  The result is not checked here
-- (reflexiveFaceData(V, W) checks it).
polarVerticesOfReflexive = V -> (
    faceDataCheckPoints(V, "polarVerticesOfReflexive", "the points");
    -- the extreme rays y = (w, c) of {y | <y, (v_i, 1)> >= 0 for all i}, as rows
    A := matrix apply(V, v -> append(v, 1));
    R := entries map(ZZ, rawFourierMotzkin raw(- A));
    faceDataSort apply(R, y -> (
            c := last y;
            w := drop(y, -1);
            if c <= 0 then error "polarVerticesOfReflexive: the origin is not in the interior of the convex hull";
            if any(w, a -> a % c != 0) then error "polarVerticesOfReflexive: the convex hull is not reflexive";
            apply(w, a -> a // c)))
    )

-- faceDataLattice(F, n, dimOf, latticeError): the face lattice of a polytope, from its facets.
-- F is the list of the facets, each a sorted list of vertex indices in 0..n-1, and dimOfFace(f)
-- is the dimension of the face with (sorted) vertex indices f (n for f = 0..n-1).  Returns the list of the
-- nonempty proper faces, i.e. of the nonempty intersections of facets.  Each face a is
-- intersected with each facet once; the intersections of dimension dimOf a - 1 are the
-- facets of a, which are used for the check (d), calling latticeError() if it fails.
-- The cost is about (number of faces) * #F set intersections.
faceDataLattice = (F, n, dimOfFace, latticeError) -> (
    dimCache := new MutableHashTable;
    dimOf := f -> (
        if not dimCache#?f then dimCache#f = dimOfFace f;
        dimCache#f);
    top := toList(0..n-1);
    down := new MutableHashTable; -- down#a: the facets of the face a
    down#top = F;
    facetSets := apply(F, set);
    allFaces := set F;
    newFaces := F;
    while #newFaces > 0 do (
        found := new MutableHashTable;
        for a in newFaces do (
            -- the proper nonempty faces a * F_k (sorted, as a is)
            below := unique for b in facetSets list (
                c := select(a, i -> b#?i);
                if #c == 0 or #c == #a then continue else c);
            down#a = select(below, c -> dimOf c == dimOf a - 1);
            scan(below, c -> if not allFaces#?c then found#c = true);
            );
        newFaces = keys found;
        allFaces = allFaces + set newFaces;
        );
    allFaces = toList allFaces;
    -- check (d)
    for f in append(allFaces, top) do (
        j := dimOf f;
        if j == 0 then (if #f != 1 then latticeError())
        else if j == 1 then (if #down#f != 2 or any(down#f, e -> #e != 1) then latticeError())
        else (
            if #down#f < j + 1 then latticeError();
            T := tally flatten apply(down#f, e -> down#e);
            if any(values T, m -> m != 2) then latticeError();
            )
        );
    allFaces
    )

-- reflexiveFaceData(V) or reflexiveFaceData(V, W): V is the list of the vertices of a reflexive
-- polytope P (lists of integers), and W the list of the vertices of its polar P*, each in the
-- order to be used for vertex indices.  If W is not given, it is computed, and sorted.
-- Returns a HashTable with keys
--   "vertices": V
--   "polarVertices": W
--   "latticePoints": the lattice points of P: first the vertices (in the order V), then the
--      others, sorted by the dimension of their minimal face, then lexicographically.
--      (With V sorted, this is the order of latticePoints ReflexivePolytope.)
--   "faceDimensions": the dimension of the minimal face of each lattice point
--   "minimalFaces": the minimal face (sorted vertex indices) of each lattice point
--   "annotatedFaces": the sorted list of {dim f, f, lattice points on f (indices),
--      #lattice points in the relative interior of f, #lattice points in the relative
--      interior of the dual face of f}, over all faces f of P, as in annotatedFaces.
-- Gives an error if one of the checks (a)-(e) above fails.
reflexiveFaceData = method()
reflexiveFaceData List := HashTable => V -> reflexiveFaceData(V, polarVerticesOfReflexive V)
reflexiveFaceData(List, List) := HashTable => (V, Wlist) -> (
    fcn := "reflexiveFaceData";
    d := faceDataCheckPoints(V, fcn, "the vertices");
    if faceDataCheckPoints(Wlist, fcn, "the polar vertices") != d then
        error(fcn, ": the vertices and the polar vertices have different lengths");
    r := #V;
    s := #Wlist;
    W := matrix Wlist; -- s x d, the facet normals of P
    VM := transpose matrix V; -- d x r
    WV := entries transpose(W * VM); -- r x s: WV#i#k = <w_k, v_i>
    -- check (a)
    if any(WV, row -> any(row, a -> a < -1)) then
        error(fcn, ": some <w_k, v_i> < -1: the polar vertices do not lie in the polar");
    -- vertex/facet incidence: facetsOfVertex#i = {k : <w_k, v_i> = -1}
    facetsOfVertex := apply(WV, row -> positions(row, a -> a == -1));
    -- facetFaces#k = {i : <w_k, v_i> = -1}, the vertices on the k-th facet
    facetFaces := apply(s, k -> select(r, i -> WV#i#k == -1));
    -- checks (b) and (c)
    if any(facetsOfVertex, S -> rank W^S != d) then
        error(fcn, ": some v_i is not a vertex of the polytope with facet normals W");
    if any(facetFaces, f -> #f == 0 or rank matrix apply(V_f, v -> append(v, 1)) != d) then
        error(fcn, ": some w_k is not a vertex of the polar");
    rankCache := new MutableHashTable;
    dimOfFacetSet := S -> ( -- the dimension of the face of P with facet set S
        if not rankCache#?S then rankCache#S = d - (if #S == 0 then 0 else rank W^S);
        rankCache#S);
    -- the face of P with facet set S: the vertices on all those facets (cached, as many lattice
    -- points have the same facet set)
    allVertices := toList(0..r-1);
    facetSets := apply(facetFaces, set);
    vertexSets := apply(facetsOfVertex, set);
    faceCache := new MutableHashTable;
    faceOfFacetSet := S -> (
        if not faceCache#?S then faceCache#S = (
            if #S == 0 then allVertices else select(facetFaces#(S#0), i -> isSubset(S, vertexSets#i)));
        faceCache#S);
    -- the facet set of the face f of P (sorted vertex indices, nonempty)
    facetsOf := f -> select(facetsOfVertex#(f#0), k -> isSubset(f, facetSets#k));
    -- the faces of P, as pairs (f, S): f the sorted vertex indices, S the facet set.
    -- Computed by faceDataLattice either on P (the intersections of the facets of P), or on P*
    -- (the intersections of the facets of P*, which are the facet sets S), whichever has
    -- fewer facets.  This also does the check (d).
    latticeError := () -> error(fcn, ": the face lattice is inconsistent (the polar vertices are wrong or incomplete)");
    faces := if s <= r then (
        apply(faceDataLattice(facetFaces, r, f -> dimOfFacetSet facetsOf f, latticeError), f -> (f, facetsOf f))
        ) else (
        apply(faceDataLattice(facetsOfVertex, s, S -> if #S == s then d else d - 1 - dimOfFacetSet S, latticeError), S -> (faceOfFacetSet S, S))
        );
    faces = append(faces, (allVertices, {}));
    -- lattice points of P, with their facet sets and minimal faces
    LP := latticePointsOfReflexive W;
    WL := entries transpose(W * transpose matrix LP); -- one row per lattice point
    lpFacets := apply(WL, row -> positions(row, a -> a == -1));
    lpDim := apply(lpFacets, S -> dimOfFacetSet S);
    -- order: the vertices in the order V, then the rest by (dim, point)
    vertexPos := hashTable apply(r, i -> V#i => i);
    -- check (e), for P
    if any(WL, row -> any(row, a -> a < -1)) or #select(LP, p -> vertexPos#?p) != r then
        error(fcn, ": the lattice points found are not consistent with the vertices");
    order := apply(faceDataSort apply(#LP, j ->
            {if vertexPos#?(LP#j) then {-1, vertexPos#(LP#j)} else {lpDim#j, LP#j}, j}), last);
    LP = LP_order; lpFacets = lpFacets_order; lpDim = lpDim_order;
    lpFace := apply(lpFacets, faceOfFacetSet);
    -- pointsOnFacet#k: the set of (indices of) lattice points on the k-th facet
    byFacet := partition(first, flatten apply(#lpFacets, j -> apply(lpFacets#j, k -> (k, j))));
    pointsOnFacet := apply(s, k -> set apply(byFacet#k, last)); -- each facet has its vertices
    -- the lattice points on the face with facet set S, as a sorted list.  (Intersecting the
    -- sets, smallest first, is much faster than selecting from a list of points with a
    -- function, as Set * Set is done by the interpreter.)
    pointsOn := S -> if #S == 0 then toList(0..#LP-1) else (
        sets := apply(S, k -> pointsOnFacet#k);
        faceDataSort toList fold(sets_(apply(sort apply(#S, i -> {#sets#i, i}), last)), (a,b) -> a * b));
    interiorCount := tally lpFace; -- face => number of lattice points in its relative interior
    -- lattice points of P*, and for each, the set of facets of P* containing it, which is
    -- a set of vertex indices of P; m is in the relative interior of the dual face of f
    -- exactly when that set is f.
    LPM := latticePointsOfReflexive matrix V;
    LV := entries(matrix LPM * VM); -- one row per lattice point of P*
    -- check (e), for P*
    polarPos := set Wlist;
    if any(LV, row -> any(row, a -> a < -1)) or #select(LPM, m -> polarPos#?m) != s then
        error(fcn, ": the lattice points of the polar found are not consistent with the polar vertices");
    dualInteriorCount := tally apply(LV, row -> positions(row, a -> a == -1));
    annotated := faceDataSort for fS in faces list (
        (f, S) := fS;
        {dimOfFacetSet S, f,
         pointsOn S,
         if interiorCount#?f then interiorCount#f else 0,
         if dualInteriorCount#?f then dualInteriorCount#f else 0}
        );
    hashTable {
        "vertices" => V,
        "polarVertices" => Wlist,
        "latticePoints" => LP,
        "faceDimensions" => lpDim,
        "minimalFaces" => lpFace,
        "annotatedFaces" => annotated
        }
    )

-- reflexiveFaceDataFromPolar(W): W is the list of the vertices of the polar P* of a reflexive
-- polytope P (e.g. the vertices of a Kreuzer-Skarke entry: matrix tope has them as columns).
-- Returns reflexiveFaceData(V, W), with V the vertices of P, sorted (as in vertices Q for
-- Q = reflexivePolytope tope).
reflexiveFaceDataFromPolar = W -> reflexiveFaceData(polarVerticesOfReflexive W, W)
