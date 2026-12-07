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
-- Step 1 (this file so far): the FRTs of each 2-face.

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
