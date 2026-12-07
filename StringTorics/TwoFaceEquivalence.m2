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
-- Steps so far: (1) the FRTs of each 2-face; (2) the inequalities on h for an FRT of a 2-face.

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
                Ts := triangulations(B, Fine => true, RegularOnly => true);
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
--   (As in CYTools, Triangulation._2d_frt_cone_ineqs; MacFadden arXiv:2309.10855, Algorithm 1.)
twoFaceInequalities = method()
twoFaceInequalities(ReflexivePolytope, List) := Matrix => (Q, tri) -> (
    R := rays Q;
    n := #R;
    rows := for st in subsets(tri, 2) list (
        (s, t) := toSequence st;
        e := sort toList(set s * set t);
        if #e < 2 then continue;
        p := {first toList(set s - set e), first toList(set t - set e), e#0, e#1};
        -- the points of a 2-face lie on an affine plane not through the origin, so the linear
        -- dependencies of the 4 points are their affine dependencies: a 1-dimensional kernel
        c := flatten entries gens ker transpose matrix apply(p, i -> R#i);
        if c#0 < 0 then c = - c;
        v := new MutableList from (n : 0);
        for k from 0 to 3 do v#(p#k) = c#k;
        toList v
        );
    if #rows == 0 then map(ZZ^0, ZZ^n, 0) else matrix rows
    )
