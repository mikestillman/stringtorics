-- 2-face inequivalent FRSTs of a 4-dimensional reflexive polytope, without enumerating all FRSTs.
-- Algorithm: N. MacFadden, "Efficient Algorithm for Generating Homotopy Inequivalent Calabi-Yaus",
-- arXiv:2309.10855 (implemented in CYTools as cytools.ntfe).
--
-- Every ray of Q (a nonzero lattice point not interior to a facet) lies on a 2-face of Q, so an
-- FRST is determined up to 2-face equivalence by its restrictions to the 2-faces, each a fine
-- regular triangulation (FRT) of the lattice points of that 2-face.  A choice of one FRT per
-- 2-face comes from an FRST iff the cones of height vectors inducing the chosen FRTs have a common
-- interior point.
--
-- Height vectors h are indexed by rays Q (the origin is not on any 2-face).  A regular
-- subdivision is the lower hull of the lifted points (p, h_p).
--
-- Pieces: (1) the FRTs of each 2-face (twoFaceTriangulations); (2) the inequalities on h for an
-- FRT of a 2-face (twoFaceInequalities); (3) the FRST given by a height vector h (frstFromHeights);
-- (4) a depth first search over the choices of one FRT per 2-face (twoFaceSearch), giving
-- findTwoFaceInequivalentFRSTs.

-- twoFaceTriangulations Q
--   Q: a 4-dimensional ReflexivePolytope.
--   Returns a list with one entry per 2-face of Q (in the order of annotatedFaces Q):
--     {pts, Ts}
--   pts: the lattice points of the 2-face, as a sorted list of indices into rays Q;
--   Ts:  the fine regular triangulations of these points, each a sorted list of triangles, each a
--        sorted list of 3 indices into rays Q.  A triangle with no other lattice points has the
--        one triangulation {pts}.
--   Cached in Q.cache#"twoFaceTriangulations".
twoFaceTriangulations = method()
twoFaceTriangulations ReflexivePolytope := List => Q -> (
    if not Q.cache#?"twoFaceTriangulations" then Q.cache#"twoFaceTriangulations" = (
        if dim Q =!= 4 then error "twoFaceTriangulations: expected a 4-dimensional reflexive polytope";
        R := rays Q;
        for x in annotatedFaces Q list (
            if x#0 =!= 2 then continue;
            pts := sort x#2;
            if #pts == 3 then {pts, {{pts}}} else (
                B := planarCoordinates apply(pts, i -> R#i);
                -- up to 10 points: Triangulations' flip walk (a finite Limit), which finds all fine
                -- regular triangulations if the limit is not reached; faster than starting a TOPCOM
                -- process (9 points: 0.02 s vs 0.03-0.07 s).  More points: TOPCOM, faster there
                -- (12 points, 545 FRTs: 0.30 s vs 0.51 s; 14 points, 2153 FRTs: 1.8 s vs 2.7 s).
                lim := if #pts <= 10 then 10^9 else infinity;
                Ts := triangulations(B, Fine => true, RegularOnly => true, Limit => lim);
                {pts, sort apply(Ts, T -> sort apply(max T, s -> sort pts_s))}
                )
            )
        );
    Q.cache#"twoFaceTriangulations"
    )

-- planarCoordinates P
--   P: a list of points (lists of integers) spanning an affine plane.
--   Returns a 2 x #P integer matrix whose columns are the images of the points under a linear map
--   that is injective on the plane (a pair of coordinates of P - P#0 of rank 2).  Triangulations
--   and their secondary cones depend only on the affine dependencies, which this map preserves.
planarCoordinates = method()
planarCoordinates List := Matrix => P -> (
    D := transpose matrix apply(P, p -> p - P#0);
    n := numRows D;
    for ij in subsets(n, 2) do (
        B := D^ij;
        if rank B == 2 then return B;
        );
    error "planarCoordinates: the points do not span a plane"
    )

-- twoFaceInequalities(Q, tri)
--   Q:   a 4-dimensional ReflexivePolytope;
--   tri: a fine triangulation of the lattice points of a 2-face of Q, as a list of triangles, each
--        a list of 3 indices into rays Q (e.g. an element of (twoFaceTriangulations Q)#i#1).
--   Returns an integer matrix M with #rays Q columns, such that a height vector h (indexed by
--   rays Q) induces tri on the 2-face iff M h > 0 in every row: the secondary cone of tri, lifted
--   to the heights of all rays.  One row per pair of triangles sharing an edge: if p0, p1 are the
--   points not on the shared edge and p2, p3 the points on it, the row is the affine dependency
--   c0 p0 + c1 p1 + c2 p2 + c3 p3 = 0 (c0 + c1 + c2 + c3 = 0) with c0, c1 > 0, and c.h > 0 says that
--   the lifted edge p2 p3 lies below the lifted segment p0 p1 (the fold is convex).
--   A single triangle gives the matrix with no rows.
--   The same pairs recur in many FRTs of a face (e.g. 20702 pairs but 252 distinct ones over the
--   951 FRTs of an h11 = 20 example), so the rows are cached in Q.cache#"twoFaceCircuitRows",
--   keyed by {p0, p1, p2, p3} with p0 < p1 and p2 < p3.
--   (As in CYTools, Triangulation._2d_frt_cone_ineqs; MacFadden arXiv:2309.10855, Algorithm 1.)
twoFaceInequalities = method()
twoFaceInequalities(ReflexivePolytope, List) := Matrix => (Q, tri) -> (
    R := rays Q;
    n := #R;
    if not Q.cache#?"twoFaceCircuitRows" then Q.cache#"twoFaceCircuitRows" = new MutableHashTable;
    H := Q.cache#"twoFaceCircuitRows";
    -- the pairs of triangles sharing an edge: E#e is the vertex opposite e in the first triangle seen
    E := new MutableHashTable;
    rows := flatten for s0 in tri list (
        s := sort s0;
        for eo in {({s#0, s#1}, s#2), ({s#0, s#2}, s#1), ({s#1, s#2}, s#0)} list (
            (e, o) := eo;
            if not E#?e then (E#e = o; continue);
            p := sort {E#e, o} | e;
            if H#?p then H#p else H#p = (
                -- the points of a 2-face lie on an affine plane not through the origin, so the
                -- linear dependencies of the 4 points are their affine dependencies: a
                -- 1-dimensional kernel
                c := flatten entries gens ker transpose matrix apply(p, i -> R#i);
                if c#0 < 0 then c = - c;
                v := new MutableList from (n : 0);
                for k from 0 to 3 do v#(p#k) = c#k;
                toList v)));
    if #rows == 0 then map(ZZ^0, ZZ^n, 0) else matrix rows
    )

-- frstFromHeights(Q, h)
--   Q: a 4-dimensional ReflexivePolytope;
--   h: a list of integers, one height for each element of rays Q, in the open cones of
--      twoFaceInequalities of a fine triangulation of each 2-face (e.g. a solution of the stacked
--      inequalities, from engineConeInteriorLatticePoint).
--   Returns a fine regular star triangulation T of rays Q (+ the origin), as a Triangulation on
--   raysMatrix Q (as findAllFRSTs Q), whose restriction to each 2-face is the one given by h.
--   T is regularStarFan(raysMatrix Q, h) (Triangulations, computed in the engine): the cones
--   over the cells of the regular subdivisions of the facets of Q given by h, where cells that
--   are not simplices are refined by a deterministic tie-break (by column index), i.e. by heights
--   h + epsilon w for a fixed w and epsilon > 0 small.  So T restricts to the same triangulations
--   of the 2-faces as h.  Every ray lies on a 2-face, where it is a vertex of the triangulation
--   given by h, so T is fine.  Gives an error if T is not fine (h is not in such cones).
frstFromHeights = method()
frstFromHeights(ReflexivePolytope, List) := Triangulation => (Q, h) -> (
    n := #rays Q;
    if #h != n then error("frstFromHeights: expected " | n | " heights, one for each ray");
    T := regularStarFan(raysMatrix Q, h);
    if T === null or not isFine T then
        error "frstFromHeights: the heights do not give a fine triangulation";
    T
    )

-- twoFaceSearch Q
--   Q: a 4-dimensional ReflexivePolytope.
--   Returns a list of height vectors h (lists of integers indexed by rays Q), one for each choice
--   of one FRT per 2-face of Q which comes from an FRST: h is in the open cones of all the chosen
--   FRTs (twoFaceInequalities).  All FRSTs are not computed.
--   The 2-faces with one FRT give fixed inequalities.  The other 2-faces are taken one at a time,
--   in an order in which each shares as many points as possible with the ones before it (so that
--   infeasible partial choices are found early), and a partial choice is only extended if its
--   stacked inequalities M h > 0 are feasible.  One live LP (EnginePolyhedra's engineConeLP) holds the
--   inequalities of the current path of the search: a child adds the rows of its FRT, and they are
--   deleted on return; each engineConeInteriorLatticePoint starts from the previous solution.  Its answers are exact
--   (an integer witness, or an exact certificate that there is none).  The witness h of a partial
--   choice is kept: if it also satisfies the inequalities of the next FRT, no LP is needed.
--   With debugLevel > 0, prints the number of LPs solved, how many were infeasible, and their times.
twoFaceSearch = method()
twoFaceSearch ReflexivePolytope := List => Q -> (
    n := #rays Q;
    TF := twoFaceTriangulations Q;
    nLP := 0; nEmpty := 0; tFeas := 0.; tEmpty := 0.; -- statistics, for debugLevel > 0
    C := engineConeLP n;
    -- a point h with z . h > 0 for every row z of C, or null if there is none
    feasible := () -> (
        nLP = nLP + 1;
        (t, r) := if debugLevel > 0 then toSequence elapsedTiming engineConeInteriorLatticePoint C else (0., engineConeInteriorLatticePoint C);
        if r#0 === true then (tFeas = tFeas + t; r#1)
        else if r#0 === false then (nEmpty = nEmpty + 1; tEmpty = tEmpty + t; null)
        else error "twoFaceSearch: the cone LP failed"
        );
    M0 := map(ZZ^0, ZZ^n, 0);
    for x in TF do if #x#1 == 1 then M0 = M0 || twoFaceInequalities(Q, first x#1);
    if numRows M0 > 0 then engineAddRows(C, M0);
    h0 := if numRows M0 == 0 then toList(n : 0) else feasible();
    if h0 === null then error "twoFaceSearch: the 2-faces with one FRT already give no FRST";
    -- the 2-faces with more than one FRT, in adjacency order
    multi := select(TF, x -> #x#1 > 1);
    remaining := toList(0 .. #multi - 1);
    covered := set {};
    ordered := while #remaining > 0 list (
        i := first sort(remaining, j -> {- #(covered * set multi#j#0), #multi#j#1, j});
        remaining = delete(i, remaining);
        covered = covered + set multi#i#0;
        multi#i
        );
    Ms := apply(ordered, x -> apply(x#1, t -> twoFaceInequalities(Q, t)));
    -- depth first search: search(k, h) is called when the FRTs of the first k faces are chosen,
    -- their rows are in C, and h is a witness
    found := new MutableList;
    search := (k, h) -> (
        if k == #Ms then (found#(#found) = h; return);
        for Mt in Ms#k do (
            ids := engineAddRows(C, Mt); -- even if h satisfies Mt: the subtree needs these rows
            h' := if all(flatten entries(Mt * transpose matrix {h}), a -> a > 0) then h else feasible();
            if h' =!= null then search(k + 1, h');
            engineDeleteRows(C, ids)
            )
        );
    search(0, h0);
    if debugLevel > 0 then printerr("twoFaceSearch: " | #found | " classes; " | nLP | " LPs, "
        | nEmpty | " of them infeasible; LP time: feasible " | toString tFeas | " s, infeasible "
        | toString tEmpty | " s");
    toList found
    )

-- findTwoFaceInequivalentFRSTs Q: one FRST for each 2-face equivalence class (see the doc node).
-- The list for Automorphisms => false is cached in Q.cache#"twoFaceInequivalentFRSTs".
findTwoFaceInequivalentFRSTs = method(Options => {Automorphisms => false})
findTwoFaceInequivalentFRSTs ReflexivePolytope := List => opts -> Q -> (
    if not Q.cache#?"twoFaceInequivalentFRSTs" then
        Q.cache#"twoFaceInequivalentFRSTs" = sortTriangulations apply(twoFaceSearch Q, h -> frstFromHeights(Q, h));
    Ts := Q.cache#"twoFaceInequivalentFRSTs";
    if not opts.Automorphisms then return Ts;
    -- one for each orbit: the restrictions to the 2-faces, normalized by the automorphisms
    gPerms := automorphismsAsPermutations Q;
    seen := new MutableHashTable;
    for T in Ts list (
        key := normalizeByAutomorphisms(gPerms, restrictTriangulation(2, Q, T));
        if seen#?key then continue;
        seen#key = true;
        T
        )
    )
