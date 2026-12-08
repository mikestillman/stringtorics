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
-- Steps so far: (1) the FRTs of each 2-face; (2) the inequalities on h for an FRT of a 2-face;
-- (3) the FRST given by a height vector h.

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

-- lowerCells(P, wt)
--   P:  a list of points in ZZ^4 lying on an affine hyperplane not through the origin, and
--       affinely spanning it (e.g. the rays of Q on a facet of Q);
--   wt: a list of integers, one for each point.
--   Returns the maximal cells of the regular subdivision of P given by the heights wt (the lower
--   hull of the lifted points (p, wt_p)), each a sorted list of positions in P.
--   The lifted points lie on a hyperplane not through the origin, so the lower hull is given by
--   the facets y of the cone they span with positive last coordinate (rawFourierMotzkin, as in
--   polarVerticesOrProblem).  If wt is affine on P, the cone is not full dimensional, and P is
--   the only cell.  normaliz computes with 64-bit integers and can miss an overflow, so each y is
--   checked here, exactly (G y >= 0); an error is given if this fails.
lowerCells = method()
lowerCells(List, List) := List => (P, wt) -> (
    G := matrix apply(P, wt, (p, w) -> append(p, w));
    if rank G < numColumns G then return {toList(0 .. #P-1)};
    Y := map(ZZ, rawFourierMotzkin raw(- G)); -- the rows y with G y >= 0
    if any(flatten entries(G * transpose Y), a -> a < 0) then
        error "lowerCells: rawFourierMotzkin gave a wrong answer (integer overflow?)";
    Y = entries Y;
    rowsG := entries G;
    sort for y in Y list (
        if last y <= 0 then continue;
        positions(rowsG, g -> sum(g, y, times) == 0)
        )
    )

-- frstFromHeights(Q, h)
--   Q: a 4-dimensional ReflexivePolytope;
--   h: a list of integers, one height for each element of rays Q, in the open cones of
--      twoFaceInequalities of a fine triangulation of each 2-face (e.g. a solution of the stacked
--      inequalities, from coneInteriorLatticePoint).
--   Returns a fine regular star triangulation T of rays Q (+ the origin), as a Triangulation on
--   raysMatrix Q (as findAllFRSTs Q), whose restriction to each 2-face is the one given by h.
--   T is the star triangulation given by heights h on rays Q and a very low height at the
--   origin: its cones are the cones over the cells of the regular subdivisions of the facets of Q
--   given by h (lowerCells).  Cells that are not simplices are triangulated by generic random
--   heights w, the same for all cells: so T is the regular triangulation given by h + epsilon w
--   for epsilon > 0 small, and it restricts to the same triangulations of the 2-faces.  Every
--   ray lies on a 2-face, where it is a vertex of the triangulation given by h, so T is fine.
--   Gives an error if T is not fine (h is not in such cones).
frstFromHeights = method()
frstFromHeights(ReflexivePolytope, List) := Triangulation => (Q, h) -> (
    R := rays Q;
    n := #R;
    if #h != n then error("frstFromHeights: expected " | n | " heights, one for each ray");
    -- the facets of Q, with their rays (the lattice points interior to facets are not rays, and
    -- their indices are >= n)
    cells := flatten for x in annotatedFaces Q list (
        if x#0 =!= 3 then continue;
        pts := select(x#2, i -> i < n);
        apply(lowerCells(R_pts, h_pts), c -> pts_c)
        );
    while any(cells, c -> #c > 4) do (
        -- small, so that the facet normals in lowerCells stay small
        w := apply(n, i -> random 1000);
        refined := flatten apply(cells, c -> if #c == 4 then {c} else
            apply(lowerCells(R_c, w_c), d -> c_d));
        if all(refined, c -> #c == 4) then cells = refined; -- otherwise w was not generic: retry
        );
    T := triangulation(raysMatrix Q, sort apply(cells, sort));
    if not isFine T then error "frstFromHeights: the heights do not give a fine triangulation";
    T
    )
